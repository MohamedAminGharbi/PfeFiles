const express = require('express'); // Importation d'Express.
const router = express.Router(); // Création du routeur.
const teacherController = require('../controllers/teacherController'); // Importation du contrôleur gérant la logique des enseignants.
const { verifyToken, isTeacher } = require('../middleware/authMiddleware'); // Importation des middlewares de sécurité.

// Get students for the teacher // Route sécurisée (Token valide ET rôle 'teacher' requis) pour récupérer la liste des étudiants d'un enseignant.
router.get('/students', [verifyToken, isTeacher], teacherController.getMyStudents); 

module.exports = router; // Exportation du routeur.
