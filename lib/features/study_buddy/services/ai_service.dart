import 'dart:convert'; // Importation de la bibliothèque native pour encoder et décoder des données JSON.
import 'package:http/http.dart' as http; // Importation de la bibliothèque http pour effectuer des requêtes réseau, aliasée sous 'http'.
import '../../../core/services/api_service.dart'; // Importation du service d'API global pour récupérer l'URL de base.
import '../models/chat_message.dart'; // Importation du modèle de données ChatMessage.

class AiService { // Déclaration de la classe de service gérant les interactions avec l'IA.
  static Future<String> sendMessage(String text, List<ChatMessage> history) async { // Méthode asynchrone statique pour envoyer un message et son historique.
    try { // Début d'un bloc d'interception d'erreurs pour sécuriser l'appel réseau.
      final response = await http.post( // Exécution asynchrone d'une requête HTTP POST.
        Uri.parse('${ApiService.baseUrl}/ai/chat'), // Construction de l'URL finale en concaténant l'URL de base avec la route d'IA.
        headers: {'Content-Type': 'application/json'}, // Définition des en-têtes HTTP pour préciser que le corps est en JSON.
        body: jsonEncode({ // Corps de la requête converti en chaîne JSON.
          'message': text, // Le nouveau message de l'utilisateur.
          'history': history.map((msg) => msg.toJson()).toList(), // Transformation de la liste de l'historique en une liste de dictionnaires JSON.
        }), // Parenthèse fermante de l'encodage JSON et de l'objet de corps.
      ); // Parenthèse fermante de l'appel http.post.

      if (response.statusCode == 200) { // Vérification si le code de retour HTTP indique un succès (200 OK).
        final data = jsonDecode(response.body); // Décodage de la réponse texte du serveur en un objet dynamique (Map).
        if (data['success'] == true) { // Vérification d'un flag personnalisé 'success' dans la réponse de l'API.
          return data['reply']; // Si réussi, retourne le texte de la réponse contenue dans la clé 'reply'.
        } else { // Si l'API signale un échec fonctionnel.
          return "I'm sorry, I ran into an error: ${data['message']}"; // Retourne un message d'erreur amical incluant la cause technique.
        } // Accolade fermante du bloc else.
      } else { // Si le code HTTP n'est pas 200 (erreur serveur, introuvable, etc.).
        return "Server error: ${response.statusCode}"; // Retourne une erreur indiquant le code HTTP reçu.
      } // Accolade fermante du bloc else pour les codes HTTP.
    } catch (e) { // Capture de toutes les exceptions possibles (ex: perte de réseau, timeout).
      return "Connection error. Please check your internet connection."; // Retour d'un message générique de perte de connexion.
    } // Accolade fermante du bloc catch.
  } // Accolade fermante de la méthode sendMessage.
} // Accolade fermante de la classe AiService.
