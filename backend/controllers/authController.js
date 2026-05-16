const jwt = require('jsonwebtoken'); // Bibliothèque pour générer et vérifier les tokens d'authentification (JWT).
const db = require('../config/db'); // Base de données.
const speakeasy = require('speakeasy'); // Bibliothèque pour l'authentification à double facteur (2FA).
const qrcode = require('qrcode'); // Générateur de QR Code pour le 2FA.

// --- INSCRIPTION (Register) ---
// Méthode pour créer un nouveau compte étudiant.
exports.register = async (req, res) => {
  const { cin_or_email, password, full_name } = req.body; // Récupération des données du formulaire Flutter.

  if (!cin_or_email || !password || !full_name) {
    return res.status(400).json({ message: 'Veuillez remplir tous les champs' });
  }

  try {
    // Vérification de l'existence préalable d'un compte avec ce CIN ou Email.
    const [existingUsers] = await db.execute(
      'SELECT * FROM users WHERE cin_or_email = ?',
      [cin_or_email]
    );

    if (existingUsers.length > 0) {
      return res.status(409).json({ message: 'Un utilisateur avec ce CIN ou Email existe déjà' });
    }

    // Use plain text password as requested // (Note de sécurité : En production, toujours utiliser bcrypt pour hasher les mots de passe).
    const [result] = await db.execute(
      'INSERT INTO users (cin_or_email, password, full_name, role) VALUES (?, ?, ?, ?)',
      [cin_or_email, password, full_name, 'student'] // Par défaut, tout nouvel inscrit est un "student".
    );

    res.status(201).json({ message: 'Inscription réussie', userId: result.insertId }); // Retourne l'ID généré.
  } catch (error) {
    console.error('Registration error:', error);
    res.status(500).json({ message: 'Erreur serveur lors de l\'inscription' });
  }
};

// --- CONNEXION (Login) ---
// Vérifie les identifiants et renvoie un Token JWT.
exports.login = async (req, res) => {
  const { cin_or_email, password } = req.body;

  if (!cin_or_email || !password) {
    return res.status(400).json({ message: 'Veuillez fournir le CIN/Email et le mot de passe' });
  }

  try {
    const [users] = await db.execute(
      'SELECT * FROM users WHERE cin_or_email = ?',
      [cin_or_email]
    );

    if (users.length === 0) { // Aucun utilisateur trouvé.
      return res.status(401).json({ message: 'Identifiants incorrects' });
    }

    const user = users[0];

    // Use plain text comparison // Comparaison du mot de passe en texte clair (à remplacer par bcrypt en prod).
    if (password !== user.password) {
      return res.status(401).json({ message: 'Identifiants incorrects' });
    }

    // Check 2FA // Vérification de l'authentification à double facteur (si activée).
    if (user.two_factor_enabled === 1) {
      return res.status(200).json({ // On bloque la connexion complète et on demande le code 2FA.
        require2FA: true,
        userId: user.id,
        message: 'Authentification à double facteur requise'
      });
    }

    // Génération du "passeport" (Token JWT) crypté contenant l'ID et le rôle.
    const token = jwt.sign(
      { id: user.id, role: user.role },
      process.env.JWT_SECRET || 'votre_cle_secrete_jwt', // Clé de cryptage du serveur.
      { expiresIn: '24h' } // Durée de validité.
    );

    // Retourne le profil complet à l'application.
    res.status(200).json({
      message: 'Connexion réussie',
      token,
      user: {
        id: user.id,
        cin_or_email: user.cin_or_email,
        full_name: user.full_name,
        role: user.role,
        email: user.email,
        telephone: user.telephone,
        niveau: user.niveau,
        department: user.department,
        specialite: user.specialite,
        classe: user.classe,
        profile_picture: user.profile_picture
      }
    });

  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ message: 'Erreur serveur lors de la connexion' });
  }
};

// --- GESTION DU PROFIL ---
// Méthode pour uploader/mettre à jour la photo de profil.
exports.uploadAvatar = async (req, res) => {
  try {
    const userId = req.body.userId; // Sent from Flutter backend
    if (!req.file) { // Vérifie que l'image a bien été envoyée par multer.
      return res.status(400).json({ success: false, message: 'Aucun fichier téléchargé' });
    }
    
    // Construct the public URL path // Chemin relatif de l'image (pour l'affichage web/mobile).
    const fileUrl = `/uploads/${req.file.filename}`;
    
    // Update the database // Mise à jour dans la base.
    await db.execute(
      'UPDATE users SET profile_picture = ? WHERE id = ?',
      [fileUrl, userId]
    );

    return res.status(200).json({
      success: true,
      message: 'Photo de profil mise à jour',
      profile_picture: fileUrl
    });
  } catch (error) {
    console.error('Upload avatar error:', error);
    return res.status(500).json({ success: false, message: "Erreur lors du traitement de l'image" });
  }
};

