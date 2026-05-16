/**
 * migrate_portal.js
 * Run with: node migrate_portal.js
 * Creates the 5 portal content tables: announcements, documents, job_offers,
 * exam_calendar, deliberation_results.
 */

require('dotenv').config();
const mysql = require('mysql2/promise');

async function migrate() {
  const conn = await mysql.createConnection({
    host: process.env.DB_HOST,
    port: process.env.DB_PORT || 3306,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME,
    multipleStatements: true,
  });

  console.log('✅ Connected to database:', process.env.DB_NAME);

  const sql = `
    -- ─── Announcements ──────────────────────────────────────────────
    CREATE TABLE IF NOT EXISTS announcements (
      id          INT AUTO_INCREMENT PRIMARY KEY,
      title       VARCHAR(255) NOT NULL,
      body        TEXT NOT NULL,
      author      VARCHAR(150) DEFAULT 'Administration',
      priority    ENUM('urgent','important','info') DEFAULT 'info',
      category    ENUM('pedagogique','administratif','evenement','examens') DEFAULT 'administratif',
      attachments JSON DEFAULT NULL,
      is_active   TINYINT(1) DEFAULT 1,
      created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      updated_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
    );

    -- ─── Documents ──────────────────────────────────────────────────
    CREATE TABLE IF NOT EXISTS documents (
      id          INT AUTO_INCREMENT PRIMARY KEY,
      title       VARCHAR(255) NOT NULL,
      subject     VARCHAR(150) DEFAULT '',
      category    ENUM('cours','td','tp','examens','administratif') DEFAULT 'cours',
      file_url    VARCHAR(500) NOT NULL,
      file_name   VARCHAR(255) DEFAULT '',
      file_type   VARCHAR(20) DEFAULT 'pdf',
      file_size   VARCHAR(50) DEFAULT '',
      is_active   TINYINT(1) DEFAULT 1,
      created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );

    -- ─── Job Offers ─────────────────────────────────────────────────
    CREATE TABLE IF NOT EXISTS job_offers (
      id          INT AUTO_INCREMENT PRIMARY KEY,
      title       VARCHAR(255) NOT NULL,
      company     VARCHAR(150) NOT NULL,
      location    VARCHAR(150) DEFAULT '',
      type        ENUM('stage','emploi') DEFAULT 'stage',
      duration    VARCHAR(100) DEFAULT '',
      salary      VARCHAR(150) DEFAULT '',
      skills      JSON DEFAULT NULL,
      description TEXT DEFAULT '',
      is_active   TINYINT(1) DEFAULT 1,
      created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );

    -- ─── Exam Calendar ──────────────────────────────────────────────
    CREATE TABLE IF NOT EXISTS exam_calendar (
      id          INT AUTO_INCREMENT PRIMARY KEY,
      subject     VARCHAR(255) NOT NULL,
      code        VARCHAR(50) DEFAULT '',
      exam_date   DATE NOT NULL,
      exam_time   TIME NOT NULL,
      room        VARCHAR(100) DEFAULT '',
      duration    VARCHAR(50) DEFAULT '2h',
      status      ENUM('scheduled','today','passed','cancelled') DEFAULT 'scheduled',
      responsible VARCHAR(150) DEFAULT '',
      is_active   TINYINT(1) DEFAULT 1,
      created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );

    -- ─── Deliberation Results ────────────────────────────────────────
    CREATE TABLE IF NOT EXISTS deliberation_results (
      id          INT AUTO_INCREMENT PRIMARY KEY,
      student_id  INT NOT NULL,
      subject     VARCHAR(255) NOT NULL,
      code        VARCHAR(50) DEFAULT '',
      semester    ENUM('S1','S2') DEFAULT 'S1',
      note_cc     DECIMAL(5,2) DEFAULT 0,
      note_tp     DECIMAL(5,2) DEFAULT 0,
      note_exam   DECIMAL(5,2) DEFAULT 0,
      coefficient DECIMAL(4,1) DEFAULT 1,
      created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      FOREIGN KEY (student_id) REFERENCES users(id) ON DELETE CASCADE,
      UNIQUE KEY unique_student_subject_sem (student_id, code, semester)
    );
  `;

  try {
    await conn.query(sql);
    console.log('✅ All 5 portal tables created successfully!');
    console.log('   - announcements');
    console.log('   - documents');
    console.log('   - job_offers');
    console.log('   - exam_calendar');
    console.log('   - deliberation_results');
  } catch (err) {
    console.error('❌ Migration error:', err.message);
  } finally {
    await conn.end();
    console.log('🔌 Connection closed.');
  }
}

migrate();
