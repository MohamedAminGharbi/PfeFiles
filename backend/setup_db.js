const fs = require('fs');
const db = require('./config/db');

async function run() {
  const sql = fs.readFileSync('chat_tables.sql', 'utf8');
  // run multiple statements if needed, mysql2 promisePool typically supports one by one or requires multipleStatements flag. 
  // Let's do it manually just to be safe.
  const statements = sql.split(';').filter(s => s.trim().length > 0);
  for (let s of statements) {
     console.log('Executing:', s.substring(0, 50));
     await db.query(s);
  }
  console.log('Tables created and seeded.');
  process.exit(0);
}
run().catch(console.error);
