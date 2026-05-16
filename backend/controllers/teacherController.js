const db = require('../config/db'); // Importation de la connexion à la base de données.

// Méthode pour récupérer la liste des étudiants affectés à un enseignant.
exports.getMyStudents = async (req, res) => {
  try {
    // For now, return all students. Later, can be scoped to specific classes.
    // Requête SQL pour obtenir uniquement les utilisateurs ayant le rôle "student".
    // TODO: Amélioration future -> filtrer par la classe assignée à l'enseignant.
    const [students] = await db.execute('SELECT id, cin_or_email, full_name FROM users WHERE role = "student"');
    
    // Succès: on renvoie la liste au format JSON.
    res.status(200).json({ success: true, students });
  } catch (error) { // En cas de problème avec la requête.
    console.error('Teacher getMyStudents error:', error); // Affichage côté serveur.
    res.status(500).json({ success: false, message: 'Erreur serveur.' }); // Erreur 500 pour le client mobile.
  }
};
