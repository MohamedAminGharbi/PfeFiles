const db = require('./config/db');

const students = [
  {
    cin:        '14429123',
    full_name:  'Mohamed amin gharbi',
    email:      'aminoogarbi1@gmail.com',
    telephone:  '20410849',
    niveau:     '3 / PFE',
    department: 'IT',
    specialite: 'network and telecommunication',
    classe:     'RSI 31',
    role:       'student',
  },
  {
    cin:        '14420000',
    full_name:  'jihen',
    email:      'jihen@gmail.com',
    telephone:  '24641694',
    niveau:     '3 / PFE',
    department: 'IT',
    specialite: 'web devlopment',
    classe:     'DSI 31',
    role:       'student',
  },
  {
    cin:        '14201515',
    full_name:  'ala fathallah',
    email:      'ala.fathallah@gmail.com',
    telephone:  '52489765',
    niveau:     '2',
    department: 'IT',
    specialite: 'web devlopment',
    classe:     'RSI 22',
    role:       'student',
  },
];

async function migrate() {
  console.log('🔧 Running schema migration...');

  const columnsToAdd = [
    { name: 'cin_or_email', def: "VARCHAR(100) UNIQUE NOT NULL DEFAULT ''" },
    { name: 'email',        def: 'VARCHAR(150)' },
    { name: 'telephone',    def: 'VARCHAR(20)' },
    { name: 'niveau',       def: 'VARCHAR(50)' },
    { name: 'department',   def: 'VARCHAR(100)' },
    { name: 'specialite',   def: 'VARCHAR(150)' },
    { name: 'classe',       def: 'VARCHAR(50)' },
  ];

  const [existing] = await db.query('SHOW COLUMNS FROM users');
  const existingNames = existing.map(c => c.Field);

  for (const col of columnsToAdd) {
    if (!existingNames.includes(col.name)) {
      await db.query(`ALTER TABLE users ADD COLUMN ${col.name} ${col.def}`);
      console.log(`  ✅ Added column: ${col.name}`);
    } else {
      console.log(`  ⏭  Column already exists: ${col.name}`);
    }
  }
}

async function seed() {
  console.log('\n🌱 Seeding student accounts...');

  for (const s of students) {
    // CIN is both the login identifier AND the password
    const [existing] = await db.query(
      'SELECT id FROM users WHERE cin_or_email = ?', [s.cin]
    );

    if (existing.length > 0) {
      // Update existing record with full profile
      await db.query(
        `UPDATE users SET
          full_name  = ?,
          email      = ?,
          telephone  = ?,
          niveau     = ?,
          department = ?,
          specialite = ?,
          classe     = ?,
          password   = ?,
          role       = ?
         WHERE cin_or_email = ?`,
        [s.full_name, s.email, s.telephone, s.niveau,
         s.department, s.specialite, s.classe,
         s.cin, s.role, s.cin]
      );
      console.log(`  🔄 Updated: ${s.full_name} (CIN: ${s.cin})`);
    } else {
      // Insert new record
      await db.query(
        `INSERT INTO users
          (cin_or_email, password, full_name, email, telephone, niveau, department, specialite, classe, role)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [s.cin, s.cin, s.full_name, s.email, s.telephone,
         s.niveau, s.department, s.specialite, s.classe, s.role]
      );
      console.log(`  ✅ Inserted: ${s.full_name} (CIN: ${s.cin})`);
    }
  }
}

(async () => {
  try {
    await migrate();
    await seed();
    console.log('\n🎉 All done! Students can log in with their CIN as both username and password.');
    process.exit(0);
  } catch (err) {
    console.error('\n❌ Error:', err.message);
    process.exit(1);
  }
})();
