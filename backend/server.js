const express = require('express'); // Framework web minimaliste et flexible pour Node.js.
const cors = require('cors'); // Middleware pour autoriser les requêtes Cross-Origin (ex: Flutter vers Node).
const path = require('path'); // Module natif de Node.js pour manipuler les chemins de fichiers.
require('dotenv').config(); // Charge les variables d'environnement depuis le fichier .env (sécurité).

// Importation des différentes routes de l'API.
const authRoutes   = require('./routes/authRoutes'); // Routes liées à l'authentification.
const adminRoutes  = require('./routes/adminRoutes'); // Routes réservées à l'administrateur.
const teacherRoutes = require('./routes/teacherRoutes'); // Routes spécifiques aux enseignants.
const chatRoutes   = require('./routes/chatRoutes'); // Routes du système de messagerie.
const publicRoutes = require('./routes/publicRoutes'); // Routes accessibles publiquement.
const scheduleRoutes = require('./routes/scheduleRoutes'); // Routes de gestion des emplois du temps.
const aiRoutes       = require('./routes/aiRoutes'); // Routes d'intelligence artificielle (OCR, Optimisation).

const app = express(); // Initialisation de l'application Express.
const http = require('http'); // Module HTTP natif.
const server = http.createServer(app); // Création du serveur HTTP lié à l'application Express.
const { Server } = require("socket.io"); // Importation du moteur WebSockets.
const io = new Server(server, { cors: { origin: "*" } }); // Initialisation de Socket.io avec CORS ouvert à tous.
const db = require('./config/db'); // Importation de la configuration de la base de données MySQL.

const PORT = process.env.PORT || 3000; // Définition du port d'écoute (3000 par défaut).

// Configuration des middlewares globaux.
app.use(cors()); // Active les requêtes cross-origin pour tous les domaines.
app.use(express.json()); // Parse automatiquement le corps des requêtes HTTP en JSON.
app.use('/uploads', express.static('uploads')); // Rend le dossier 'uploads' accessible publiquement (pour les images, documents).

// Serve admin dashboard website // Service du tableau de bord administrateur (Interface Web).
app.use('/admin', express.static(path.join(__dirname, 'admin-dashboard'))); // Redirige /admin vers le dossier statique contenant l'interface HTML/JS.

// Montage des routeurs sur leurs points de terminaison respectifs.
app.use('/api/auth',    authRoutes);
app.use('/api/admin',   adminRoutes);
app.use('/api/teacher', teacherRoutes);
app.use('/api/chat',    chatRoutes);
app.use('/api/public',  publicRoutes);
app.use('/api/schedule', scheduleRoutes);
app.use('/api/ai',       aiRoutes);

// Route par défaut (racine) pour tester rapidement si le backend répond.
app.get('/', (req, res) => {
  res.send('ISET Portal API is running!'); // Réponse simple textuelle.
});

// Health check endpoint — useful for debugging from Flutter // Endpoint de vérification de santé.
app.get('/api/health', (req, res) => {
  res.status(200).json({ status: 'ok', message: 'ISET Portal API is up and running' }); // Réponse JSON structurée pour certifier le bon fonctionnement.
});

// --- SOCKET.IO LOGIC --- // Logique de communication en temps réel.
io.on('connection', (socket) => { // Écouteur déclenché chaque fois qu'un client (téléphone, web) se connecte.
  console.log(`🔌 User connected: ${socket.id}`); // Log de confirmation dans la console du serveur.

  // Join a specific room // L'utilisateur rejoint une 'salle' spécifique (ex: groupe de classe).
  socket.on('join_room', (roomId) => {
    socket.join(roomId); // Action d'intégration à la salle via l'API Socket.io.
    console.log(`User ${socket.id} joined room ${roomId}`); // Log de suivi.
  });

  // Handle new message // Gestion de la réception d'un nouveau message depuis un client.
  socket.on('send_message', async (data) => {
    // data: { roomId, userId, content, userName, userAvatar, userRole, attachmentUrl, attachmentType } // Payload attendu.
    try {
      // 1. Save to DB // Sauvegarde pérenne dans la base de données MySQL.
      const [res] = await db.query(
        'INSERT INTO chat_messages (room_id, user_id, content, attachment_url, attachment_type) VALUES (?, ?, ?, ?, ?)',
        [data.roomId, data.userId, data.content || '', data.attachmentUrl || null, data.attachmentType || 'none']
      );

      // 2. Broadcast to room // Rediffusion du message enregistré à TOUS les utilisateurs présents dans cette salle.
      const msgOut = {
        id: res.insertId, // L'identifiant généré par la base de données.
        room_id: data.roomId,
        user_id: data.userId,
        content: data.content || '',
        attachment_url: data.attachmentUrl || null,
        attachment_type: data.attachmentType || 'none',
        created_at: new Date().toISOString(), // Date de création au format ISO (standard).
        user_name: data.userName, // Informations de l'expéditeur passées directement.
        user_role: data.userRole,
        user_avatar: data.userAvatar
      };
      io.to(data.roomId).emit('new_message', msgOut); // Diffusion ciblée (Emit) à la salle.

    } catch (err) { // Capture des erreurs SQL potentielles.
      console.error('Socket message save error:', err); // Trace de l'erreur côté serveur.
    }
  });

  socket.on('disconnect', () => { // Événement déclenché lors d'une perte de connexion (fermeture de l'app).
    console.log(`🔌 User disconnected: ${socket.id}`); // Log de déconnexion.
  });
});

// Lancement global du serveur d'écoute.
server.listen(PORT, () => {
  console.log(`🚀 Server is running on http://localhost:${PORT}`); // Message serveur local.
  console.log(`   Flutter devices should use: http://192.168.0.248:${PORT}/api`); // Indication utile pour l'IP réseau.
  console.log(`   Admin Dashboard: http://localhost:${PORT}/admin/`); // Accès interface d'administration.
});
