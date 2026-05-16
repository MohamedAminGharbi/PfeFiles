const db = require('./config/db');

async function migrate() {
    try {
        console.log("Adding class_schedules table...");
        await db.query(`
            CREATE TABLE IF NOT EXISTS class_schedules (
                id INT AUTO_INCREMENT PRIMARY KEY,
                classe VARCHAR(50) NOT NULL,
                day_of_week VARCHAR(20) NOT NULL,
                start_time VARCHAR(10) NOT NULL,
                end_time VARCHAR(10) NOT NULL,
                subject VARCHAR(150),
                room VARCHAR(50),
                class_type VARCHAR(50),
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            );
        `);
        console.log("Success! class_schedules table created.");
        process.exit(0);
    } catch (e) {
        console.error("Migration failed:", e);
        process.exit(1);
    }
}

migrate();
