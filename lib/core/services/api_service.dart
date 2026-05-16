import 'dart:convert'; // Importation de la bibliothèque de conversion pour encoder/décoder en JSON.
import 'dart:io'; // Importation des utilitaires d'entrée/sortie, notamment pour gérer les fichiers et les erreurs réseau (SocketException).
import 'package:http/http.dart' as http; // Importation du package HTTP avec l'alias 'http' pour effectuer des requêtes réseau.
import 'package:http_parser/http_parser.dart'; // Importation de http_parser pour définir le type de média (ex: image/jpeg) lors de l'envoi de fichiers.
import 'package:shared_preferences/shared_preferences.dart'; // Importation du package pour la persistance locale des données (ex: token, profil).


class ApiService { // Déclaration de la classe ApiService qui centralise tous les appels réseau vers le backend.
  // Base URL for the backend.
  // Using local IP 192.168.0.248 so physical devices on the same Wi-Fi can connect.
  static const String baseUrl = 'https://ungangrened-iris-cosmogonic.ngrok-free.dev/api'; // Définition de l'URL de base constante pointant vers le tunnel ngrok.

  static Future<Map<String, dynamic>> login(String cinOrEmail, String password) async { // Méthode asynchrone statique pour authentifier un utilisateur.
    try { // Début d'un bloc try pour capturer les erreurs réseau.
      final response = await http.post( // Appel HTTP POST vers la route de connexion.
        Uri.parse('$baseUrl/auth/login'), // Construction de l'URI complet de connexion.
        headers: { // Définition des en-têtes HTTP de la requête.
          'Content-Type': 'application/json', // Indique au serveur que le corps de la requête est en JSON.
          'ngrok-skip-browser-warning': 'true' // En-tête spécifique pour ignorer la page d'avertissement de ngrok.
        }, // Fin des en-têtes.
        body: jsonEncode({ // Encodage du dictionnaire en chaîne JSON.
          'cin_or_email': cinOrEmail, // Transmission de l'identifiant (CIN ou email).
          'password': password, // Transmission du mot de passe en clair (sera haché côté serveur).
        }), // Fin du corps de la requête.
      ); // Fin de l'appel HTTP post.

      print('Login Response Status: ${response.statusCode}'); // Affichage dans la console de débogage du code HTTP reçu.
      print('Login Response Body: ${response.body}'); // Affichage dans la console du contenu brut de la réponse.
      final data = jsonDecode(response.body); // Décodage de la réponse texte JSON en un objet Map dynamique.

      if (response.statusCode == 200 && data['token'] != null) { // Vérification si la requête a réussi (200) et si un jeton a été fourni.
        // Save token to SharedPreferences
        final prefs = await SharedPreferences.getInstance(); // Obtention de l'instance des préférences partagées.
        await prefs.setString('auth_token', data['token']); // Sauvegarde asynchrone du jeton d'authentification.
        
        // Save user profile data
        if (data['user'] != null) { // Vérification si l'objet utilisateur est présent dans la réponse.
          final user = data['user']; // Récupération du sous-objet utilisateur.
          await prefs.setString('user_id', user['id']?.toString() ?? ''); // Sauvegarde de l'ID utilisateur (converti en chaîne).
          await prefs.setString('user_cin', user['cin_or_email']?.toString() ?? ''); // Sauvegarde du CIN ou email utilisé.
          await prefs.setString('user_name', user['full_name']?.toString() ?? ''); // Sauvegarde du nom complet.
          await prefs.setString('user_role', user['role']?.toString() ?? ''); // Sauvegarde du rôle de l'utilisateur.
          await prefs.setString('user_email', user['email']?.toString() ?? ''); // Sauvegarde de l'email.
          await prefs.setString('user_telephone', user['telephone']?.toString() ?? ''); // Sauvegarde du téléphone.
          await prefs.setString('user_niveau', user['niveau']?.toString() ?? ''); // Sauvegarde du niveau d'études.
          await prefs.setString('user_department', user['department']?.toString() ?? ''); // Sauvegarde du département.
          await prefs.setString('user_specialite', user['specialite']?.toString() ?? ''); // Sauvegarde de la spécialité.
          await prefs.setString('user_classe', user['classe']?.toString() ?? ''); // Sauvegarde de la classe.
          await prefs.setString('user_profile_picture', user['profile_picture']?.toString() ?? ''); // Sauvegarde de l'URL de la photo de profil.
        } // Fin de la sauvegarde conditionnelle de l'utilisateur.
        
        return {'success': true, 'data': data}; // Retour d'un dictionnaire indiquant le succès et les données.
      } else { // Si le statut n'est pas 200 ou si le jeton est manquant.
        print('Login failed: ${data['message']}'); // Log de l'échec dans la console.
        return {'success': false, 'message': data['message'] ?? 'Identifiants incorrects'}; // Retourne l'échec avec le message d'erreur du serveur.
      } // Fin du bloc conditionnel.
    } catch (e) { // Capture de toutes les exceptions (réseau, json malformé...).
      print('Login error: $e'); // Log de l'exception.
      return {'success': false, 'message': 'Erreur de connexion au serveur'}; // Retourne un message générique pour l'interface.
    } // Fin du catch.
  } // Fin de la méthode login.

