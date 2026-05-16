-- Table stockant les différents salons de discussion (Rooms)
CREATE TABLE IF NOT EXISTS chat_rooms (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL, -- Nom du salon (ex: "ISET Global Lounge", "DSI 31")
  type ENUM('global', 'club', 'class', 'project') NOT NULL, -- Type de salon pour organiser les accès
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table stockant l'historique de tous les messages envoyés dans le chat
CREATE TABLE IF NOT EXISTS chat_messages (
  id INT AUTO_INCREMENT PRIMARY KEY,
  room_id INT NOT NULL, -- Le salon dans lequel le message a été envoyé
  user_id INT NOT NULL, -- L'utilisateur qui a envoyé le message
  content TEXT NOT NULL, -- Contenu textuel du message
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (room_id) REFERENCES chat_rooms(id) ON DELETE CASCADE, -- Si le salon est supprimé, on supprime ses messages
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE -- Si l'utilisateur est supprimé, on supprime ses messages
);

-- Insert default rooms if they don't exist
INSERT INTO chat_rooms (name, type)
SELECT * FROM (SELECT 'ISET Global Lounge', 'global') AS tmp
WHERE NOT EXISTS (
    SELECT name FROM chat_rooms WHERE name = 'ISET Global Lounge' AND type = 'global'
) LIMIT 1;

INSERT INTO chat_rooms (name, type)
SELECT * FROM (SELECT 'Clubs & Events', 'club') AS tmp
WHERE NOT EXISTS (
    SELECT name FROM chat_rooms WHERE name = 'Clubs & Events' AND type = 'club'
) LIMIT 1;
