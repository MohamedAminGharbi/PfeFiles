/**
 * publicRoutes.js
 * Read-only endpoints used by the Flutter mobile app (no auth required).
 * Fichier contenant les points d'accès en "lecture seule" pour l'application mobile Flutter.
 * Ces routes ne nécessitent pas d'authentification (pas de token requis) pour faciliter
 * l'affichage public des actualités et documents du portail.
 */
const express = require('express'); // Framework web pour créer les routes.
const router  = express.Router(); // Instance de routeur modulaire.
const db      = require('../config/db'); // Connexion à la base de données.

// ── Announcements ─────────────────────────────────────────────────────────────
router.get('/announcements', async (req, res) => { // Récupérer la liste des annonces actives.
  try {
    const [rows] = await db.execute(
      'SELECT * FROM announcements WHERE is_active=1 ORDER BY created_at DESC' // Les plus récentes en premier.
    );
    res.json({ success: true, announcements: rows }); // Renvoi en JSON à l'application.
  } catch (e) { res.status(500).json({ success: false, message: e.message }); } // Gestion d'erreur propre.
});

// ── Documents ─────────────────────────────────────────────────────────────────
router.get('/documents', async (req, res) => { // Récupérer la liste des documents officiels.
  try {
    const [rows] = await db.execute(
      'SELECT * FROM documents WHERE is_active=1 ORDER BY created_at DESC'
    );
    res.json({ success: true, documents: rows });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
});

// ── Job Offers ────────────────────────────────────────────────────────────────
router.get('/job-offers', async (req, res) => { // Récupérer les offres de stages et d'emplois.
  try {
    const [rows] = await db.execute(
      'SELECT * FROM job_offers WHERE is_active=1 ORDER BY created_at DESC'
    );
    res.json({ success: true, offers: rows });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
});

// ── Exam Calendar ─────────────────────────────────────────────────────────────
router.get('/exams', async (req, res) => { // Récupérer le calendrier des examens.
  try {
    const [rows] = await db.execute(
      'SELECT * FROM exam_calendar WHERE is_active=1 ORDER BY exam_date ASC, exam_time ASC' // Ordonné par date et heure croissantes.
    );
    res.json({ success: true, exams: rows });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
});

// ── Deliberation — per student ────────────────────────────────────────────────
// /!\ Cette route est théoriquement "publique" ici, mais en production, il serait préférable 
// de la protéger pour que seul l'étudiant concerné (ou un admin) puisse y accéder.
router.get('/deliberation/:student_id', async (req, res) => { // Récupérer les résultats d'un étudiant via son ID.
  const { student_id } = req.params;
  try {
    const [rows] = await db.execute(
      'SELECT * FROM deliberation_results WHERE student_id=? ORDER BY semester, subject', // Organisé par semestre et par matière.
      [student_id]
    );
    res.json({ success: true, results: rows });
  } catch (e) { res.status(500).json({ success: false, message: e.message }); }
});

module.exports = router; // Exportation du routeur.
