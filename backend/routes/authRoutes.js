const express = require('express'); // Importation d'Express.
const router = express.Router(); // Création d'un module de routage (mini-application pour isoler les routes).
const authController = require('../controllers/authController'); // Importation du contrôleur gérant la logique métier.
const multer = require('multer'); // Package pour gérer l'upload de fichiers "multipart/form-data".
const path = require('path'); // Outil pour manipuler les extensions et chemins de fichiers.

// Configure Multer Storage for profile pictures // Configuration du disque de stockage pour les photos de profil.
const storage = multer.diskStorage({
  destination: function (req, file, cb) { // Définition du dossier de destination.
    cb(null, 'uploads/'); // Les fichiers atterriront dans le dossier racine "uploads/".
  },
  filename: function (req, file, cb) { // Définition de la règle de nommage du fichier.
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9); // Suffixe aléatoire pour éviter d'écraser des fichiers du même nom.
    cb(null, req.body.userId + '-' + uniqueSuffix + path.extname(file.originalname)); // Le nom final: userId-timestamp.png.
  }
}); // Fin configuration stockage.

// Setup multer upload middleware accepting single file under 'avatar' key // Paramétrage du middleware Multer.
const upload = multer({ 
  storage: storage, // Application du moteur défini ci-dessus.
  limits: { fileSize: 5 * 1024 * 1024 } // 5MB limit // Sécurité: refus des fichiers trop lourds.
}); // Fin middleware Multer.

// --- ROUTES AUTHENTIFICATION DE BASE ---
router.post('/register', authController.register); // Route pour créer un nouveau compte (étudiant par défaut).
router.post('/login', authController.login); // Route de vérification des identifiants (mot de passe normal).
router.post('/upload-avatar', upload.single('avatar'), authController.uploadAvatar); // Route permettant de changer sa photo (utilise multer avant le contrôleur).
router.post('/change-password', authController.changePassword); // Route pour qu'un utilisateur connecté change son mot de passe.

// --- ROUTES AUTHENTIFICATION AVANCÉES ---
router.post('/google', authController.googleLogin); // Ajout de la route pour s'authentifier de manière transparente via Google SSO.
router.post('/forgot-password', authController.forgotPassword); // Ajout de la route pour demander un code de réinitialisation à 6 chiffres par email.
router.post('/verify-reset-code', authController.verifyResetCode); // Ajout de la route pour vérifier si le code saisi est valide.
router.post('/reset-password', authController.resetPassword); // Ajout de la route pour modifier le mot de passe oublié après validation.

// --- ROUTES PRÉFÉRENCES ---
router.get('/notifications/settings/:id', authController.getNotificationSettings); // Route pour récupérer les préférences de notifications d'un utilisateur.
router.put('/notifications/settings/:id', authController.updateNotificationSettings); // Route pour mettre à jour les préférences de notifications.

module.exports = router; // Exporte ce routeur pour qu'il soit attaché dans server.js.