exports.changePassword = async (req, res) => {
  const { userId, oldPassword, newPassword } = req.body;
  console.log(`Received change-password request for userId: ${userId}`);

  if (!userId || !oldPassword || !newPassword) {

    return res.status(400).json({ message: 'Veuillez remplir tous les champs' });
  }

  try {
    const [users] = await db.execute(
      'SELECT password FROM users WHERE id = ?',
      [userId]
    );

    if (users.length === 0) {
      return res.status(404).json({ message: 'Utilisateur non trouvé' });
    }

    const user = users[0];

    // Verify old password (plain text)
    if (oldPassword !== user.password) {
      return res.status(401).json({ message: 'Ancien mot de passe incorrect' });
    }

    // Update DB with plain text password
    await db.execute(
      'UPDATE users SET password = ? WHERE id = ?',
      [newPassword, userId]
    );


    res.status(200).json({ message: 'Mot de passe mis à jour avec succès' });

  } catch (error) {
    console.error('Change password error:', error);
    res.status(500).json({ message: 'Erreur serveur lors de la mise à jour du mot de passe' });
  }
};

exports.generate2FA = async (req, res) => {
  try {
    const userId = req.user.id;
    
    // Check if 2FA already fully enabled
    const [users] = await db.execute('SELECT two_factor_enabled FROM users WHERE id = ?', [userId]);
    if (users.length && users[0].two_factor_enabled === 1) {
      return res.status(400).json({ message: 'L\'authentification à deux facteurs est déjà activée pour ce compte' });
    }

    const secret = speakeasy.generateSecret({
      name: 'ISET Portal',
    });

    // We store the secret temporarily or update it
    await db.execute('UPDATE users SET two_factor_secret = ? WHERE id = ?', [secret.base32, userId]);

    qrcode.toDataURL(secret.otpauth_url, (err, data_url) => {
      if (err) return res.status(500).json({ message: 'Erreur lors de la génération du QR code' });
      res.status(200).json({
        secret: secret.base32,
        qr_code: data_url
      });
    });
  } catch (error) {
    console.error('Generate 2FA error:', error);
    res.status(500).json({ message: 'Erreur serveur' });
  }
};

exports.enable2FA = async (req, res) => {
  try {
    const userId = req.user.id;
    const { token } = req.body;

    if (!token) return res.status(400).json({ message: 'Veuillez fournir le code à 6 chiffres' });

    const [users] = await db.execute('SELECT two_factor_secret FROM users WHERE id = ?', [userId]);
    if (users.length === 0) return res.status(404).json({ message: 'Utilisateur non trouvé' });

    const secret = users[0].two_factor_secret;
    if (!secret) return res.status(400).json({ message: 'La configuration 2FA n\'a pas encore été initialisée' });

    const verified = speakeasy.totp.verify({
      secret: secret,
      encoding: 'base32',
      token: token,
      window: 1 // allows 1 period before or after
    });

    if (verified) {
      await db.execute('UPDATE users SET two_factor_enabled = 1 WHERE id = ?', [userId]);
      return res.status(200).json({ message: 'Authentification à deux facteurs activée avec succès', success: true });
    } else {
      return res.status(400).json({ message: 'Code incorrect ou expiré', success: false });
    }
  } catch (error) {
    console.error('Enable 2FA error:', error);
    res.status(500).json({ message: 'Erreur serveur' });
  }
};

exports.verifyLogin2FA = async (req, res) => {
  try {
    const { userId, token } = req.body;

    if (!userId || !token) {
      return res.status(400).json({ message: 'Veuillez fournir l\'ID utilisateur et le code' });
    }

    const [users] = await db.execute('SELECT * FROM users WHERE id = ?', [userId]);

    if (users.length === 0) {
      return res.status(401).json({ message: 'Identifiants invalides' });
    }

    const user = users[0];

    // Verify code
    const verified = speakeasy.totp.verify({
      secret: user.two_factor_secret,
      encoding: 'base32',
      token: token,
      window: 1
    });

    if (!verified) {
      return res.status(401).json({ message: 'Code incorrect ou expiré' });
    }

    // Success - sign full JWT
    const jwtToken = jwt.sign(
      { id: user.id, role: user.role },
      process.env.JWT_SECRET || 'votre_cle_secrete_jwt',
      { expiresIn: '24h' }
    );

    res.status(200).json({
      message: 'Connexion réussie',
      token: jwtToken,
      user: {
        id: user.id,
        cin_or_email: user.cin_or_email,
        full_name: user.full_name,
        role: user.role,
        email: user.email,
        telephone: user.telephone,
        niveau: user.niveau,
        department: user.department,
        specialite: user.specialite,
        classe: user.classe,
        profile_picture: user.profile_picture
      }
    });
  } catch (error) {
    console.error('Verify 2FA login error:', error);
    res.status(500).json({ message: 'Erreur serveur' });
  }
};


