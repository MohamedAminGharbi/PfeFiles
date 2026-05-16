const db = require('../config/db'); // Base de données MySQL.
const path = require('path');
const fs = require('fs');

// ══════════════════════════════════════════════════════════════════════════════
//  USER MANAGEMENT (existing)-
// ══════════════════════════════════════════════════════════════════════════════

// Récupérer la liste complète des utilisateurs (étudiants, profs, admins).
exports.getAllUsers = async (req, res) => {
  try {
    const [users] = await db.execute(
      'SELECT id, cin_or_email, full_name, email, telephone, niveau, department, specialite, classe, role, profile_picture, created_at FROM users ORDER BY created_at DESC'
    );
    res.status(200).json({ success: true, users });
  } catch (error) {
    console.error('Admin getAllUsers error:', error);
    res.status(500).json({ success: false, message: 'Erreur serveur.' });
  }
};

// Calculer et renvoyer les statistiques clés pour le tableau de bord web.
exports.getStats = async (req, res) => {
  try {
    // Exécution de requêtes comptant le nombre total d'entités actives.
    const [totalResult] = await db.execute('SELECT COUNT(*) as count FROM users');
    const [studentResult] = await db.execute("SELECT COUNT(*) as count FROM users WHERE role = 'student'");
    const [teacherResult] = await db.execute("SELECT COUNT(*) as count FROM users WHERE role = 'teacher'");
    const [adminResult] = await db.execute("SELECT COUNT(*) as count FROM users WHERE role = 'admin'");
    
    // Récupération des 5 derniers inscrits pour le widget "Utilisateurs récents".
    const [recentUsers] = await db.execute(
      'SELECT id, cin_or_email, full_name, role, created_at FROM users ORDER BY created_at DESC LIMIT 5'
    );
    
    const [annCount] = await db.execute('SELECT COUNT(*) as count FROM announcements WHERE is_active=1');
    const [docCount] = await db.execute('SELECT COUNT(*) as count FROM documents WHERE is_active=1');
    const [jobCount] = await db.execute('SELECT COUNT(*) as count FROM job_offers WHERE is_active=1');
    const [examCount] = await db.execute('SELECT COUNT(*) as count FROM exam_calendar WHERE is_active=1');

    res.status(200).json({
      success: true,
      stats: {
        total: totalResult[0].count,
        students: studentResult[0].count,
        teachers: teacherResult[0].count,
        admins: adminResult[0].count,
        announcements: annCount[0].count,
        documents: docCount[0].count,
        jobOffers: jobCount[0].count,
        exams: examCount[0].count,
      },
      recentUsers,
    });
  } catch (error) {
    console.error('Admin getStats error:', error);
    res.status(500).json({ success: false, message: 'Erreur serveur.' });
  }
};

exports.createUser = async (req, res) => {
  const { cin_or_email, password, full_name, email, telephone, niveau, department, specialite, classe, role } = req.body;
  if (!cin_or_email || !password || !full_name) {
    return res.status(400).json({ success: false, message: 'CIN/Email, mot de passe et nom complet sont requis.' });
  }
  try {
    const [existing] = await db.execute('SELECT id FROM users WHERE cin_or_email = ?', [cin_or_email]);
    if (existing.length > 0) {
      return res.status(409).json({ success: false, message: 'Un utilisateur avec ce CIN/Email existe déjà.' });
    }
    const [result] = await db.execute(
      'INSERT INTO users (cin_or_email, password, full_name, email, telephone, niveau, department, specialite, classe, role) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [cin_or_email, password, full_name, email || null, telephone || null, niveau || null, department || null, specialite || null, classe || null, role || 'student']
    );
    res.status(201).json({ success: true, message: 'Utilisateur créé avec succès.', userId: result.insertId });
  } catch (error) {
    console.error('Admin createUser error:', error);
    res.status(500).json({ success: false, message: 'Erreur serveur.' });
  }
};

