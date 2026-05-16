class ChatMessage { // Déclaration de la classe modèle représentant un message de discussion.
  final String text; // Variable finale contenant le texte du message.
  final bool isUser; // Booléen indiquant si l'auteur du message est l'utilisateur (vrai) ou l'IA (faux).
  final DateTime timestamp; // Variable finale stockant la date et l'heure exactes de l'envoi ou de la réception.

  ChatMessage({ // Constructeur de la classe ChatMessage.
    required this.text, // Paramètre nommé obligatoire pour le texte.
    required this.isUser, // Paramètre nommé obligatoire pour le rôle (utilisateur ou non).
    required this.timestamp, // Paramètre nommé obligatoire pour l'horodatage.
  }); // Fin du constructeur.

  Map<String, dynamic> toJson() { // Méthode pour convertir l'objet en dictionnaire (Map) au format JSON.
    return { // Retourne un dictionnaire contenant les clés et valeurs.
      'role': isUser ? 'user' : 'model', // Clé 'role' valant 'user' si c'est l'utilisateur, sinon 'model' pour l'IA (format attendu par l'API Gemini).
      'text': text, // Clé 'text' contenant le texte brut du message.
    }; // Accolade fermante du dictionnaire.
  } // Accolade fermante de la méthode toJson.
} // Accolade fermante de la classe ChatMessage.
