import 'dart:io'; // Importation de la bibliothèque d'entrées/sorties pour la manipulation des fichiers (File).
import 'package:flutter/material.dart'; // Importation du framework matériel Flutter.
import 'package:easy_localization/easy_localization.dart'; // Importation pour la traduction dynamique.
import 'package:shared_preferences/shared_preferences.dart'; // Importation pour la persistance locale des données utilisateur.
import 'package:socket_io_client/socket_io_client.dart' as IO; // Importation du client Socket.IO pour la communication temps réel.
import 'package:image_picker/image_picker.dart'; // Importation pour sélectionner des images et vidéos depuis la galerie.
import 'package:file_selector/file_selector.dart'; // Importation pour sélectionner des fichiers (documents).
import '../../core/theme/app_colors.dart'; // Importation de la palette de couleurs.
import '../../core/services/api_service.dart'; // Importation du service réseau pour l'API REST.

class ChatRoomScreen extends StatefulWidget { // Écran de la salle de discussion (chat room).
  final Map<String, dynamic> room; // Les métadonnées du salon (ID, nom, type).

  const ChatRoomScreen({super.key, required this.room}); // Constructeur nécessitant les infos du salon.

  @override // Surcharge standard.
  State<ChatRoomScreen> createState() => _ChatRoomScreenState(); // Création de l'état lié à l'écran.
} // Fin de ChatRoomScreen.

class _ChatRoomScreenState extends State<ChatRoomScreen> { // Classe d'état gérant la logique temps réel du chat.
  final TextEditingController _msgController = TextEditingController(); // Contrôleur pour le champ de texte du message.
  final ScrollController _scrollController = ScrollController(); // Contrôleur de défilement pour la liste des messages.
  
  List<dynamic> _messages = []; // Liste stockant l'historique des messages.
  bool _isLoading = true; // Booléen pour le chargement initial de l'historique.
  bool _isUploading = false; // Booléen indiquant si un fichier est en cours d'envoi.
  String _userId = ''; // ID de l'utilisateur actuel.
  String _userName = ''; // Nom de l'utilisateur.
  String _userRole = ''; // Rôle de l'utilisateur (student, teacher, etc.).
  String _userAvatar = ''; // URL de l'avatar de l'utilisateur.
  
  late IO.Socket _socket; // Déclaration de l'instance du client Socket.IO (initialisée plus tard).

  @override // Surcharge de la phase d'initialisation.
  void initState() { // Méthode appelée à la création.
    super.initState(); // Appel parent.
    _initUserAndChat(); // Déclenchement de la récupération des données utilisateur et de la connexion.
  } // Fin initState.

  Future<void> _initUserAndChat() async { // Méthode asynchrone pour préparer l'environnement du chat.
    final prefs = await SharedPreferences.getInstance(); // Accès aux préférences.
    _userId = prefs.getString('user_id') ?? ''; // Récupération de l'ID.
    _userName = prefs.getString('user_name') ?? 'User'; // Récupération du nom.
    _userRole = prefs.getString('user_role') ?? 'student'; // Récupération du rôle.
    _userAvatar = prefs.getString('user_profile_picture') ?? ''; // Récupération de l'avatar.

    final res = await ApiService.getChatMessages(widget.room['id'].toString()); // Récupération de l'historique depuis l'API REST.
    if (res['success']) { // Si le fetch a réussi.
      setState(() { // Rechargement de l'UI.
        _messages = res['messages']; // Injection de l'historique dans la liste locale.
        _isLoading = false; // Fin du chargement.
      }); // Fin setState.
      _scrollToBottom(); // Défilement vers les messages récents.
    } // Fin condition de succès.

    _connectSocket(); // Établissement de la connexion en temps réel via Socket.IO.
  } // Fin _initUserAndChat.

