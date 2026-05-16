const db = require('./config/db');

async function resetPasswords() {
  try {
    console.log('Resetting hashed passwords to plain text defaults...');

    // Reset students: password = cin_or_email
    await db.query(`
      UPDATE users 
      SET password = cin_or_email 
      WHERE role = 'student'
    `);
    console.log('Reset student passwords to their CIN/Email.');

    // Reset staff: password = password123
    await db.query(`
      UPDATE users 
      SET password = 'password123' 
      WHERE role IN ('teacher', 'admin')
    `);
    console.log('Reset teacher and admin passwords to "password123".');

    console.log('Password reset completed successfully!');
    process.exit(0);
  } catch (err) {
    console.error('Reset failed:', err);
    process.exit(1);
  }
}

resetPasswords();
