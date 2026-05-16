const jwt = require('jsonwebtoken'); // Importation de JSON Web Token.

// Middleware principal : Vérifie si la requête entrante possède un "passeport" (Token) valide.
exports.verifyToken = (req, res, next) => {
  const authHeader = req.headers['authorization']; // Recherche de l'en-tête "Authorization: Bearer <token>".
  if (!authHeader) return res.status(403).json({ message: 'Token manquant' });

  const token = authHeader.split(' ')[1]; // Extraction du token après le mot "Bearer".
  if (!token) return res.status(403).json({ message: 'Format de token invalide' });

  // Décryptage et validation du token avec la clé secrète du serveur.
  jwt.verify(token, process.env.JWT_SECRET || 'super_secret_jwt_key_here_for_iset_portal', (err, decoded) => {
    if (err) return res.status(401).json({ message: 'Non autorisé' }); // Si expiré ou falsifié.
    req.user = decoded; // On stocke les infos de l'utilisateur (id, rôle) dans req.user pour la suite.
    next(); // On autorise le passage à la fonction suivante (le contrôleur).
  });
};

// Middleware secondaire : Bloque la requête si l'utilisateur n'est pas "admin".
// (Doit toujours être utilisé APRÈS verifyToken).
exports.isAdmin = (req, res, next) => {
  if (req.user && req.user.role === 'admin') {
    next(); // Accès autorisé.
  } else {
    res.status(403).json({ message: 'Accès refusé. Rôle administrateur requis.' });
  }
};

// Middleware secondaire : Bloque la requête si l'utilisateur n'est pas "teacher" (enseignant).
exports.isTeacher = (req, res, next) => {
  if (req.user && req.user.role === 'teacher') {
    next(); // Accès autorisé.
  } else {
    res.status(403).json({ message: 'Accès refusé. Rôle enseignant requis.' });
  }
};
