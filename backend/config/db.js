require('dotenv').config(); // Charge les variables d'environnement depuis le fichier .env (sécurité des identifiants).
const mysql = require('mysql2'); // Importation du pilote MySQL pour Node.js.

// Création d'un "pool" (bassin) de connexions pour gérer plusieurs requêtes simultanément.
const pool = mysql.createPool({
  host: process.env.DB_HOST, // Adresse du serveur de base de données (ex: localhost).
  port: process.env.DB_PORT || 3306, // Port MySQL par défaut.
  user: process.env.DB_USER, // Nom d'utilisateur (ex: root).
  password: process.env.DB_PASSWORD, // Mot de passe de la base.
  database: process.env.DB_NAME, // Nom de la base de données ciblée.
  waitForConnections: true, // Si true, met les requêtes en file d'attente s'il n'y a plus de connexion libre.
  connectionLimit: 10, // Limite le nombre maximal de connexions simultanées (évite la surcharge).
  queueLimit: 0 // Nombre illimité de requêtes en file d'attente.
}); // Fin de configuration du pool.

// Conversion du pool pour utiliser l'API Promise (async/await) au lieu des callbacks classiques.
const promisePool = pool.promise(); 

// Test the connection immediately on startup // Test de connexion automatique au démarrage du serveur.
pool.getConnection((err, connection) => {
  if (err) { // S'il y a une erreur (serveur XAMPP éteint, mauvais mot de passe...).
    console.error('❌ Database connection FAILED:', err.message); // Log de l'erreur brute.
    console.error('   → Make sure MySQL is running and .env credentials are correct.'); // Piste de résolution.
    console.error(`   → DB_HOST=${process.env.DB_HOST}, DB_PORT=${process.env.DB_PORT}, DB_USER=${process.env.DB_USER}, DB_NAME=${process.env.DB_NAME}`);
    return; // On arrête le flux ici.
  } // Fin gestion erreur.
  
  console.log('✅ Database connected successfully to', process.env.DB_NAME); // Message de succès vertueux.
  connection.release(); // Libération immédiate de la connexion de test pour qu'elle soit réutilisée.
}); // Fin du test de connexion.

module.exports = promisePool; // Exportation de l'objet pour l'utiliser dans les contrôleurs (ex: db.query).