exports.googleLogin = async (req, res) => { // Méthode pour la connexion via Google
  const { email, full_name, profile_picture } = req.body; // Récupération des informations de Google depuis le corps de la requête
  if (!email) return res.status(400).json({ message: 'Email manquant' }); // Vérification de la présence de l'email

  try { // Début du bloc de traitement sécurisé
    const [users] = await db.execute('SELECT * FROM users WHERE cin_or_email = ? OR email = ?', [email, email]); // Recherche de l'utilisateur dans la base de données
    let user; // Déclaration de la variable utilisateur
    if (users.length === 0) { // Si l'utilisateur n'existe pas, création d'un nouveau compte
      const [result] = await db.execute( // Exécution de la requête d'insertion
        'INSERT INTO users (cin_or_email, email, password, full_name, profile_picture, role) VALUES (?, ?, ?, ?, ?, ?)',
        [email, email, 'google_sso', full_name || 'Utilisateur Google', profile_picture || '', 'student'] // Valeurs par défaut, rôle 'student'
      );
      user = { id: result.insertId, cin_or_email: email, email: email, full_name: full_name, profile_picture: profile_picture, role: 'student' }; // Affectation des données du nouvel utilisateur
    } else { // Si l'utilisateur existe déjà
      user = users[0]; // Récupération de l'utilisateur existant
    }
    
    const token = jwt.sign( // Génération d'un token JWT pour la session
      { id: user.id, role: user.role }, // Payload du token
      process.env.JWT_SECRET || 'votre_cle_secrete_jwt', // Clé secrète
      { expiresIn: '24h' } // Durée de validité du token
    );

    res.status(200).json({ // Réponse de succès avec les données de l'utilisateur
      message: 'Connexion Google réussie', // Message de succès
      token, // Jeton d'authentification
      user: { // Objet contenant les détails de l'utilisateur
        id: user.id, // Identifiant
        cin_or_email: user.cin_or_email, // Identifiant de connexion
        full_name: user.full_name, // Nom complet
        role: user.role, // Rôle (student, teacher, admin)
        email: user.email, // Adresse email
        telephone: user.telephone, // Numéro de téléphone
        niveau: user.niveau, // Niveau d'études
        department: user.department, // Département
        specialite: user.specialite, // Spécialité
        classe: user.classe, // Classe
        profile_picture: user.profile_picture // URL de l'avatar
      }
    }); // Fin de la réponse
  } catch (error) { // Gestion des erreurs potentielles
    console.error('Google login error:', error); // Log de l'erreur dans la console serveur
    res.status(500).json({ message: 'Erreur serveur lors de la connexion Google' }); // Réponse d'erreur au client
  } // Fin du bloc try-catch
}; // Fin de la méthode googleLogin

const resetCodes = {}; // Dictionnaire temporaire en mémoire pour stocker les codes de réinitialisation

exports.forgotPassword = async (req, res) => { // Méthode pour demander la réinitialisation du mot de passe
  const { email } = req.body; // Extraction de l'email fourni par l'utilisateur
  if (!email) return res.status(400).json({ message: 'Email requis' }); // Vérification que l'email n'est pas vide

  try { // Bloc try pour exécuter la requête en base de données
    const [users] = await db.execute('SELECT * FROM users WHERE cin_or_email = ? OR email = ?', [email, email]); // Recherche de l'utilisateur par son email
    if (users.length === 0) { // Si aucun compte ne correspond
      return res.status(404).json({ message: 'Aucun compte trouvé avec cet email' }); // Retour d'une erreur 404
    } // Fin de la vérification de l'utilisateur

    const code = Math.floor(100000 + Math.random() * 900000).toString(); // Génération d'un code aléatoire à 6 chiffres
    resetCodes[email] = { code, expires: Date.now() + 15 * 60 * 1000 }; // Stockage du code avec une expiration de 15 minutes

    console.log(`Reset code for ${email} is ${code}`); // Affichage du code dans la console (simulation d'envoi d'email)

    res.status(200).json({ message: 'Code de vérification envoyé à votre email', simulated_code: code }); // Envoi d'une réponse positive incluant le code pour le test
  } catch (error) { // Capture des erreurs de base de données
    console.error('Forgot password error:', error); // Log de l'erreur
    res.status(500).json({ message: 'Erreur serveur' }); // Message d'erreur générique
  } // Fin du try-catch
}; // Fin de la méthode forgotPassword

