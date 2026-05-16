const db = require('./config/db');

async function migrate() {
  console.log('🔧 Running schema migration for profile_picture...');
  try {
    const [existing] = await db.query("SHOW COLUMNS FROM users LIKE 'profile_picture'");
    if (existing.length === 0) {
      await db.query(`ALTER TABLE users ADD COLUMN profile_picture VARCHAR(255) DEFAULT NULL`);
      console.log('✅ Added column: profile_picture');
    } else {
      console.log('⏭  Column already exists: profile_picture');
    }
  } catch (e) {
    console.error('❌ Migration failed:', e.message);
  }
  process.exit(0);
}

migrate();