  void _connectSocket() { // Méthode configurant et ouvrant la socket.
    final serverUrl = ApiService.baseUrl.replaceAll('/api', ''); // Nettoyage de l'URL pour pointer vers la racine du serveur Node.js.
    _socket = IO.io(serverUrl, <String, dynamic>{ // Initialisation du client avec paramètres.
      'transports': ['websocket'], // Forçage du transport WebSocket.
      'autoConnect': false, // Ne pas connecter automatiquement avant configuration.
      'extraHeaders': { // Ajout d'en-têtes HTTP spécifiques.
        'Bypass-Tunnel-Reminder': 'true' // Parfois requis si on utilise ngrok pour le développement.
      } // Fin des headers.
    }); // Fin initialisation socket.

    _socket.connect(); // Déclenchement manuel de la connexion.

    _socket.onConnect((_) { // Écouteur d'événement pour la connexion réussie.
      print('Socket connected: ${_socket.id}'); // Log de débogage.
      _socket.emit('join_room', widget.room['id']); // Envoi d'un signal au serveur pour rejoindre le salon spécifique.
    }); // Fin événement onConnect.

    _socket.on('new_message', (data) { // Écouteur pour les nouveaux messages entrants.
      if (mounted) { // Vérifie que la page est toujours active.
        setState(() { // Demande de mise à jour.
          _messages.add(data); // Ajoute le nouveau message reçu à la liste.
        }); // Fin setState.
        _scrollToBottom(); // Fait défiler vers le bas pour le voir.
      } // Fin vérification mounted.
    }); // Fin événement new_message.
  } // Fin _connectSocket.

  void _sendMessage({String? attachmentUrl, String? attachmentType, String? fileName}) { // Méthode pour envoyer un message (texte ou fichier).
    final text = _msgController.text.trim(); // Nettoyage du texte.
    if (text.isEmpty && attachmentUrl == null) return; // Ignore l'envoi si tout est vide.

    final msgData = { // Préparation de la structure JSON du message.
      'roomId': widget.room['id'], // ID du salon.
      'userId': _userId, // ID expéditeur.
      'content': attachmentType == 'document' ? (fileName ?? 'Document attached') : text, // Si c'est un document, le texte devient le nom du fichier.
      'userName': _userName, // Nom expéditeur.
      'userRole': _userRole, // Rôle expéditeur.
      'userAvatar': _userAvatar, // Avatar expéditeur.
      'attachmentUrl': attachmentUrl, // Lien éventuel du fichier.
      'attachmentType': attachmentType, // Type de fichier (image, video, document).
    }; // Fin structure.

    _socket.emit('send_message', msgData); // Transmission du message via la socket au serveur.
    _msgController.clear(); // Vidage du champ de saisie.
  } // Fin _sendMessage.

  Future<void> _pickAndSendFile() async { // Ouvre un menu pour choisir un type de fichier à envoyer.
    // Show a bottom sheet to let user pick image or video // Commentaire : affiche un tiroir bas.
    showModalBottomSheet( // Ouvre une feuille modale.
      context: context, // Contexte UI.
      backgroundColor: AppColors.surfaceBg(context), // Fond dynamique.
      builder: (context) => SafeArea( // Sécurise la zone.
        child: Wrap( // Ajuste la hauteur au contenu.
          children: [ // Liste des options.
            ListTile( // Option Image.
              leading: Icon(Icons.image, color: AppColors.accentBlue), // Icône galerie.
              title: Text('Image', style: TextStyle(color: AppColors.mainText(context))), // Titre option.
              onTap: () { // Action.
                Navigator.pop(context); // Ferme la feuille modale.
                _uploadMedia(ImageSource.gallery, false); // Lance le sélecteur d'image.
              }, // Fin action.
            ), // Fin tuile image.
            ListTile( // Option Vidéo.
              leading: Icon(Icons.videocam, color: AppColors.accentBlue), // Icône vidéo.
              title: Text("common.videoMessage".tr(), style: TextStyle(color: AppColors.mainText(context))), // Titre option.
              onTap: () { // Action.
                Navigator.pop(context); // Ferme la feuille.
                _uploadMedia(ImageSource.gallery, true); // Lance le sélecteur vidéo.
              }, // Fin action.
            ), // Fin tuile vidéo.
            ListTile( // Option Document.
              leading: Icon(Icons.insert_drive_file, color: AppColors.accentBlue), // Icône fichier.
              title: Text('Document', style: TextStyle(color: AppColors.mainText(context))), // Titre option.
              onTap: () { // Action.
                Navigator.pop(context); // Ferme la feuille.
                _uploadDocument(); // Lance le sélecteur de document générique.
              }, // Fin action.
            ), // Fin tuile document.
          ], // Fin options.
        ), // Fin Wrap.
      ), // Fin SafeArea.
    ); // Fin showModalBottomSheet.
  } // Fin _pickAndSendFile.