  static Future<Map<String, dynamic>> googleLogin(String email, String fullName, String photoUrl) async { // Méthode pour s'authentifier via Google sur le backend.
    try { // Bloc try pour la gestion des erreurs.
      final response = await http.post( // Appel API en méthode POST.
        Uri.parse('$baseUrl/auth/google'), // Route d'authentification Google.
        headers: { // En-têtes HTTP.
          'Content-Type': 'application/json', // Indique que les données envoyées sont au format JSON.
          'ngrok-skip-browser-warning': 'true' // Ignorer l'avertissement ngrok.
        }, // Fin des en-têtes.
        body: jsonEncode({ // Conversion des paramètres en JSON.
          'email': email, // Adresse e-mail récupérée depuis Google.
          'full_name': fullName, // Nom complet de l'utilisateur.
          'profile_picture': photoUrl // URL de la photo de profil.
        }), // Fin du corps de la requête.
      ).timeout(const Duration(seconds: 10)); // Délai maximal d'attente de 10 secondes.

      final data = jsonDecode(response.body); // Décodage de la réponse JSON en un objet Map.

      if (response.statusCode == 200 && data['token'] != null) { // Vérification si la connexion est réussie.
        final prefs = await SharedPreferences.getInstance(); // Accès aux préférences locales.
        await prefs.setString('auth_token', data['token']); // Enregistrement du jeton de session.
        
        if (data['user'] != null) { // Vérification de la présence des informations utilisateur.
          final user = data['user']; // Récupération de l'objet utilisateur.
          await prefs.setString('user_id', user['id']?.toString() ?? ''); // Sauvegarde de l'identifiant.
          await prefs.setString('user_cin', user['cin_or_email']?.toString() ?? ''); // Sauvegarde du CIN ou email.
          await prefs.setString('user_name', user['full_name']?.toString() ?? ''); // Sauvegarde du nom.
          await prefs.setString('user_role', user['role']?.toString() ?? ''); // Sauvegarde du rôle.
          await prefs.setString('user_email', user['email']?.toString() ?? ''); // Sauvegarde de l'email.
          await prefs.setString('user_telephone', user['telephone']?.toString() ?? ''); // Sauvegarde du téléphone.
          await prefs.setString('user_niveau', user['niveau']?.toString() ?? ''); // Sauvegarde du niveau d'études.
          await prefs.setString('user_department', user['department']?.toString() ?? ''); // Sauvegarde du département.
          await prefs.setString('user_specialite', user['specialite']?.toString() ?? ''); // Sauvegarde de la spécialité.
          await prefs.setString('user_classe', user['classe']?.toString() ?? ''); // Sauvegarde de la classe.
          await prefs.setString('user_profile_picture', user['profile_picture']?.toString() ?? ''); // Sauvegarde de la photo.
        } // Fin du bloc de sauvegarde.
        
        return {'success': true, 'data': data}; // Retour d'un résultat de succès.
      } else { // Si la connexion échoue (ex: serveur renvoie une erreur).
        return {'success': false, 'message': data['message'] ?? 'Erreur de connexion'}; // Renvoi du message d'erreur.
      } // Fin de la condition.
    } catch (e) { // En cas d'erreur réseau ou autre exception.
      return {'success': false, 'message': 'Erreur serveur'}; // Retour d'un message générique.
    } // Fin du bloc try-catch.
  } // Fin de la méthode googleLogin.

