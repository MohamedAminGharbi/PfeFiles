const db = require('../config/db'); // Configuration de la base de données.

// Méthode pour récupérer les "Salons" (Rooms) auxquels l'utilisateur a accès.
exports.getRooms = async (req, res) => {
  try {
    const userId = req.user.id; // Identifiant de l'utilisateur extrait du token JWT.
    const userRole = req.user.role; // Rôle (student, teacher, etc.).
    
    // First, fetch user's class (if any) to create/get dynamic room
    // 1. On cherche la classe de l'étudiant (ex: DSI2.1) pour lui donner accès à son salon privé.
    const [userRows] = await db.query('SELECT classe FROM users WHERE id = ?', [userId]);
    const userClass = userRows.length > 0 ? userRows[0].classe : null;

    // Fetch all global and club rooms
    // 2. On récupère les salons publics (Général, Clubs de l'ISET).
    let [rooms] = await db.query('SELECT * FROM chat_rooms WHERE type IN ("global", "club") ORDER BY created_at ASC');
    
    // If user has a class, ensure a room exists for it
    // 3. Si l'utilisateur a une classe, on vérifie que le salon de cette classe existe.
    if (userClass && userClass.trim() !== '') {
      const className = userClass.trim();
      let [classRooms] = await db.query('SELECT * FROM chat_rooms WHERE type = "class" AND name = ?', [className]);
      
      // S'il n'existe pas encore dans la base, on le crée à la volée.
      if (classRooms.length === 0) {
        const [insertRes] = await db.query('INSERT INTO chat_rooms (name, type) VALUES (?, "class")', [className]);
        classRooms = [{
          id: insertRes.insertId,
          name: className,
          type: 'class'
        }];
      }
      // On ajoute le salon de la classe à la liste finale.
      rooms = [...rooms, classRooms[0]];
    }

    res.json({ success: true, rooms }); // Envoi de la liste au frontend.
  } catch (err) {
    console.error('Error fetching rooms:', err);
    res.status(500).json({ success: false, message: 'Erreur serveur' });
  }
};

// Méthode pour récupérer l'historique des messages d'un salon spécifique.
exports.getMessages = async (req, res) => {
  try {
    const roomId = req.params.roomId; // ID du salon demandé.
    
    // Fetch last 50 messages
    // Jointure SQL : On récupère les 100 derniers messages (m) ET les infos de leurs auteurs (u).
    const [messages] = await db.query(`
      SELECT m.id, m.content, m.attachment_url, m.attachment_type, m.created_at, m.user_id, u.full_name as user_name, u.role as user_role, u.profile_picture as user_avatar
      FROM chat_messages m
      JOIN users u ON m.user_id = u.id
      WHERE m.room_id = ?
      ORDER BY m.created_at ASC
      LIMIT 100
    `, [roomId]);

    res.json({ success: true, messages }); // Envoi des messages.
  } catch (err) {
    console.error('Error fetching messages:', err);
    res.status(500).json({ success: false, message: 'Erreur serveur' });
  }
};

// Méthode pour gérer l'upload de fichiers (images, pdf) dans le chat.
exports.uploadChatFile = (req, res) => {
  try {
    if (!req.file) { // Vérification de la présence d'un fichier.
      return res.status(400).json({ success: false, message: 'Aucun fichier téléchargé' });
    }

    // Determine type // Analyse du type de fichier via son MimeType.
    const mime = req.file.mimetype;
    let type = 'document'; // Par défaut, on considère que c'est un document (PDF, Word).
    if (mime.startsWith('image/')) type = 'image'; // Si ça commence par "image/" (png, jpeg).
    if (mime.startsWith('video/')) type = 'video'; // Si ça commence par "video/".

    // Build URL (Assuming server runs on same host/port serving static from /uploads)
    // Server currently serves root /uploads as static. Path is uploads/chat/...
    // Let's use relative so frontend can prepend baseUrl
    // Chemin relatif public pour que Flutter puisse afficher l'image/fichier.
    const fileUrl = `/uploads/chat/${req.file.filename}`;

    res.json({
      success: true,
      fileUrl: fileUrl, // URL de téléchargement.
      fileType: type // Indicateur pour Flutter (pour savoir s'il faut afficher l'image ou l'icône de document).
    });
  } catch (err) {
    console.error('Upload chat file error:', err);
    res.status(500).json({ success: false, message: 'Erreur serveur lors du téléchargement' });
  }
};
