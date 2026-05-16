const db = require('./config/db');

async function migrate() {
  try {
    console.log('Starting migration to plain text passwords...');

    // Add 'password' column if it doesn't exist
    const [columns] = await db.query('SHOW COLUMNS FROM users LIKE "password"');
    if (columns.length === 0) {
      console.log('Adding "password" column to users table...');
      await db.query('ALTER TABLE users ADD COLUMN password VARCHAR(255) AFTER cin_or_email');
    }

    // Update existing users to 'password123' for testing
    console.log('Updating test users to use "password123"...');
    await db.query('UPDATE users SET password = "password123"');

    // Make 'password' column NOT NULL if it was just added (it might be NULL for existing rows)
    await db.query('ALTER TABLE users MODIFY COLUMN password VARCHAR(255) NOT NULL');

    console.log('Migration completed successfully!');
    process.exit(0);
  } catch (err) {
    console.error('Migration failed:', err);
    process.exit(1);
  }
}

migrate();
