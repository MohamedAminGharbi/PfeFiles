const db = require('./config/db');

async function run() {
  try {
    console.log('Adding 2FA columns...');
    await db.query(`ALTER TABLE users ADD COLUMN two_factor_secret VARCHAR(255) DEFAULT NULL;`);
    await db.query(`ALTER TABLE users ADD COLUMN two_factor_enabled BOOLEAN DEFAULT FALSE;`);
    console.log('Migration complete.');
  } catch (err) {
    if (err.code === 'ER_DUP_FIELDNAME') {
      console.log('Columns already exist, skipping.');
    } else {
      console.error(err);
    }
  }
  process.exit(0);
}
run();
