import 'package:flutter/material.dart'; // Importation du framework matériel Flutter pour l'interface utilisateur.
import 'package:flutter_markdown/flutter_markdown.dart'; // Importation du package pour afficher le texte formaté en Markdown.
import '../../../core/theme/app_colors.dart'; // Importation de la palette de couleurs de l'application.
import '../models/chat_message.dart'; // Importation du modèle de données définissant un message de chat.
import '../services/ai_service.dart'; // Importation du service responsable de la communication avec l'intelligence artificielle.

class StudyBuddyScreen extends StatefulWidget { // Déclaration de l'écran principal de l'assistant d'études, qui possède un état.
  const StudyBuddyScreen({super.key}); // Constructeur constant transmettant la clé au widget parent.

  @override // Annotation indiquant que cette méthode surcharge celle de la classe parente.
  State<StudyBuddyScreen> createState() => _StudyBuddyScreenState(); // Création de l'objet d'état lié à cet écran.
} // Accolade fermante de la définition de la classe StudyBuddyScreen.

class _StudyBuddyScreenState extends State<StudyBuddyScreen> { // Déclaration de la classe d'état privée contenant la logique du chat.
  final TextEditingController _controller = TextEditingController(); // Contrôleur pour lire et manipuler le texte du champ de saisie.
  final ScrollController _scrollController = ScrollController(); // Contrôleur de défilement pour gérer le scroll de la liste des messages.
  final List<ChatMessage> _messages = []; // Liste privée stockant l'historique complet des messages de la session.
  bool _isLoading = false; // Booléen indiquant si l'intelligence artificielle est en train de générer une réponse.

  @override // Annotation de surcharge pour l'initialisation du widget.
  void initState() { // Méthode appelée une seule fois à la création de l'état.
    super.initState(); // Appel obligatoire de l'initialisation parente.
    _messages.add( // Ajout immédiat d'un premier message de bienvenue.
      ChatMessage( // Création d'une instance de ChatMessage.
        text: "Hello! I am your ISET Study Buddy. How can I help you with your IT and Engineering studies today?", // Le texte de bienvenue.
        isUser: false, // Ce message ne vient pas de l'utilisateur, mais de l'IA.
        timestamp: DateTime.now(), // Enregistrement de l'heure exacte du message.
      ), // Parenthèse fermante de ChatMessage.
    ); // Parenthèse fermante de la méthode add.
  } // Accolade fermante de initState.

  void _startNewChat() { // Méthode pour réinitialiser la conversation et commencer un nouveau chat.
    setState(() { // Notification au framework qu'il faut redessiner l'interface.
      _messages.clear(); // Suppression de tous les messages existants dans la liste.
      _messages.add( // Ajout à nouveau du message de bienvenue initial.
        ChatMessage( // Création d'un nouveau message.
          text: "Hello! I am your ISET Study Buddy. How can I help you with your IT and Engineering studies today?", // Texte standard de bienvenue.
          isUser: false, // Le message provient de l'assistant.
          timestamp: DateTime.now(), // Heure actuelle.
        ), // Parenthèse fermante de ChatMessage.
      ); // Parenthèse fermante de l'ajout.
      _isLoading = false; // Arrêt de tout indicateur de chargement éventuel.
    }); // Parenthèse fermante de setState.
  } // Accolade fermante de la méthode _startNewChat.

  Future<void> _sendMessage() async { // Méthode asynchrone gérant l'envoi d'un message par l'utilisateur.
    if (_controller.text.trim().isEmpty) return; // Si le champ de texte est vide ou ne contient que des espaces, annulation de l'envoi.

    final userText = _controller.text.trim(); // Récupération et nettoyage des espaces superflus du texte saisi.
    _controller.clear(); // Vidage immédiat du champ de texte après lecture.

    setState(() { // Mise à jour de l'interface pour afficher le message de l'utilisateur.
      _messages.add( // Ajout du message à la liste d'affichage.
        ChatMessage( // Création d'un nouvel objet message.
          text: userText, // Le texte correspond à ce que l'utilisateur a tapé.
          isUser: true, // Ce message provient bien de l'utilisateur.
          timestamp: DateTime.now(), // Heure de l'envoi.
        ), // Parenthèse fermante de ChatMessage.
      ); // Parenthèse fermante de add.
      _isLoading = true; // Activation de l'indicateur de chargement pendant que l'IA réfléchit.
    }); // Parenthèse fermante de setState.

    _scrollToBottom(); // Défilement automatique vers le bas pour voir le message qui vient d'être envoyé.

    // Send history to AI
    final reply = await AiService.sendMessage(userText, _messages); // Appel réseau asynchrone pour envoyer le texte et l'historique à l'IA, puis attente de sa réponse.

    setState(() { // Mise à jour de l'interface avec la réponse reçue.
      _messages.add( // Ajout de la réponse à l'historique.
        ChatMessage( // Création du message contenant la réponse.
          text: reply, // Le texte est la réponse renvoyée par le service IA.
          isUser: false, // Ce message provient de l'IA, pas de l'utilisateur.
          timestamp: DateTime.now(), // Heure de réception.
        ), // Parenthèse fermante de ChatMessage.
      ); // Parenthèse fermante de add.
      _isLoading = false; // Désactivation de l'indicateur de chargement.
    }); // Parenthèse fermante de setState.

    _scrollToBottom(); // Nouveau défilement automatique vers le bas pour lire la réponse complète.
  } // Accolade fermante de _sendMessage.

