const db = require('./config/db');

async function restoreStaff() {
  try {
    console.log('Restoring Teacher and Admin accounts...');

    await db.execute(
      'INSERT INTO users (cin_or_email, password, full_name, role) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE password=VALUES(password)',
      ['teacher@iset.tn', 'password123', 'Prof. Ahmed', 'teacher']
    );

    await db.execute(
      'INSERT INTO users (cin_or_email, password, full_name, role) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE password=VALUES(password)',
      ['admin@iset.tn', 'password123', 'ISET Admin', 'admin']
    );

    console.log('Restoration completed successfully!');
    process.exit(0);
  } catch (err) {
    console.error('Restoration failed:', err);
    process.exit(1);
  }
}

restoreStaff();