exports.updateUser = async (req, res) => {
  const { id } = req.params;
  const { cin_or_email, full_name, email, telephone, niveau, department, specialite, classe, role, password } = req.body;
  try {
    const [existing] = await db.execute('SELECT id FROM users WHERE id = ?', [id]);
    if (existing.length === 0) return res.status(404).json({ success: false, message: 'Utilisateur non trouvé.' });
    let query, params;
    if (password) {
      query = 'UPDATE users SET cin_or_email=?, full_name=?, email=?, telephone=?, niveau=?, department=?, specialite=?, classe=?, role=?, password=? WHERE id=?';
      params = [cin_or_email, full_name, email || null, telephone || null, niveau || null, department || null, specialite || null, classe || null, role, password, id];
    } else {
      query = 'UPDATE users SET cin_or_email=?, full_name=?, email=?, telephone=?, niveau=?, department=?, specialite=?, classe=?, role=? WHERE id=?';
      params = [cin_or_email, full_name, email || null, telephone || null, niveau || null, department || null, specialite || null, classe || null, role, id];
    }
    await db.execute(query, params);
    res.status(200).json({ success: true, message: 'Utilisateur mis à jour.' });
  } catch (error) {
    console.error('Admin updateUser error:', error);
    res.status(500).json({ success: false, message: 'Erreur serveur.' });
  }
};

exports.deleteUser = async (req, res) => {
  const { id } = req.params;
  try {
    const [existing] = await db.execute('SELECT id FROM users WHERE id = ?', [id]);
    if (existing.length === 0) return res.status(404).json({ success: false, message: 'Utilisateur non trouvé.' });
    await db.execute('DELETE FROM users WHERE id = ?', [id]);
    res.status(200).json({ success: true, message: 'Utilisateur supprimé.' });
  } catch (error) {
    console.error('Admin deleteUser error:', error);
    res.status(500).json({ success: false, message: 'Erreur serveur.' });
  }
};

// ══════════════════════════════════════════════════════════════════════════════
//  ANNOUNCEMENTS
// ══════════════════════════════════════════════════════════════════════════════