  void _scrollToBottom() { // Méthode utilitaire pour forcer la liste à défiler vers le message le plus récent.
    WidgetsBinding.instance.addPostFrameCallback((_) { // Exécution du code après le rendu complet de la frame actuelle.
      if (_scrollController.hasClients) { // Vérification que le contrôleur de défilement est bien attaché à une vue existante.
        _scrollController.animateTo( // Déclenchement de l'animation de défilement.
          _scrollController.position.maxScrollExtent + 200, // Défilement jusqu'au maximum possible, plus une marge de sécurité de 200 pixels.
          duration: const Duration(milliseconds: 300), // Durée de l'animation fixée à 300 millisecondes.
          curve: Curves.easeOut, // Utilisation d'une courbe d'animation fluide ralentissant à la fin.
        ); // Parenthèse fermante de animateTo.
      } // Accolade fermante de la condition hasClients.
    }); // Parenthèse fermante de addPostFrameCallback.
  } // Accolade fermante de _scrollToBottom.

  @override // Annotation de redéfinition pour la création de l'interface graphique.
  Widget build(BuildContext context) { // Méthode build construisant l'arbre des widgets.
    return Scaffold( // Utilisation d'un Scaffold pour structurer l'écran de base.
      backgroundColor: AppColors.scaffoldBg(context), // Couleur de fond principale adaptée au mode clair/sombre.
      appBar: AppBar( // Définition de la barre supérieure.
        title: Text( // Titre textuel de la barre.
          'AI Course Assistant',  // Le nom en anglais de l'assistant IA.
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.headerText(context)) // Style du titre en gras, taille 18, couleur adaptative.
        ), // Parenthèse fermante du Text.
        actions: [ // Liste des widgets interactifs placés à droite de la barre.
          IconButton( // Bouton icône pour recommencer la conversation.
            icon: Icon(Icons.add_comment_rounded, color: AppColors.accentBlue), // Icône de nouvelle bulle de chat, teintée en bleu.
            tooltip: 'New Chat', // Infobulle explicative apparaissant au survol.
            onPressed: _startNewChat, // Exécution de la méthode de nettoyage lors de l'appui.
          ), // Parenthèse fermante de IconButton.
          const SizedBox(width: 12), // Espacement final de 12 pixels avant le bord droit.
        ], // Crochet fermant de la liste des actions.
        backgroundColor: AppColors.surfaceBg(context), // Fond de l'AppBar adapté au thème.
        elevation: 1, // Légère ombre sous l'AppBar pour la détacher du fond.
        iconTheme: IconThemeData(color: AppColors.headerText(context)), // Thème appliqué aux icônes par défaut (comme le bouton retour).
      ), // Parenthèse fermante de l'AppBar.
      body: Column( // Corps de l'écran agencé verticalement en colonne.
        children: [ // Liste des éléments empilés verticalement.
          Expanded( // Widget s'étendant pour occuper tout l'espace disponible (entre l'AppBar et le champ de saisie).
            child: ListView.builder( // Création d'une liste défilable optimisée qui ne crée que les éléments visibles.
              controller: _scrollController, // Assignation du contrôleur de défilement pour pouvoir le manipuler.
              padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 80), // Marges internes autour de la liste des bulles.
              itemCount: _messages.length, // Nombre total de bulles de message à afficher.
              itemBuilder: (context, index) { // Constructeur appelé pour générer chaque bulle.
                final message = _messages[index]; // Récupération du message spécifique à partir de son index.
                return _buildMessageBubble(message); // Appel de la méthode dédiée à la création graphique d'une bulle.
              }, // Accolade fermante de itemBuilder.
            ), // Parenthèse fermante du ListView.builder.
          ), // Parenthèse fermante de Expanded.
          if (_isLoading) // Affichage conditionnel de la barre de statut si l'IA réfléchit.
            Padding( // Widget ajoutant des marges autour de l'indicateur.
              padding: const EdgeInsets.all(8.0), // Marge uniforme de 8 pixels.
              child: Row( // Agencement horizontal de l'icône de chargement et du texte.
                mainAxisAlignment: MainAxisAlignment.center, // Centrage parfait des éléments au milieu de la ligne.
                children: [ // Liste des composants de la ligne de chargement.
                  SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accentBlue)), // Petit cercle de chargement de 16x16px en bleu.
                  const SizedBox(width: 8), // Petit espace de 8 pixels.
                  Text("Study Buddy is thinking...", style: TextStyle(color: AppColors.mutedText(context))), // Texte indicatif gris signalant l'attente.
                ], // Crochet fermant des éléments de la ligne.
              ), // Parenthèse fermante de Row.
            ), // Parenthèse fermante du Padding du loader.
          _buildMessageInput(context), // Appel de la méthode construisant la barre de saisie de texte tout en bas.
          const SizedBox(height: 30), // Espace vide de 30 pixels en bas de l'écran pour éviter le chevauchement avec la barre de navigation.
        ], // Crochet fermant des enfants de Column.
      ), // Parenthèse fermante du body (Column).
    ); // Parenthèse fermante de Scaffold.
  } // Accolade fermante de la méthode build.

  Widget _buildMessageBubble(ChatMessage message) { // Déclaration de la méthode dessinant la bulle d'un message donné.
    return Padding( // Ajout d'espace autour de chaque ligne de message.
      padding: const EdgeInsets.only(bottom: 12), // Un espace de 12 pixels sous chaque message.
      child: Row( // Organisation horizontale : avatar à gauche/droite et bulle au milieu.
        mainAxisAlignment: message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start, // Si c'est l'utilisateur, alignement à droite (end), sinon à gauche (start).
        crossAxisAlignment: CrossAxisAlignment.end, // Alignement vertical par le bas pour que les petits messages soient calés en bas.
        children: [ // Liste des éléments graphiques constituant la ligne du message.
          if (!message.isUser) ...[ // Si le message vient de l'IA, on affiche son avatar robotique à gauche.
            CircleAvatar( // Cercle servant d'avatar.
              radius: 16, // Rayon de 16 pixels.
              backgroundColor: AppColors.accentBlue.withValues(alpha: 0.2), // Fond bleu très transparent.
              child: Icon(Icons.smart_toy_rounded, size: 18, color: AppColors.accentBlue), // Icône de petit robot bleue.
            ), // Parenthèse fermante du CircleAvatar.
            const SizedBox(width: 8), // Espacement entre l'avatar de l'IA et la bulle de texte.
          ], // Fin du bloc conditionnel de l'avatar IA.
          Flexible( // Widget autorisant son enfant à se réduire ou grandir, évitant les dépassements d'écran.
            child: Container( // Le conteneur dessinant la bulle visuelle elle-même.
              padding: const EdgeInsets.all(12), // Marge interne de la bulle pour que le texte ne touche pas les bords.
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75), // Contrainte : la bulle ne peut pas dépasser 75% de la largeur de l'écran.
              decoration: BoxDecoration( // Configuration de l'apparence de la bulle.
                color: message.isUser ? AppColors.accentBlue : AppColors.cardBg(context), // Bleue si utilisateur, couleur carte (grise) si IA.
                borderRadius: BorderRadius.circular(20).copyWith( // Coins arrondis globaux de 20 pixels, avec une exception.
                  bottomRight: message.isUser ? const Radius.circular(4) : const Radius.circular(20), // Si utilisateur, le coin inférieur droit est pointu (4px).
                  bottomLeft: !message.isUser ? const Radius.circular(4) : const Radius.circular(20), // Si IA, le coin inférieur gauche est pointu (4px).
                ), // Parenthèse fermante du rayon de bordure asymétrique.
                boxShadow: [ // Liste des ombres portées pour la profondeur.
                  BoxShadow(color: AppColors.shadowColor(context), blurRadius: 4, offset: const Offset(0, 2)) // Une légère ombre dirigée vers le bas.
                ], // Crochet fermant des ombres.
              ), // Parenthèse fermante de BoxDecoration.
              child: message.isUser // Condition : le rendu du texte dépend de l'auteur.
                  ? Text( // Si utilisateur, on utilise un Text simple, car pas de Markdown supporté.
                      message.text, // Le contenu du message.
                      style: const TextStyle(fontSize: 15, color: Colors.white), // Texte blanc, taille 15.
                    ) // Parenthèse fermante du widget Text.
                  : MarkdownBody( // Si IA, on utilise MarkdownBody pour interpréter le gras, listes, code, etc.
                      data: message.text, // Le contenu brut en Markdown renvoyé par l'IA.
                      selectable: true, // Autorise l'utilisateur à sélectionner et copier le texte de l'IA.
                      styleSheet: MarkdownStyleSheet( // Personnalisation des styles Markdown.
                        p: TextStyle(fontSize: 15, color: AppColors.mainText(context)), // Style de base des paragraphes, adapté au thème.
                        code: TextStyle(backgroundColor: AppColors.scaffoldBg(context), color: AppColors.accentBlue), // Style du code en ligne (fond et texte bleu).
                        codeblockDecoration: BoxDecoration( // Style des gros blocs de code complets.
                          color: AppColors.scaffoldBg(context), // Fond du bloc de code calé sur le fond de l'écran.
                          borderRadius: BorderRadius.circular(8), // Coins arrondis de 8 pixels pour le bloc de code.
                        ), // Parenthèse fermante de la décoration du bloc.
                      ), // Parenthèse fermante de MarkdownStyleSheet.
                    ), // Parenthèse fermante du widget MarkdownBody.
            ), // Parenthèse fermante du conteneur de la bulle.
          ), // Parenthèse fermante de Flexible.
          if (message.isUser) const SizedBox(width: 24), // Si utilisateur, on simule l'espace d'un avatar à droite pour équilibrer la mise en page.
        ], // Crochet fermant de la ligne contenant la bulle.
      ), // Parenthèse fermante de la ligne globale du message.
    ); // Parenthèse fermante du Padding global de la ligne.
  } // Accolade fermante de _buildMessageBubble.

  Widget _buildMessageInput(BuildContext context) { // Déclaration de la méthode construisant la zone de saisie.
    return Container( // Conteneur global encadrant la zone de saisie en bas.
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // Marge interne de la barre (droite/gauche et haut/bas).
      color: Colors.transparent, // Fond transparent de base pour la barre.
      child: SafeArea( // Garantit que l'entrée de texte n'est pas cachée par le clavier système ou l'encoche inférieure.
        top: false, // On ne protège que le bas, pas le haut de cette zone.
        child: Row( // Agencement horizontal du champ de texte et du bouton d'envoi.
          children: [ // Liste des éléments de cette barre.
            Expanded( // Le champ de texte prend toute la largeur restante disponible.
              child: Container( // Le conteneur stylisant l'encadré du champ de texte.
                decoration: BoxDecoration( // Dessin de la bordure et du fond.
                  color: AppColors.scaffoldBg(context), // Fond identique à l'arrière-plan de l'application.
                  borderRadius: BorderRadius.circular(24), // Bordures très arrondies façon pilule.
                  border: Border.all(color: AppColors.borderColor(context)), // Contour fin reprenant la couleur de bordure du thème.
                ), // Parenthèse fermante de BoxDecoration.
                child: TextField( // Le véritable champ de saisie de texte.
                  controller: _controller, // Association du contrôleur pour extraire le texte plus tard.
                  textInputAction: TextInputAction.send, // Remplace le bouton "Entrée" du clavier par "Envoyer".
                  style: TextStyle(color: AppColors.mainText(context)), // Couleur du texte tapé par l'utilisateur.
                  decoration: InputDecoration( // Mise en forme de l'intérieur du champ de saisie.
                    hintText: 'Ask your study buddy...', // Texte fantôme d'indication affiché quand vide.
                    hintStyle: TextStyle(color: AppColors.mutedText(context)), // Couleur grisée pour ce texte d'indication.
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // Marges internes pour éloigner le texte des bordures.
                    border: InputBorder.none, // Suppression de la ligne noire native sous le TextField par défaut.
                  ), // Parenthèse fermante de InputDecoration.
                  onSubmitted: (_) => _sendMessage(), // Déclenchement de l'envoi lorsque la touche d'action du clavier est pressée.
                ), // Parenthèse fermante du TextField.
              ), // Parenthèse fermante du conteneur englobant.
            ), // Parenthèse fermante de Expanded.
            const SizedBox(width: 8), // Petit espace entre le champ de saisie et le bouton.
            GestureDetector( // Rend le bouton réactif aux actions tactiles.
              onTap: _sendMessage, // Appel de la méthode d'envoi lors de l'appui sur le bouton.
              child: CircleAvatar( // Utilisation d'un avatar circulaire comme forme du bouton d'envoi.
                radius: 22, // Taille du bouton (rayon 22px).
                backgroundColor: AppColors.accentBlue, // Remplissage en couleur bleue primaire.
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 20), // Icône d'avion en papier blanc au centre du cercle.
              ), // Parenthèse fermante du CircleAvatar bouton.
            ), // Parenthèse fermante de GestureDetector.
          ], // Crochet fermant de la liste des enfants (TextField + Bouton).
        ), // Parenthèse fermante de la Row principale de saisie.
      ), // Parenthèse fermante de SafeArea.
    ); // Parenthèse fermante du Container global de saisie.
  } // Accolade fermante de _buildMessageInput.
} // Accolade fermante de la classe d'état _StudyBuddyScreenState.