  static Future<Map<String, dynamic>> forgotPassword(String email) async { // Méthode pour demander un code de réinitialisation.
    try { // Gestion des erreurs.
      final response = await http.post( // Envoi de la requête POST.
        Uri.parse('$baseUrl/auth/forgot-password'), // Route de mot de passe oublié.
        headers: { // En-têtes.
          'Content-Type': 'application/json', // Format JSON.
          'ngrok-skip-browser-warning': 'true' // Ignorer ngrok.
        }, // Fin des en-têtes.
        body: jsonEncode({'email': email}), // Corps avec l'adresse e-mail.
      ).timeout(const Duration(seconds: 10)); // Délai d'attente maximum.

      final data = jsonDecode(response.body); // Décodage de la réponse.
      return {'success': response.statusCode == 200, 'message': data['message'], 'simulated_code': data['simulated_code']}; // Retour du résultat (succès/échec et message).
    } catch (e) { // Capture des exceptions.
      return {'success': false, 'message': 'Erreur serveur'}; // Message d'erreur localisé.
    } // Fin du try-catch.
  } // Fin de la méthode forgotPassword.

  static Future<Map<String, dynamic>> verifyResetCode(String email, String code) async { // Méthode pour vérifier le code de réinitialisation.
    try { // Bloc try.
      final response = await http.post( // Appel HTTP POST.
        Uri.parse('$baseUrl/auth/verify-reset-code'), // URL de vérification de code.
        headers: { // En-têtes standards.
          'Content-Type': 'application/json', // Corps en JSON.
          'ngrok-skip-browser-warning': 'true' // Ignorer l'avertissement ngrok.
        }, // Fin des headers.
        body: jsonEncode({'email': email, 'code': code}), // Envoi de l'email et du code saisi par l'utilisateur.
      ).timeout(const Duration(seconds: 10)); // Limite de 10s.

      final data = jsonDecode(response.body); // Lecture des données JSON reçues.
      return {'success': response.statusCode == 200, 'message': data['message']}; // Retour de l'état de validation.
    } catch (e) { // Si échec de la requête.
      return {'success': false, 'message': 'Erreur serveur'}; // Message d'erreur générique.
    } // Fin du bloc try-catch.
  } // Fin de verifyResetCode.

  static Future<Map<String, dynamic>> resetPassword(String email, String code, String newPassword) async { // Méthode pour définir un nouveau mot de passe.
    try { // Bloc try pour capturer les erreurs.
      final response = await http.post( // Exécution de la requête POST.
        Uri.parse('$baseUrl/auth/reset-password'), // URL de l'API de réinitialisation.
        headers: { // En-têtes HTTP de la requête.
          'Content-Type': 'application/json', // Le corps est en JSON.
          'ngrok-skip-browser-warning': 'true' // Paramètre pour ngrok.
        }, // Fin des headers.
        body: jsonEncode({'email': email, 'code': code, 'newPassword': newPassword}), // Transmission de l'email, code et du nouveau mot de passe.
      ).timeout(const Duration(seconds: 10)); // Temps d'attente maximum configuré.

      final data = jsonDecode(response.body); // Décodage de la chaîne de réponse JSON.
      return {'success': response.statusCode == 200, 'message': data['message']}; // Retourne le statut de succès et le message serveur.
    } catch (e) { // Capture des erreurs de communication.
      return {'success': false, 'message': 'Erreur serveur'}; // Renvoi de l'erreur réseau formatée.
    } // Fin du try-catch.
  } // Fin de resetPassword.

  static Future<void> logout() async { // Méthode asynchrone statique pour déconnecter l'utilisateur localement.
    final prefs = await SharedPreferences.getInstance(); // Accès aux préférences locales.
    await prefs.remove('auth_token'); // Suppression du jeton de sécurité.
    await prefs.remove('user_id'); // Suppression de l'ID utilisateur.
    await prefs.remove('user_cin'); // Suppression de l'identifiant de connexion.
    await prefs.remove('user_name'); // Suppression du nom.
    await prefs.remove('user_role'); // Suppression du rôle.
    await prefs.remove('user_email'); // Suppression de l'email.
    await prefs.remove('user_telephone'); // Suppression du téléphone.
    await prefs.remove('user_niveau'); // Suppression du niveau d'études.
    await prefs.remove('user_department'); // Suppression du département.
    await prefs.remove('user_specialite'); // Suppression de la spécialité.
    await prefs.remove('user_classe'); // Suppression de la classe.
    await prefs.remove('user_profile_picture'); // Suppression de l'URL de la photo de profil.
  } // Fin de la méthode logout.

