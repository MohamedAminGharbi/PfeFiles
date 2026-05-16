const db = require('./config/db');
const bcrypt = require('bcrypt');

async function hashPasswords() {
  try {
    console.log('Starting password hashing migration...');

    // Fetch all users
    const [users] = await db.query('SELECT id, password FROM users');
    
    console.log(`Found ${users.length} users to process.`);

    const saltRounds = 10;

    for (const user of users) {
      // Check if password is already hashed (bcrypt hashes start with $2b$ or $2a$)
      if (user.password.startsWith('$2b$') || user.password.startsWith('$2a$')) {
        console.log(`User ID ${user.id}: Password already hashed. Skipping.`);
        continue;
      }

      console.log(`User ID ${user.id}: Hashing password...`);
      const hashedPassword = await bcrypt.hash(user.password, saltRounds);

      await db.execute(
        'UPDATE users SET password = ? WHERE id = ?',
        [hashedPassword, user.id]
      );
    }

    console.log('Migration completed successfully!');
    process.exit(0);
  } catch (err) {
    console.error('Migration failed:', err);
    process.exit(1);
  }
}

hashPasswords();
