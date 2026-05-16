const express = require('express'); // Importation du module Express.
const router  = express.Router(); // Création d'un mini-routeur modulaire.
const multer  = require('multer'); // Package de gestion de l'upload de fichiers (documents PDF, Word, etc.).
const path    = require('path'); // Module Node.js de gestion des chemins.
const fs      = require('fs'); // Module natif File System pour interagir avec le disque.
const adminController = require('../controllers/adminController'); // Importation de toute la logique d'administration.
const { verifyToken, isAdmin } = require('../middleware/authMiddleware'); // Importation des gardiens de sécurité (Middlewares).

// ── Multer — document uploads ─────────────────────────────────────────────────
// Configuration de l'espace de stockage physique pour les documents téléversés par l'admin.
const docsDir = path.join(__dirname, '..', 'uploads', 'docs'); // Dossier cible : /backend/uploads/docs
if (!fs.existsSync(docsDir)) fs.mkdirSync(docsDir, { recursive: true }); // Crée le dossier s'il n'existe pas.

const docStorage = multer.diskStorage({
  destination: (_, __, cb) => cb(null, docsDir), // Destination des fichiers.
  filename: (_, file, cb) => {
    // Génère un nom unique pour éviter d'écraser des fichiers du même nom.
    const unique = `${Date.now()}-${Math.round(Math.random() * 1e6)}`;
    cb(null, unique + path.extname(file.originalname)); // Conserve l'extension d'origine (.pdf, .docx).
  },
});
// Limite la taille des documents uploadés à 50 Mo.
const uploadDoc = multer({ storage: docStorage, limits: { fileSize: 50 * 1024 * 1024 } });

// Combinaison des deux verrous de sécurité : L'utilisateur doit être connecté (verifyToken) ET être un administrateur (isAdmin).
const guard = [verifyToken, isAdmin]; 

// ── Stats ─────────────────────────────────────────────────────────────────────
router.get('/stats', guard, adminController.getStats); // Retourne les statistiques globales pour le dashboard Web.

// ── Users ─────────────────────────────────────────────────────────────────────
// Gestion complète du cycle de vie (CRUD) des utilisateurs.
router.get   ('/users',     guard, adminController.getAllUsers); // Lister tous les utilisateurs.
router.post  ('/users',     guard, adminController.createUser); // Ajouter un utilisateur.
router.put   ('/users/:id', guard, adminController.updateUser); // Modifier un utilisateur.
router.delete('/users/:id', guard, adminController.deleteUser); // Supprimer un utilisateur.

// ── Announcements ─────────────────────────────────────────────────────────────
// Gestion des annonces diffusées sur l'application mobile.
router.get   ('/announcements',     guard, adminController.getAnnouncements);
router.post  ('/announcements',     guard, adminController.createAnnouncement);
router.put   ('/announcements/:id', guard, adminController.updateAnnouncement);
router.delete('/announcements/:id', guard, adminController.deleteAnnouncement);

// ── Documents ─────────────────────────────────────────────────────────────────
// Gestion de la bibliothèque de documents (avec upload de fichier physique).
router.get   ('/documents',     guard, adminController.getDocuments);
router.post  ('/documents',     guard, uploadDoc.single('file'), adminController.createDocument); // Le middleware multer intercepte le fichier avant le contrôleur.
router.put   ('/documents/:id', guard, adminController.updateDocument);
router.delete('/documents/:id', guard, adminController.deleteDocument);

// ── Job Offers ────────────────────────────────────────────────────────────────
// Gestion des offres de stages et d'emplois.
router.get   ('/job-offers',     guard, adminController.getJobOffers);
router.post  ('/job-offers',     guard, adminController.createJobOffer);
router.put   ('/job-offers/:id', guard, adminController.updateJobOffer);
router.delete('/job-offers/:id', guard, adminController.deleteJobOffer);

// ── Exam Calendar ─────────────────────────────────────────────────────────────
// Gestion de la planification des examens.
router.get   ('/exams',     guard, adminController.getExams);
router.post  ('/exams',     guard, adminController.createExam);
router.put   ('/exams/:id', guard, adminController.updateExam);
router.delete('/exams/:id', guard, adminController.deleteExam);

// ── Deliberation ──────────────────────────────────────────────────────────────
// Gestion centralisée des notes et délibérations automatisées.
router.get   ('/deliberation',                 guard, adminController.getDeliberation); // Liste générale.
router.post  ('/deliberation',                 guard, adminController.createDeliberationResult); // Ajout manuel.
router.put   ('/deliberation/:id',             guard, adminController.updateDeliberationResult); // Modification d'une note.
router.delete('/deliberation/:id',             guard, adminController.deleteDeliberationResult); // Retrait d'un résultat.
router.get   ('/deliberation/student/:student_id', guard, adminController.getStudentDeliberation); // Bulletin d'un étudiant spécifique.

module.exports = router; // Exportation pour l'enregistrer dans server.js.