  static Future<bool> isLoggedIn() async { // Méthode vérifiant si l'utilisateur possède une session active.
    final prefs = await SharedPreferences.getInstance(); // Accès aux préférences locales.
    final token = prefs.getString('auth_token'); // Récupération du jeton.
    return token != null && token.isNotEmpty; // Renvoie vrai si un jeton existe et n'est pas vide.
  } // Fin de isLoggedIn.

  static Future<Map<String, dynamic>> uploadProfilePicture(String userId, File imageFile) async { // Méthode pour envoyer une photo de profil au serveur.
    try { // Protection avec try-catch pour les erreurs réseau.
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/auth/upload-avatar')); // Création d'une requête HTTP Multipart (pour gérer l'envoi de fichiers).
      request.headers['ngrok-skip-browser-warning'] = 'true'; // Ajout de l'en-tête anti-avertissement ngrok.
      request.fields['userId'] = userId; // Ajout de l'ID utilisateur dans le corps du formulaire.
      
      request.files.add(await http.MultipartFile.fromPath( // Ajout du fichier image aux parties de la requête.
        'avatar', // Nom du champ de fichier attendu par le serveur backend.
        imageFile.path, // Chemin local du fichier sur le téléphone.
        contentType: MediaType('image', 'jpeg'), // We'll default to jpeg // Spécification du type MIME (on force image/jpeg pour compatibilité).
      )); // Fin de l'ajout du fichier.

      var streamedResponse = await request.send(); // Envoi de la requête multipart en streaming.
      var response = await http.Response.fromStream(streamedResponse); // Conversion du flux de réponse en un objet Response complet (texte/statut).
      final data = jsonDecode(response.body); // Décodage de la réponse serveur en dictionnaire JSON.

      if (response.statusCode == 200 && data['success'] == true) { // Si le serveur valide l'upload.
        // Update SharedPreferences immediately
        final prefs = await SharedPreferences.getInstance(); // Récupération des préférences pour mise à jour immédiate.
        await prefs.setString('user_profile_picture', data['profile_picture']); // Remplacement de l'URL de la photo en cache.
        return {'success': true, 'url': data['profile_picture']}; // Retour de succès avec le nouveau lien de la photo.
      } else { // Si l'upload échoue côté serveur.
        return {'success': false, 'message': data['message'] ?? 'Erreur lors du téléchargement'}; // Retour de l'erreur avec fallback.
      } // Fin du check de succès.
    } catch (e) { // Capture d'erreur.
      return {'success': false, 'message': 'Erreur de connexion serveur'}; // Retour sécurisé d'un message pour l'utilisateur.
    } // Fin catch.
  } // Fin de la méthode uploadProfilePicture.

  static Future<Map<String, dynamic>> changePassword(String userId, String oldPassword, String newPassword) async { // Appel API pour changer de mot de passe.
    try { // Bloc sécurisé.
      print('Attempting to change password for userId: $userId'); // Log informatif du début de la tentative.
      final response = await http.post( // Envoi de la requête POST.
        Uri.parse('$baseUrl/auth/change-password'), // URL de changement de mot de passe.
        headers: { // En-têtes.
          'Content-Type': 'application/json', // Corps JSON.
          'Accept': 'application/json', // On attend du JSON en retour.
          'ngrok-skip-browser-warning': 'true' // Ignorer ngrok warning.
        }, // Fin des en-têtes.
        body: jsonEncode({ // Encodage du corps.
          'userId': userId, // ID de l'utilisateur.
          'oldPassword': oldPassword, // Son mot de passe actuel.
          'newPassword': newPassword, // Le mot de passe souhaité.
        }), // Fin du body.
      ).timeout(const Duration(seconds: 10)); // Timeout fixé à 10 secondes pour éviter le blocage perpétuel de l'UI.

      print('Change Password Response Status: ${response.statusCode}'); // Log du statut HTTP.
      
      if (response.body.isEmpty) { // Vérification si la réponse est totalement vide.
        return {'success': false, 'message': 'Le serveur a renvoyé une réponse vide'}; // Erreur spécifique pour diagnostiquer un crash backend.
      } // Fin if vide.

      final data = jsonDecode(response.body); // Décodage sécurisé de la réponse.

      if (response.statusCode == 200) { // Succès HTTP.
        return {'success': true, 'message': data['message'] ?? 'Réussite'}; // Renvoi de succès.
      } else { // Échec fonctionnel.
        return {'success': false, 'message': data['message'] ?? 'Erreur lors du changement de mot de passe'}; // Renvoi du message serveur.
      } // Fin if status.
    } catch (e) { // Capture d'exception (timeout, socket, parsing).
      print('Change password exception: $e'); // Log.
      if (e is SocketException) { // Cas spécifique où le serveur est injoignable (pas de réseau, serveur éteint).
        return {'success': false, 'message': 'Impossible de contacter le serveur. Vérifiez votre connexion IP: $baseUrl'}; // Message détaillé d'erreur réseau.
      } // Fin cas socket.
      return {'success': false, 'message': 'Erreur de connexion au serveur ($e)'}; // Erreur globale avec la trace locale.
    } // Fin catch.
  } // Fin méthode changePassword.

  static Future<Map<String, dynamic>> getChatRooms() async { // Récupération de la liste des salons de discussion (Community Hub).
    try { // Essai.
      final prefs = await SharedPreferences.getInstance(); // Accès prefs.
      final token = prefs.getString('auth_token'); // Récupération du jeton pour autorisation.
      
      final response = await http.get( // Requête GET pour récupérer les données.
        Uri.parse('$baseUrl/chat/rooms'), // URL des salons.
        headers: { // En-têtes.
          'Content-Type': 'application/json', // Format JSON.
          'Authorization': 'Bearer $token', // Ajout du jeton Bearer pour authentifier la requête.
          'ngrok-skip-browser-warning': 'true' // Ignorer ngrok.
        }, // Fin des en-têtes.
      ).timeout(const Duration(seconds: 10)); // Timeout de 10s.

      if (response.statusCode == 200) { // Si requête réussie.
        final data = jsonDecode(response.body); // Décodage.
        return {'success': true, 'rooms': data['rooms']}; // Renvoi du tableau de salons.
      } else { // Si erreur HTTP.
        return {'success': false, 'message': 'Erreur serveur'}; // Erreur générique.
      } // Fin if status.
    } catch (e) { // En cas d'exception.
      print('getChatRooms exception: $e'); // Log de l'erreur.
      return {'success': false, 'message': 'Erreur de connexion'}; // Renvoi erreur UI.
    } // Fin catch.
  } // Fin de getChatRooms.

  static Future<Map<String, dynamic>> getChatMessages(String roomId) async { // Récupère l'historique des messages pour un salon donné.
    try { // Début try.
      final prefs = await SharedPreferences.getInstance(); // Accès prefs.
      final token = prefs.getString('auth_token'); // Jeton utilisateur.
      
      final response = await http.get( // Requête GET ciblée.
        Uri.parse('$baseUrl/chat/rooms/$roomId/messages'), // Injection de l'ID du salon dans l'URL.
        headers: { // En-têtes standards authentifiés.
          'Content-Type': 'application/json', // JSON.
          'Authorization': 'Bearer $token', // Jeton.
          'ngrok-skip-browser-warning': 'true' // Ngrok.
        }, // Fin en-têtes.
      ).timeout(const Duration(seconds: 10)); // Timeout 10s.

      if (response.statusCode == 200) { // Succès.
        final data = jsonDecode(response.body); // Lecture.
        return {'success': true, 'messages': data['messages']}; // Renvoi du tableau de messages.
      } else { // Échec réseau/métier.
        return {'success': false, 'message': 'Erreur serveur'}; // Erreur UI.
      } // Fin if status.
    } catch (e) { // Erreur technique.
      print('getChatMessages exception: $e'); // Log.
      return {'success': false, 'message': 'Erreur de connexion'}; // Erreur UI.
    } // Fin catch.
  } // Fin méthode getChatMessages.

  static Future<Map<String, dynamic>> uploadChatFile(File file) async { // Permet l'envoi d'un fichier joint dans le chat.
    try { // Try.
      final prefs = await SharedPreferences.getInstance(); // Préférences.
      final token = prefs.getString('auth_token'); // Jeton.

      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/chat/upload')); // Préparation d'une requête Multipart POST pour le fichier.
      request.headers['Authorization'] = 'Bearer $token'; // Insertion du jeton manuellement.
      request.headers['ngrok-skip-browser-warning'] = 'true'; // Ngrok.

      request.files.add(await http.MultipartFile.fromPath( // Lecture du fichier système et ajout au paquet.
        'file', // Clé "file" attendue par l'API backend multer.
        file.path, // Chemin absolu du fichier.
      )); // Fin ajout fichier.

      var streamedResponse = await request.send(); // Lancement du transfert du flux réseau.
      var response = await http.Response.fromStream(streamedResponse); // Attente de la réponse complète.
      final data = jsonDecode(response.body); // Décodage JSON.

      if (response.statusCode == 200 && data['success'] == true) { // Vérification de la réussite totale.
        return {'success': true, 'fileUrl': data['fileUrl'], 'fileType': data['fileType']}; // Renvoi de l'URL hébergée et du type reconnu.
      } else { // Si l'upload échoue côté logique.
        return {'success': false, 'message': data['message'] ?? 'Erreur lors du téléchargement'}; // Renvoi de l'erreur d'upload.
      } // Fin if status.
    } catch (e) { // En cas de problème de réseau ou I/O fichier.
      print('uploadChatFile error: $e'); // Log erreur interne.
      return {'success': false, 'message': 'Erreur de connexion serveur'}; // Retourne l'échec au code appelant.
    } // Fin catch.
  } // Fin méthode uploadChatFile.

  // ====== 2FA Endpoints ======

  static Future<Map<String, dynamic>> generate2FA() async { // Demande au serveur de créer un nouveau secret 2FA pour l'utilisateur.
    try { // Bloc try.
      final prefs = await SharedPreferences.getInstance(); // Prefs.
      final token = prefs.getString('auth_token'); // Jeton.
      
      final response = await http.post( // Envoi de la demande en POST.
        Uri.parse('$baseUrl/auth/2fa/generate'), // URL de génération 2FA.
        headers: { // En-têtes authentifiés.
          'Content-Type': 'application/json', // JSON.
          'Authorization': 'Bearer $token', // Jeton d'auth obligatoire.
          'ngrok-skip-browser-warning': 'true' // Ngrok.
        }, // Fin headers.
      ).timeout(const Duration(seconds: 10)); // Timeout.

      final data = jsonDecode(response.body); // Parsing du JSON retourné.
      if (response.statusCode == 200) { // Si création réussie.
        return {'success': true, 'secret': data['secret'], 'qr_code': data['qr_code']}; // Renvoi du secret texte et de l'image Base64 du QR Code.
      } else { // Si échoué (déjà actif, etc).
        return {'success': false, 'message': data['message'] ?? 'Erreur lors de la génération'}; // Renvoi d'erreur.
      } // Fin if.
    } catch (e) { // Erreur réseau.
      print('generate2FA error: $e'); // Log.
      return {'success': false, 'message': 'Erreur de connexion'}; // Renvoi UI.
    } // Fin catch.
  } // Fin de generate2FA.

  static Future<Map<String, dynamic>> enable2FA(String tokenCode) async { // Valide l'activation de la 2FA avec le premier code tapé par l'utilisateur.
    try { // Try.
      final prefs = await SharedPreferences.getInstance(); // Accès aux prefs.
      final authToken = prefs.getString('auth_token'); // On utilise le jeton de session normal, car la 2FA n'est pas encore active globalement.
      
      final response = await http.post( // Appel POST d'activation.
        Uri.parse('$baseUrl/auth/2fa/enable'), // Route d'activation 2FA.
        headers: { // En-têtes.
          'Content-Type': 'application/json', // JSON.
          'Authorization': 'Bearer $authToken', // Token Bearer.
          'ngrok-skip-browser-warning': 'true' // Ngrok.
        }, // Fin headers.
        body: jsonEncode({'token': tokenCode}), // Corps incluant le code à 6 chiffres.
      ).timeout(const Duration(seconds: 10)); // Délai maximum.

      final data = jsonDecode(response.body); // Conversion.
      if (response.statusCode == 200 && data['success']) { // Vérifie l'état 200 et le flag de succès API.
        return {'success': true, 'message': data['message']}; // Confirmation d'activation.
      } else { // Si code erroné.
        return {'success': false, 'message': data['message'] ?? 'Code invalide'}; // Erreur à l'écran.
      } // Fin if.
    } catch (e) { // Exception technique.
      print('enable2FA error: $e'); // Log.
      return {'success': false, 'message': 'Erreur de connexion'}; // Renvoi.
    } // Fin catch.
  } // Fin méthode enable2FA.

  static Future<Map<String, dynamic>> verifyLogin2FA(int userId, String tokenCode) async { // Vérifie un jeton 2FA durant le processus de connexion (login).
    try { // Bloc try.
      final response = await http.post( // Envoi POST anonyme (sans token bearer, car on n'est pas encore connecté).
        Uri.parse('$baseUrl/auth/login/verify-2fa'), // Route spécifique de vérification login 2FA.
        headers: { // En-têtes simples.
          'Content-Type': 'application/json', // Type JSON.
          'ngrok-skip-browser-warning': 'true' // Ngrok ignorer.
        }, // Fin headers.
        body: jsonEncode({'userId': userId, 'token': tokenCode}), // Corps : ID cible et code saisi.
      ).timeout(const Duration(seconds: 10)); // Limite de 10s.

      final data = jsonDecode(response.body); // Décodage JSON serveur.
      if (response.statusCode == 200) { // Si code correct.
        return {'success': true, 'token': data['token'], 'user': data['user']}; // Le serveur valide et renvoie enfin le token JWT final de connexion et le profil utilisateur.
      } else { // Code incorrect ou expiré.
        return {'success': false, 'message': data['message'] ?? 'Code invalide'}; // Message d'erreur localisé.
      } // Fin if code correct.
    } catch (e) { // Gestion des timeouts réseaux.
      print('verifyLogin2FA error: $e'); // Log terminal.
      return {'success': false, 'message': 'Erreur de connexion'}; // Renvoi safe.
    } // Fin catch.
  } // Fin de la méthode verifyLogin2FA.

  // ====== Public Dashboard Endpoints ======

  static Future<List<dynamic>> getAnnouncements() async { // Fetch public : récupère la liste des annonces globales.
    try { // Try.
      final response = await http.get( // GET HTTP.
        Uri.parse('$baseUrl/public/announcements'), // Route publique des annonces.
        headers: {'ngrok-skip-browser-warning': 'true'}, // En-tête obligatoire pour bypasser l'écran ngrok gratuit.
      ).timeout(const Duration(seconds: 10)); // Délai max.
      if (response.statusCode == 200) { // Succès.
        final data = jsonDecode(response.body); // Décode tableau annonces.
        return data['announcements'] ?? []; // Retourne la liste (ou vide si null).
      } // Fin if 200.
      return []; // Renvoie vide en cas d'erreur de code.
    } catch (e) { print('API Error: $e'); return []; } // Rattrape les exceptions (ex réseau coupé) et retourne silencieusement une liste vide.
  } // Fin getAnnouncements.

  static Future<List<dynamic>> getDocuments() async { // Fetch public : récupère la liste des documents à télécharger.
    try { // Protection réseau.
      final response = await http.get( // Appel asynchrone GET.
        Uri.parse('$baseUrl/public/documents'), // Endpoint des documents.
        headers: {'ngrok-skip-browser-warning': 'true'}, // Toujours cet en-tête pour le tunnel.
      ).timeout(const Duration(seconds: 10)); // Evite les blocages longs.
      if (response.statusCode == 200) { // Retour OK.
        final data = jsonDecode(response.body); // Parse le texte en dictionnaire de listes.
        return data['documents'] ?? []; // Extraction de la liste 'documents'.
      } // Fin validation code HTTP.
      return []; // Tab vide sinon.
    } catch (e) { print('API Error: $e'); return []; } // Log et sécurité UI.
  } // Fin de getDocuments.

  static Future<List<dynamic>> getJobOffers() async { // Fetch public : récupère les offres d'emplois ou stages (PFE).
    try { // Captation d'erreur réseau.
      final response = await http.get( // Exécution GET.
        Uri.parse('$baseUrl/public/job-offers'), // URI dédiée aux offres.
        headers: {'ngrok-skip-browser-warning': 'true'}, // Bypass ngrok intro page.
      ).timeout(const Duration(seconds: 10)); // Délais imposés (UX).
      if (response.statusCode == 200) { // Cas passant.
        final data = jsonDecode(response.body); // Parsing du json brut.
        return data['offers'] ?? []; // Renvoie l'array JSON (Dynamic) contenant les offres.
      } // Fermeture 200.
      return []; // Failsafe.
    } catch (e) { print('API Error: $e'); return []; } // Attrape l'erreur silencieusement et log dans la console.
  } // Fin méthode getJobOffers.

  static Future<List<dynamic>> getExams() async { // Fetch public : récupération du calendrier des examens.
    try { // Sécurisation du flux.
      final response = await http.get( // Requête entrante GET.
        Uri.parse('$baseUrl/public/exams'), // Chemin réseau public.
        headers: {'ngrok-skip-browser-warning': 'true'}, // Contournement.
      ).timeout(const Duration(seconds: 10)); // Coupe au bout de 10s d'attente.
      if (response.statusCode == 200) { // Bonne réception.
        final data = jsonDecode(response.body); // Transformation string -> Map.
        return data['exams'] ?? []; // Renvoie la liste.
      } // Fin if.
      return []; // Défaut.
    } catch (e) { print('API Error: $e'); return []; } // Catch standard sans bloquer l'UI (affichera des grilles vides au lieu de crasher).
  } // Fin méthode.

  static Future<List<dynamic>> getDeliberation(String studentId) async { // Récupération semi-privée : les résultats des délibérations pour un étudiant.
    if (studentId.isEmpty) return []; // Vérification primaire (si ID vide, on n'appelle même pas le serveur).
    try { // Try catch réseau.
      final response = await http.get( // Requete de lecture.
        Uri.parse('$baseUrl/public/deliberation/$studentId'), // Chemin incluant le matricule dynamique.
        headers: {'ngrok-skip-browser-warning': 'true'}, // Head.
      ).timeout(const Duration(seconds: 10)); // Timeout.
      if (response.statusCode == 200) { // Réponse positive.
        final data = jsonDecode(response.body); // Cast automatique.
        return data['results'] ?? []; // Retour de la liste.
      } // Fin status validation.
      return []; // Failsafe.
    } catch (e) { print('API Error: $e'); return []; } // Capture exception et print de debug.
  } // Fin méthode getDeliberation.

  static Future<List<dynamic>> getSchedule(String classe) async { // Fetch ciblé : récupération de l'emploi du temps pour une classe donnée.
    if (classe.isEmpty) return []; // Si aucune classe n'est assignée à l'utilisateur, ne rien demander.
    try { // Catch asynchrone HTTP.
      final response = await http.get( // Lancement de GET.
        Uri.parse('$baseUrl/schedule/$classe'), // URL variabilisée par la classe étudiante.
        headers: {'ngrok-skip-browser-warning': 'true'}, // Bypass de sécurité de ngrok.
      ).timeout(const Duration(seconds: 10)); // Limite temporelle max.
      if (response.statusCode == 200) { // Succès de communication.
        final data = jsonDecode(response.body); // Map dart généré.
        return data['schedule'] ?? []; // Retour du planning hebdomadaire en Dynamic list.
      } // Condition de succès.
      return []; // Défaut si 404 / 500 etc.
    } catch (e) { print('API Error: $e'); return []; } // Catch des SocketExceptions (connexion perdue) et renvoi de tableau vide protecteur.
  } // Fin méthode getSchedule.

  static Future<Map<String, dynamic>> getNotificationSettings(String userId) async { // Méthode pour récupérer les paramètres de notification de l'utilisateur
    try { // Début du bloc try
      final response = await http.get( // Requête GET
        Uri.parse('$baseUrl/auth/notifications/settings/$userId'), // URL avec l'ID utilisateur
        headers: {'ngrok-skip-browser-warning': 'true'}, // En-têtes standards
      ).timeout(const Duration(seconds: 10)); // Délai de grâce
      if (response.statusCode == 200) { // Si réussite
        return jsonDecode(response.body); // Renvoie les données décodées
      } // Fin condition
      return {'success': false}; // Erreur par défaut
    } catch (e) { // Capture
      print('getNotificationSettings error: $e'); // Log erreur
      return {'success': false}; // Renvoi d'erreur générique
    } // Fin catch
  } // Fin méthode getNotificationSettings

  static Future<Map<String, dynamic>> updateNotificationSettings(String userId, bool push, bool email) async { // Méthode pour mettre à jour les préférences de notification
    try { // Bloc try réseau
      final response = await http.put( // Requête PUT de mise à jour
        Uri.parse('$baseUrl/auth/notifications/settings/$userId'), // URL ciblée
        headers: {'Content-Type': 'application/json', 'ngrok-skip-browser-warning': 'true'}, // Type JSON
        body: jsonEncode({'push_notifications': push, 'email_notifications': email}), // Corps avec les nouvelles valeurs booléennes
      ).timeout(const Duration(seconds: 10)); // Timeout
      if (response.statusCode == 200) { // Succès
        return jsonDecode(response.body); // Résultat
      } // Fin if
      return {'success': false}; // Erreur HTTP
    } catch (e) { // Erreur technique
      print('updateNotificationSettings error: $e'); // Trace de débogage
      return {'success': false}; // Retour sécurisé
    } // Fin catch
  } // Fin de la méthode updateNotificationSettings
} // Fermeture de la grande classe ApiService.