  Future<void> _uploadDocument() async { // Fonction de sélection et d'upload d'un fichier quelconque.
    const XTypeGroup typeGroup = XTypeGroup(label: 'documents'); // Groupe de filtres autorisant tout document.
    final XFile? file = await openFile(acceptedTypeGroups: <XTypeGroup>[typeGroup]); // Ouvre la boîte de dialogue native de sélection de fichier.

    if (file != null) { // Si un fichier a été sélectionné.
      File dartFile = File(file.path); // Conversion en objet File de Dart.
      String fileName = file.name; // Récupération du nom du fichier.
      
      setState(() => _isUploading = true); // Affiche la barre de chargement.
      final uploadRes = await ApiService.uploadChatFile(dartFile); // Envoi via requête multipart à l'API REST.
      setState(() => _isUploading = false); // Fin du chargement.

      if (uploadRes['success']) { // Si l'upload est un succès.
        _sendMessage( // Déclenche l'envoi du message socket avec les infos du fichier.
          attachmentUrl: uploadRes['fileUrl'], // L'URL publique retournée par le serveur.
          attachmentType: 'document', // Type document.
          fileName: fileName // Nom du fichier.
        ); // Fin _sendMessage.
      } else { // Si l'upload échoue.
        if (mounted) { // Vérifie l'état.
          ScaffoldMessenger.of(context).showSnackBar( // Affiche une erreur.
            SnackBar(content: Text(uploadRes['message'] ?? "common.uploadError".tr())), // Message.
          ); // Fin affichage erreur.
        } // Fin if mounted.
      } // Fin else echec.
    } // Fin if file != null.
  } // Fin _uploadDocument.

  Future<void> _uploadMedia(ImageSource source, bool isVideo) async { // Fonction spécifique pour images et vidéos (utilise image_picker).
    final ImagePicker picker = ImagePicker(); // Instanciation du sélecteur.
    XFile? pickedFile; // Fichier de retour.
    
    if (isVideo) { // Si vidéo demandée.
      pickedFile = await picker.pickVideo(source: source); // Ouvre le sélecteur vidéo.
    } else { // Sinon.
      pickedFile = await picker.pickImage(source: source); // Ouvre le sélecteur image.
    } // Fin condition type.

    if (pickedFile != null) { // Si on a obtenu un média.
      File file = File(pickedFile.path); // Conversion en File.
      
      setState(() => _isUploading = true); // Indicateur de chargement.
      
      final uploadRes = await ApiService.uploadChatFile(file); // Appel API d'upload.
      
      setState(() => _isUploading = false); // Arrêt indicateur.

      if (uploadRes['success']) { // Si réussi.
        _sendMessage( // Transmission.
          attachmentUrl: uploadRes['fileUrl'], // URL de l'image/vidéo stockée.
          attachmentType: uploadRes['fileType'] // Le serveur a peut-être détecté le type exact.
        ); // Fin transmission.
      } else { // Si erreur.
        if (mounted) { // Sécurité.
          ScaffoldMessenger.of(context).showSnackBar( // Barre d'erreur.
            SnackBar(content: Text(uploadRes['message'] ?? "common.uploadError".tr())), // Texte.
          ); // Fin snackbar.
        } // Fin mounted.
      } // Fin else erreur.
    } // Fin condition sélection.
  } // Fin _uploadMedia.

  void _scrollToBottom() { // Méthode pour scroller automatiquement en bas.
    WidgetsBinding.instance.addPostFrameCallback((_) { // Exécution post-frame pour être sûr que la liste a été redessinée.
      if (_scrollController.hasClients) { // Sécurité.
        _scrollController.animateTo( // Animation.
          _scrollController.position.maxScrollExtent + 200, // Défilement maximum + marge de sécurité.
          duration: const Duration(milliseconds: 300), // Durée.
          curve: Curves.easeOut, // Courbe de vitesse.
        ); // Fin animateTo.
      } // Fin if hasClients.
    }); // Fin postframe.
  } // Fin _scrollToBottom.

  String _getFullUrl(String path) { // Utilitaire pour corriger les chemins relatifs d'images.
    if (path.startsWith('http')) return path; // Si c'est un chemin absolu, on ne touche à rien.
    final serverUrl = ApiService.baseUrl.replaceAll('/api', ''); // Racine du serveur.
    return '$serverUrl$path'; // Concaténation.
  } // Fin _getFullUrl.

  @override // Surcharge méthode destruction.
  void dispose() { // Nettoyage.
    _socket.disconnect(); // Coupe la connexion socket.
    _socket.dispose(); // Détruit l'instance.
    _msgController.dispose(); // Libère la mémoire du contrôleur de texte.
    _scrollController.dispose(); // Libère le contrôleur de défilement.
    super.dispose(); // Appel parent.
  } // Fin dispose.

