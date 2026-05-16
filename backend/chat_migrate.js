const db = require('./config/db');

async function run() {
  try {
    console.log('Adding attachment columns...');
    await db.query(`ALTER TABLE chat_messages ADD COLUMN attachment_url VARCHAR(255) DEFAULT NULL;`);
    await db.query(`ALTER TABLE chat_messages ADD COLUMN attachment_type ENUM('image', 'video', 'document', 'none') DEFAULT 'none';`);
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