exports.getAnnouncements = async (req, res) => {
  try {
    const [rows] = await db.execute('SELECT * FROM announcements ORDER BY created_at DESC');
    res.json({ success: true, announcements: rows });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

exports.createAnnouncement = async (req, res) => {
  const { title, body, author, priority, category, attachments } = req.body;
  if (!title || !body) return res.status(400).json({ success: false, message: 'Titre et corps requis.' });
  try {
    const [r] = await db.execute(
      'INSERT INTO announcements (title, body, author, priority, category, attachments) VALUES (?, ?, ?, ?, ?, ?)',
      [title, body, author || 'Administration', priority || 'info', category || 'administratif', JSON.stringify(attachments || [])]
    );
    res.status(201).json({ success: true, id: r.insertId, message: 'Annonce créée.' });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

exports.updateAnnouncement = async (req, res) => {
  const { id } = req.params;
  const { title, body, author, priority, category, attachments, is_active } = req.body;
  try {
    await db.execute(
      'UPDATE announcements SET title=?, body=?, author=?, priority=?, category=?, attachments=?, is_active=? WHERE id=?',
      [title, body, author || 'Administration', priority, category, JSON.stringify(attachments || []), is_active ?? 1, id]
    );
    res.json({ success: true, message: 'Annonce mise à jour.' });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

exports.deleteAnnouncement = async (req, res) => {
  const { id } = req.params;
  try {
    await db.execute('DELETE FROM announcements WHERE id=?', [id]);
    res.json({ success: true, message: 'Annonce supprimée.' });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

// ══════════════════════════════════════════════════════════════════════════════
//  DOCUMENTS
// ══════════════════════════════════════════════════════════════════════════════

// Lister les documents.
exports.getDocuments = async (req, res) => {
  try {
    const [rows] = await db.execute('SELECT * FROM documents ORDER BY created_at DESC');
    res.json({ success: true, documents: rows });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

// Ajouter un nouveau document avec le fichier joint.
exports.createDocument = async (req, res) => {
  const { title, subject, category, file_type } = req.body;
  if (!title) return res.status(400).json({ success: false, message: 'Titre requis.' });
  if (!req.file) return res.status(400).json({ success: false, message: 'Fichier requis.' });

  // req.file est alimenté par Multer qui a déjà sauvegardé le fichier sur le disque.
  const file_url = `/uploads/docs/${req.file.filename}`;
  const file_name = req.file.originalname;
  const bytes = req.file.size;
  
  // Formatage de la taille du fichier (MB ou KB) pour affichage.
  const file_size = bytes > 1024 * 1024
    ? `${(bytes / 1024 / 1024).toFixed(1)} MB`
    : `${Math.round(bytes / 1024)} KB`;
    
  // Extraction de l'extension du fichier (PDF, DOCX, etc.).
  const ext = path.extname(file_name).replace('.', '').toUpperCase() || file_type || 'PDF';

  try {
    const [r] = await db.execute(
      'INSERT INTO documents (title, subject, category, file_url, file_name, file_type, file_size) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [title, subject || '', category || 'cours', file_url, file_name, ext.toLowerCase(), file_size]
    );
    res.status(201).json({ success: true, id: r.insertId, file_url, message: 'Document ajouté.' });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

exports.updateDocument = async (req, res) => {
  const { id } = req.params;
  const { title, subject, category, is_active } = req.body;
  try {
    await db.execute(
      'UPDATE documents SET title=?, subject=?, category=?, is_active=? WHERE id=?',
      [title, subject || '', category || 'cours', is_active ?? 1, id]
    );
    res.json({ success: true, message: 'Document mis à jour.' });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

// Supprimer un document (de la BDD ET du disque physique).
exports.deleteDocument = async (req, res) => {
  const { id } = req.params;
  try {
    // On trouve le fichier concerné pour avoir son chemin.
    const [rows] = await db.execute('SELECT file_url FROM documents WHERE id=?', [id]);
    if (rows.length > 0) {
      const filePath = path.join(__dirname, '..', rows[0].file_url);
      if (fs.existsSync(filePath)) fs.unlinkSync(filePath); // Suppression physique pour libérer de l'espace.
    }
    await db.execute('DELETE FROM documents WHERE id=?', [id]); // Suppression SQL.
    res.json({ success: true, message: 'Document supprimé.' });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

// ══════════════════════════════════════════════════════════════════════════════
//  JOB OFFERS
// ══════════════════════════════════════════════════════════════════════════════

exports.getJobOffers = async (req, res) => {
  try {
    const [rows] = await db.execute('SELECT * FROM job_offers ORDER BY created_at DESC');
    res.json({ success: true, offers: rows });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

exports.createJobOffer = async (req, res) => {
  const { title, company, location, type, duration, salary, skills, description } = req.body;
  if (!title || !company) return res.status(400).json({ success: false, message: 'Titre et entreprise requis.' });
  try {
    const [r] = await db.execute(
      'INSERT INTO job_offers (title, company, location, type, duration, salary, skills, description) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [title, company, location || '', type || 'stage', duration || '', salary || '', JSON.stringify(skills || []), description || '']
    );
    res.status(201).json({ success: true, id: r.insertId, message: 'Offre créée.' });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

exports.updateJobOffer = async (req, res) => {
  const { id } = req.params;
  const { title, company, location, type, duration, salary, skills, description, is_active } = req.body;
  try {
    await db.execute(
      'UPDATE job_offers SET title=?, company=?, location=?, type=?, duration=?, salary=?, skills=?, description=?, is_active=? WHERE id=?',
      [title, company, location || '', type || 'stage', duration || '', salary || '', JSON.stringify(skills || []), description || '', is_active ?? 1, id]
    );
    res.json({ success: true, message: 'Offre mise à jour.' });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

exports.deleteJobOffer = async (req, res) => {
  const { id } = req.params;
  try {
    await db.execute('DELETE FROM job_offers WHERE id=?', [id]);
    res.json({ success: true, message: 'Offre supprimée.' });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

// ══════════════════════════════════════════════════════════════════════════════
//  EXAM CALENDAR
// ══════════════════════════════════════════════════════════════════════════════

exports.getExams = async (req, res) => {
  try {
    const [rows] = await db.execute('SELECT * FROM exam_calendar ORDER BY exam_date ASC, exam_time ASC');
    res.json({ success: true, exams: rows });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

exports.createExam = async (req, res) => {
  const { subject, code, exam_date, exam_time, room, duration, status, responsible } = req.body;
  if (!subject || !exam_date || !exam_time) return res.status(400).json({ success: false, message: 'Matière, date et heure requis.' });
  try {
    const [r] = await db.execute(
      'INSERT INTO exam_calendar (subject, code, exam_date, exam_time, room, duration, status, responsible) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [subject, code || '', exam_date, exam_time, room || '', duration || '2h', status || 'scheduled', responsible || '']
    );
    res.status(201).json({ success: true, id: r.insertId, message: 'Examen ajouté.' });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

exports.updateExam = async (req, res) => {
  const { id } = req.params;
  const { subject, code, exam_date, exam_time, room, duration, status, responsible, is_active } = req.body;
  try {
    await db.execute(
      'UPDATE exam_calendar SET subject=?, code=?, exam_date=?, exam_time=?, room=?, duration=?, status=?, responsible=?, is_active=? WHERE id=?',
      [subject, code || '', exam_date, exam_time, room || '', duration || '2h', status || 'scheduled', responsible || '', is_active ?? 1, id]
    );
    res.json({ success: true, message: 'Examen mis à jour.' });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

exports.deleteExam = async (req, res) => {
  const { id } = req.params;
  try {
    await db.execute('DELETE FROM exam_calendar WHERE id=?', [id]);
    res.json({ success: true, message: 'Examen supprimé.' });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

// ══════════════════════════════════════════════════════════════════════════════
//  DELIBERATION RESULTS
// ══════════════════════════════════════════════════════════════════════════════

exports.getDeliberation = async (req, res) => {
  try {
    const [rows] = await db.execute(
      `SELECT dr.*, u.full_name, u.cin_or_email, u.classe
       FROM deliberation_results dr
       JOIN users u ON dr.student_id = u.id
       ORDER BY dr.semester, dr.subject`
    );
    res.json({ success: true, results: rows });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

exports.getStudentDeliberation = async (req, res) => {
  const { student_id } = req.params;
  try {
    const [rows] = await db.execute(
      'SELECT * FROM deliberation_results WHERE student_id=? ORDER BY semester, subject',
      [student_id]
    );
    res.json({ success: true, results: rows });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

exports.createDeliberationResult = async (req, res) => {
  const { student_id, subject, code, semester, note_cc, note_tp, note_exam, coefficient } = req.body;
  if (!student_id || !subject || !semester) return res.status(400).json({ success: false, message: 'Étudiant, matière et semestre requis.' });
  try {
    const [r] = await db.execute(
      `INSERT INTO deliberation_results (student_id, subject, code, semester, note_cc, note_tp, note_exam, coefficient)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)
       ON DUPLICATE KEY UPDATE note_cc=VALUES(note_cc), note_tp=VALUES(note_tp), note_exam=VALUES(note_exam), coefficient=VALUES(coefficient)`,
      [student_id, subject, code || '', semester, note_cc || 0, note_tp || 0, note_exam || 0, coefficient || 1]
    );
    res.status(201).json({ success: true, id: r.insertId, message: 'Résultat enregistré.' });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

exports.updateDeliberationResult = async (req, res) => {
  const { id } = req.params;
  const { subject, code, semester, note_cc, note_tp, note_exam, coefficient } = req.body;
  try {
    await db.execute(
      'UPDATE deliberation_results SET subject=?, code=?, semester=?, note_cc=?, note_tp=?, note_exam=?, coefficient=? WHERE id=?',
      [subject, code || '', semester, note_cc || 0, note_tp || 0, note_exam || 0, coefficient || 1, id]
    );
    res.json({ success: true, message: 'Résultat mis à jour.' });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};

exports.deleteDeliberationResult = async (req, res) => {
  const { id } = req.params;
  try {
    await db.execute('DELETE FROM deliberation_results WHERE id=?', [id]);
    res.json({ success: true, message: 'Résultat supprimé.' });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
};
