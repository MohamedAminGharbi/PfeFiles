-- Création de la base de données principale si elle n'existe pas déjà
CREATE DATABASE IF NOT EXISTS isetsisi_db;
USE isetsisi_db;

-- Table principale stockant les informations des utilisateurs (étudiants, enseignants, administrateurs)
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY, -- Identifiant unique auto-incrémenté
    cin_or_email VARCHAR(100) UNIQUE NOT NULL, -- Identifiant de connexion (CIN pour les étudiants, email pour le staff)
    password VARCHAR(255) NOT NULL, -- Mot de passe 
    full_name VARCHAR(150), -- Nom complet de l'utilisateur
    email VARCHAR(150),
    telephone VARCHAR(20),
    niveau VARCHAR(50), -- Niveau d'étude (ex: 3 / PFE)
    department VARCHAR(100), -- Département (ex: IT)
    specialite VARCHAR(150), -- Spécialité (ex: Web Development)
    classe VARCHAR(50), -- Classe assignée (ex: RSI 31)
    profile_picture VARCHAR(255) DEFAULT NULL, -- Lien vers l'image de profil
    role VARCHAR(50) DEFAULT 'student', -- Rôle pour le contrôle d'accès (student, teacher, admin)
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP -- Date de création du compte
);

-- Table stockant les emplois du temps (généralement alimentée par l'OCR Gemini)
CREATE TABLE IF NOT EXISTS class_schedules (
    id INT AUTO_INCREMENT PRIMARY KEY,
    classe VARCHAR(50) NOT NULL, -- Classe concernée (ex: RSI 31)
    day_of_week VARCHAR(20) NOT NULL, -- Jour de la semaine (ex: Lundi)
    start_time VARCHAR(10) NOT NULL, -- Heure de début (ex: 08:30)
    end_time VARCHAR(10) NOT NULL, -- Heure de fin (ex: 10:00)
    subject VARCHAR(150), -- Nom de la matière
    room VARCHAR(50), -- Salle de cours
    class_type VARCHAR(50), -- Type de cours (ex: Cours, TD, TP)
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- Student accounts (CIN = username = password)
-- =============================================

-- Mohamed Amin Gharbi
INSERT INTO users (cin_or_email, password, full_name, email, telephone, niveau, department, specialite, classe, role)
VALUES ('14429123', '14429123', 'Mohamed Amin Gharbi', 'aminoogarbi1@gmail.com', '20410849', '3 / PFE', 'IT', 'Network and Telecommunication', 'RSI 31', 'student')
ON DUPLICATE KEY UPDATE password='14429123';

-- Jihen
INSERT INTO users (cin_or_email, password, full_name, email, telephone, niveau, department, specialite, classe, role)
VALUES ('14420000', '14420000', 'Jihen', 'jihen@gmail.com', '24641694', '3 / PFE', 'IT', 'Web Development', 'DSI 31', 'student')
ON DUPLICATE KEY UPDATE password='14420000';

-- Ala Fathallah
INSERT INTO users (cin_or_email, password, full_name, email, telephone, niveau, department, specialite, classe, role)
VALUES ('14201515', '14201515', 'Ala Fathallah', 'ala.fathallah@gmail.com', '52489765', '2', 'IT', 'Web Development', 'RSI 22', 'student')
ON DUPLICATE KEY UPDATE password='14201515';

-- =============================================
-- Staff accounts (password = 'password123')
-- =============================================

INSERT INTO users (cin_or_email, password, full_name, role)
VALUES ('teacher@iset.tn', 'password123', 'Prof. Ahmed', 'teacher')
ON DUPLICATE KEY UPDATE password='password123';

INSERT INTO users (cin_or_email, password, full_name, role)
VALUES ('admin@iset.tn', 'password123', 'ISET Admin', 'admin')
ON DUPLICATE KEY UPDATE password='password123';