  @override // Surcharge création graphique.
  Widget build(BuildContext context) { // Rend la page.
    return Scaffold( // Page entière.
      backgroundColor: AppColors.scaffoldBg(context), // Fond dynamique.
      appBar: AppBar( // En-tête de salon.
        title: Column( // Colonne pour titre et sous-titre.
          crossAxisAlignment: CrossAxisAlignment.start, // Alignement à gauche.
          children: [ // Textes.
            Text(widget.room['name'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.headerText(context))), // Titre = nom du salon.
            Text('${widget.room['type'].toString().toUpperCase()} ROOM', style: TextStyle(fontSize: 12, color: AppColors.mutedText(context))), // Sous-titre = type de salon (global, classe).
          ], // Fin éléments.
        ), // Fin Column.
        backgroundColor: AppColors.surfaceBg(context), // Couleur barre.
        elevation: 1, // Petite ombre.
        iconTheme: IconThemeData(color: AppColors.headerText(context)), // Thème de flèche de retour.
      ), // Fin AppBar.
      body: Column( // Colonne principale du corps.
        children: [ // Zone d'affichage et de saisie.
          Expanded( // L'historique prend le maximum d'espace.
             child: _isLoading // Si chargement de l'API en cours.
                ? const Center(child: CircularProgressIndicator()) // Spinner central.
                : _messages.isEmpty // Si historique vide.
                  ? Center(child: Text("community.noNewMessages".tr(), style: TextStyle(color: AppColors.mutedText(context)))) // Message "Aucun message".
                  : ListView.builder( // Sinon, liste des bulles.
                      controller: _scrollController, // Accroche le contrôleur.
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20), // Marge interne.
                      itemCount: _messages.length, // Nombre de messages.
                      itemBuilder: (context, index) { // Générateur de bulle.
                        return _buildMessageBubble(_messages[index], _messages[index]['user_id'].toString() == _userId); // Construit la bulle, avec un booléen vérifiant si je suis l'auteur.
                      }, // Fin itemBuilder.
                    ), // Fin ListView.
          ), // Fin Expanded.
          if (_isUploading) // Si on upload un fichier.
             Container( // Barre visuelle.
               color: AppColors.surfaceBg(context), // Fond de la barre d'upload.
               padding: const EdgeInsets.all(8), // Espacement interne.
               child: const LinearProgressIndicator(), // Barre de progression horizontale infinie.
             ), // Fin Container.
          _buildMessageInput(), // Appel composant barre de texte.
        ], // Fin enfants du corps.
      ), // Fin Column principale.
    ); // Fin Scaffold.
  } // Fin build.

  Widget _buildMessageBubble(dynamic msg, bool isMe) { // Méthode dessinant chaque message.
    bool hasAttachment = msg['attachment_url'] != null; // Booléen vérifiant la présence de pièce jointe.
    bool isImage = msg['attachment_type'] == 'image'; // Vérifie si c'est une image.
    bool isVideo = msg['attachment_type'] == 'video'; // Vérifie si c'est une vidéo.

    return Padding( // Ajout de marge sous la ligne.
      padding: const EdgeInsets.only(bottom: 12), // 12 pixels d'espace.
      child: Row( // Ligne du message.
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start, // Auteur à droite, autres à gauche.
        crossAxisAlignment: CrossAxisAlignment.end, // Alignement vers le bas pour ancrer l'avatar et la pointe de la bulle.
        children: [ // Éléments.
          if (!isMe) ...[ // Si ce n'est pas l'auteur courant, affiche l'avatar de l'autre.
            CircleAvatar( // Cercle pour l'avatar.
              radius: 16, // Rayon.
              backgroundImage: (msg['user_avatar'] != null && msg['user_avatar'].toString().isNotEmpty) // Si l'autre a une image.
                  ? NetworkImage(_getFullUrl(msg['user_avatar'])) // Télécharge et affiche l'image.
                  : null, // Sinon vide.
              backgroundColor: AppColors.accentBlue.withValues(alpha: 0.2), // Couleur de repli transparente.
              child: (msg['user_avatar'] == null || msg['user_avatar'].toString().isEmpty) // S'il n'y a pas d'image.
                  ? Text((msg['user_name'] ?? '?')[0].toUpperCase(), style: TextStyle(fontSize: 12, color: AppColors.accentBlue)) // Affiche l'initiale de son nom.
                  : null, // Sinon rien.
            ), // Fin avatar.
            const SizedBox(width: 8), // Espace.
          ], // Fin bloc avatar.
          
          Flexible( // La bulle peut s'adapter à la taille de l'écran.
            child: Container( // Le bloc englobant la bulle.
              padding: EdgeInsets.all(hasAttachment ? 4 : 12), // Moins d'espace interne si c'est une grosse image.
              decoration: BoxDecoration( // Dessin de la bulle.
                color: isMe ? AppColors.accentBlue : AppColors.cardBg(context), // Bleu pour moi, Gris/Carte pour les autres.
                borderRadius: BorderRadius.circular(20).copyWith( // Coins arrondis globaux.
                  bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(20), // Pointe à droite si c'est moi.
                  bottomLeft: !isMe ? const Radius.circular(4) : const Radius.circular(20), // Pointe à gauche sinon.
                ), // Fin border radius.
                boxShadow: [ // Ombre légère.
                  BoxShadow(color: AppColors.shadowColor(context), blurRadius: 4, offset: const Offset(0, 2)) // Configuration ombre.
                ], // Fin liste ombres.
              ), // Fin decoration.
              child: Column( // Structure interne de la bulle.
                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start, // Alignement du texte.
                children: [ // Les différentes parties du message.
                  if (!isMe && !hasAttachment) // Si ce n'est pas moi et qu'il n'y a pas de grosse image qui prend la place.
                    Padding( // Marge pour le nom de l'auteur.
                      padding: const EdgeInsets.only(bottom: 4), // Espace sous le nom.
                      child: Text( // Nom.
                        msg['user_name'] ?? 'Unknown', // Le nom.
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.accentBlue), // En gras et bleu.
                      ), // Fin Text.
                    ), // Fin Padding nom.
                  
                  if (hasAttachment && isImage) // S'il y a une image attachée.
                     ClipRRect( // Coupe les bords de l'image pour l'arrondir.
                       borderRadius: BorderRadius.circular(16), // Arrondi.
                       child: Image.network( // Charge l'image.
                         _getFullUrl(msg['attachment_url']), // L'URL de l'image.
                         width: 200, // Largeur fixe.
                         fit: BoxFit.cover, // Remplit l'espace.
                         errorBuilder: (c,e,s) => const Icon(Icons.broken_image), // Si l'image est indisponible.
                       ), // Fin Image.
                     ), // Fin Clip.

                  if (hasAttachment && isVideo) // Si une vidéo est attachée.
                     Container( // Carré sombre.
                       width: 200, // Largeur.
                       height: 120, // Hauteur.
                       decoration: BoxDecoration( // Style.
                         color: Colors.black87, // Noir quasi opaque.
                         borderRadius: BorderRadius.circular(16), // Arrondi.
                       ), // Fin BoxDecoration.
                       child: const Center( // Centre l'icône de lecture.
                         child: Icon(Icons.play_circle_fill, color: Colors.white, size: 40), // Grosse icône Play.
                       ), // Fin Center.
                     ), // Fin Container vidéo.

                  if (hasAttachment && msg['attachment_type'] == 'document') // S'il y a un document (PDF, DOC...).
                     Container( // Boîte de document.
                       padding: const EdgeInsets.all(12), // Marge interne.
                       decoration: BoxDecoration( // Style.
                         color: Colors.black12, // Gris très clair translucide.
                         borderRadius: BorderRadius.circular(12), // Arrondi.
                       ), // Fin BoxDecoration.
                       child: Row( // Ligne icône + texte.
                         mainAxisSize: MainAxisSize.min, // S'ajuste au contenu.
                         children: [ // Éléments.
                           Icon(Icons.insert_drive_file, color: isMe ? Colors.white : AppColors.accentBlue), // Icône fichier (blanche ou bleue).
                           const SizedBox(width: 8), // Espace.
                           Flexible( // S'adapte au nom de fichier.
                             child: Text( // Nom du fichier.
                               msg['content'] ?? 'Document', // Le contenu texte contient le nom.
                               style: TextStyle(color: isMe ? Colors.white : AppColors.mainText(context)), // Couleur de texte.
                               overflow: TextOverflow.ellipsis, // Si trop long, coupe avec '...'.
                             ), // Fin texte.
                           ), // Fin flexible.
                         ], // Fin enfants Row.
                       ), // Fin Row.
                     ), // Fin Container document.

                  if (msg['content'] != null && msg['content'].toString().trim().isNotEmpty && msg['attachment_type'] != 'document') // S'il y a du texte brut (en plus d'une éventuelle image/vidéo).
                    Padding( // Marge pour ce texte.
                      padding: EdgeInsets.only( // Marges variables selon qu'il y a un fichier ou non.
                        top: hasAttachment ? 8 : 0, // Plus d'espace au-dessus si image juste avant.
                        left: hasAttachment ? 8 : 0, // Marge gauche.
                        right: hasAttachment ? 8 : 0, // Marge droite.
                        bottom: hasAttachment ? 4 : 0 // Marge basse.
                      ), // Fin EdgeInsets.
                      child: Text( // Texte du message.
                        msg['content'], // Le contenu.
                        style: TextStyle( // Style.
                          fontSize: 15, // Taille moyenne.
                          color: isMe ? Colors.white : AppColors.mainText(context), // Blanc sur fond bleu (Moi), gris/sombre sinon.
                        ), // Fin style.
                      ), // Fin texte.
                    ), // Fin padding.
                ], // Fin liste enfants de bulle.
              ), // Fin colonne bulle.
            ), // Fin conteneur bulle.
          ), // Fin Flexible bulle.
          
          if (isMe) const SizedBox(width: 24), // Compensateur d'espace à droite pour mes messages (aligne la pointe).
        ], // Fin enfants de la ligne globale.
      ), // Fin Row.
    ); // Fin Padding.
  } // Fin méthode rendu message.

  Widget _buildMessageInput() { // Méthode pour la barre de saisie de texte inférieure.
    return Container( // Zone globale inférieure.
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // Marges.
      decoration: BoxDecoration( // Style.
        color: AppColors.surfaceBg(context), // Fond.
        boxShadow: [BoxShadow(color: AppColors.shadowColor(context), blurRadius: 10, offset: const Offset(0, -2))], // Ombre remontant vers le haut pour séparer du chat.
      ), // Fin BoxDecoration.
      child: SafeArea( // S'assure de ne pas être caché par le bouton "Home" d'iOS/Android.
        child: Row( // Aligne icône, champ de texte, bouton envoi.
          children: [ // Éléments.
            IconButton( // Bouton "Trombone" pour attacher fichier.
              icon: Icon(Icons.attach_file_rounded, color: AppColors.mutedText(context)), // Icône de trombonne gris.
              onPressed: _isUploading ? null : _pickAndSendFile, // Si upload en cours, inactif, sinon ouvre le menu fichier.
            ), // Fin bouton attachement.
            Expanded( // La zone de saisie texte prend le reste.
              child: Container( // Bulle de saisie.
                decoration: BoxDecoration( // Style.
                  color: AppColors.scaffoldBg(context), // Fond légèrement contrastant.
                  borderRadius: BorderRadius.circular(24), // Très arrondi.
                  border: Border.all(color: AppColors.borderColor(context)), // Fine bordure.
                ), // Fin BoxDecoration.
                child: TextField( // Le champ lui-même.
                  controller: _msgController, // Relie le contrôleur.
                  style: TextStyle(color: AppColors.mainText(context)), // Couleur texte.
                  decoration: InputDecoration( // Mise en forme interne.
                    hintText: "common.writeMessage".tr(), // Texte "Écrivez un message...".
                    hintStyle: TextStyle(color: AppColors.mutedText(context)), // Couleur "placeholder".
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // Marges.
                    border: InputBorder.none, // Supprime la ligne soulignée noire d'Android.
                  ), // Fin InputDecoration.
                  onSubmitted: (_) => _sendMessage(), // Appuie sur retour clavier -> Envoi.
                ), // Fin TextField.
              ), // Fin conteneur champ texte.
            ), // Fin Expanded.
            const SizedBox(width: 8), // Espace.
            GestureDetector( // Bouton d'envoi rond.
              onTap: () => _sendMessage(), // Lance l'envoi au tap.
              child: CircleAvatar( // Cercle bleu.
                radius: 22, // Taille.
                backgroundColor: AppColors.accentBlue, // Bleu.
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 20), // Icône avion papier blanc.
              ), // Fin CircleAvatar.
            ), // Fin GestureDetector.
          ], // Fin enfants Row.
        ), // Fin Row.
      ), // Fin SafeArea.
    ); // Fin Container barre de saisie.
  } // Fin méthode rendu saisie.
} // Fin complète de l'état.