exports.verifyResetCode = async (req, res) => { // Méthode pour vérifier si le code saisi par l'utilisateur est correct
  const { email, code } = req.body; // Récupération de l'email et du code depuis le corps de la requête
  if (!email || !code) return res.status(400).json({ message: 'Email et code requis' }); // Validation des entrées

  const record = resetCodes[email]; // Récupération de l'enregistrement associé à cet email
  if (!record || record.code !== code || record.expires < Date.now()) { // Vérification de l'existence, de la correspondance et de la validité temporelle du code
    return res.status(400).json({ message: 'Code invalide ou expiré' }); // Erreur si l'une des conditions n'est pas remplie
  } // Fin de la validation du code

  res.status(200).json({ message: 'Code vérifié avec succès' }); // Renvoi d'un message de succès
}; // Fin de la méthode verifyResetCode

exports.resetPassword = async (req, res) => { // Méthode pour définir le nouveau mot de passe après vérification
  const { email, code, newPassword } = req.body; // Récupération des données nécessaires
  if (!email || !code || !newPassword) return res.status(400).json({ message: 'Tous les champs sont requis' }); // Vérification de la présence de toutes les données

  const record = resetCodes[email]; // Récupération du code en mémoire
  if (!record || record.code !== code || record.expires < Date.now()) { // Nouvelle vérification par sécurité avant modification
    return res.status(400).json({ message: 'Code invalide ou expiré' }); // Renvoi d'une erreur si le code a expiré entre temps
  } // Fin de la double vérification

  try { // Tentative de mise à jour dans la base de données
    await db.execute('UPDATE users SET password = ? WHERE cin_or_email = ? OR email = ?', [newPassword, email, email]); // Mise à jour du mot de passe de l'utilisateur
    delete resetCodes[email]; // Suppression du code utilisé pour éviter la réutilisation
    res.status(200).json({ message: 'Mot de passe réinitialisé avec succès' }); // Confirmation de réussite au client
  } catch (error) { // Capture des erreurs éventuelles de base de données
    console.error('Reset password error:', error); // Journalisation
    res.status(500).json({ message: 'Erreur serveur' }); // Renvoi de l'erreur
  } // Fin du bloc catch
};

exports.getNotificationSettings = async (req, res) => { // Méthode pour récupérer les paramètres de notification
  const userId = req.params.id; // Récupération de l'ID utilisateur depuis les paramètres de l'URL
  if (!userId) return res.status(400).json({ message: 'ID utilisateur manquant' }); // Vérification de la présence de l'ID

  try { // Début du bloc try
    const [users] = await db.execute('SELECT push_notifications, email_notifications FROM users WHERE id = ?', [userId]); // Requête pour récupérer les paramètres
    if (users.length === 0) return res.status(404).json({ message: 'Utilisateur introuvable' }); // Si l'utilisateur n'existe pas

    res.status(200).json({ // Succès
      success: true, // Statut de réussite
      data: { // Données renvoyées
        push_notifications: users[0].push_notifications === 1, // Conversion en booléen
        email_notifications: users[0].email_notifications === 1 // Conversion en booléen
      } // Fin des données
    }); // Fin de la réponse
  } catch (error) { // En cas d'erreur
    console.error('Get notifications settings error:', error); // Log de l'erreur
    res.status(500).json({ success: false, message: 'Erreur serveur' }); // Réponse d'erreur serveur
  } // Fin du bloc catch
}; // Fin de la méthode getNotificationSettings

exports.updateNotificationSettings = async (req, res) => { // Méthode pour mettre à jour les paramètres de notification
  const userId = req.params.id; // Récupération de l'ID de l'utilisateur
  const { push_notifications, email_notifications } = req.body; // Récupération des nouveaux paramètres depuis le corps de la requête

  if (!userId) return res.status(400).json({ message: 'ID utilisateur manquant' }); // Vérification de l'ID

  try { // Début du bloc try
    await db.execute( // Exécution de la requête de mise à jour
      'UPDATE users SET push_notifications = ?, email_notifications = ? WHERE id = ?', // Requête SQL
      [push_notifications ? 1 : 0, email_notifications ? 1 : 0, userId] // Conversion des booléens en entiers (1 ou 0)
    ); // Fin de db.execute

    res.status(200).json({ success: true, message: 'Paramètres mis à jour avec succès' }); // Renvoi d'une réponse positive
  } catch (error) { // Capture des erreurs
    console.error('Update notifications settings error:', error); // Log de l'erreur
    res.status(500).json({ success: false, message: 'Erreur serveur' }); // Renvoi de l'erreur
  } // Fin du bloc catch
}; // Fin de la méthode updateNotificationSettings
