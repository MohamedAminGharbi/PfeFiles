const express = require('express'); // Framework web.
const router = express.Router(); // Routeur.
const chatController = require('../controllers/chatController'); // Logique métier du chat.
const { verifyToken } = require('../middleware/authMiddleware'); // Gardien de sécurité.
const multer = require('multer'); // Gestionnaire de fichiers (images, pdfs envoyés dans le chat).
const path = require('path');
const fs = require('fs');

// Ensure chat upload directory exists // Vérifie la présence du dossier de stockage des pièces jointes du chat.
const chatUploadsDir = path.join(__dirname, '../uploads/chat');
if (!fs.existsSync(chatUploadsDir)) {
  fs.mkdirSync(chatUploadsDir, { recursive: true }); // Crée le dossier s'il manque.
}

// Configure Multer Storage for chat files // Configuration physique du stockage des fichiers du chat.
const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, 'uploads/chat/'); // Dossier cible.
  },
  filename: function (req, file, cb) {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9); // Horodatage unique.
    cb(null, 'chat-' + uniqueSuffix + path.extname(file.originalname)); // Préfixe "chat-" pour identifier la source.
  }
});

const upload = multer({ 
  storage: storage,
  limits: { fileSize: 20 * 1024 * 1024 } // 20MB limit for general files // Tolérance jusqu'à 20 Mo par pièce jointe.
});

// Les routes sont protégées : un token valide (verifyToken) est requis pour discuter.
router.get('/rooms', verifyToken, chatController.getRooms); // Récupère la liste des salons (ex: groupes de classe).
router.get('/rooms/:roomId/messages', verifyToken, chatController.getMessages); // Récupère l'historique des messages d'un salon.
router.post('/upload', verifyToken, upload.single('file'), chatController.uploadChatFile); // Envoie d'une image/document dans le chat.

module.exports = router;

