import 'package:flutter/material.dart'; // Importation du package matériel de Flutter pour utiliser l'interface utilisateur standard.
import 'package:easy_localization/easy_localization.dart'; // Importation de easy_localization pour permettre la traduction des textes.
import '../../core/theme/app_colors.dart'; // Importation de la palette de couleurs de l'application.
import '../../core/services/api_service.dart'; // Importation du service réseau pour récupérer les salles de discussion.
import 'package:shared_preferences/shared_preferences.dart'; // Importation de shared_preferences pour lire le rôle local de l'utilisateur.
import 'widgets/chat_tile.dart'; // Importation du widget personnalisé pour afficher une salle de discussion dans la liste.
import 'chat_room_screen.dart'; // Importation de l'écran détaillé de la salle de discussion.
import 'pages/create_chat_room_page.dart'; // Importation de la page de création de salon de discussion.

class CommunityHub extends StatefulWidget { // Déclaration de la classe CommunityHub, widget avec état affichant la liste des discussions.
  const CommunityHub({super.key}); // Constructeur constant qui transmet la clé au widget parent.

  @override // Annotation spécifiant que cette méthode redéfinit celle de StatefulWidget.
  State<CommunityHub> createState() => _CommunityHubState(); // Création et retour de l'état mutable privé _CommunityHubState.
} // Accolade fermante de la définition de la classe CommunityHub.

class _CommunityHubState extends State<CommunityHub> { // Déclaration de la classe gérant l'état de la page CommunityHub.
  List<dynamic> rooms = []; // Déclaration et initialisation d'une liste vide pour stocker les salles de discussion récupérées.
  bool isLoading = true; // Déclaration d'un booléen initialisé à vrai pour afficher l'indicateur de chargement au démarrage.
  bool isTeacher = false; // Booléen indiquant si l'utilisateur courant a le rôle enseignant, afin d'afficher ou masquer le bouton de création de salon.

  @override // Annotation indiquant que la méthode initState est redéfinie.
  void initState() { // Surcharge de initState, exécutée une seule fois lors du montage du widget.
    super.initState(); // Appel de la méthode initState de la classe parente.
    _fetchRooms(); // Déclenchement de la récupération asynchrone des salles de discussion dès le lancement.
  } // Accolade fermante de initState.

  Future<void> _fetchRooms() async { // Déclaration de la méthode asynchrone chargée de récupérer les salons depuis l'API.
    final prefs = await SharedPreferences.getInstance(); // Accès aux préférences partagées locales de l'appareil.
    final role = prefs.getString('user_role') ?? 'etudiant'; // Récupération du rôle sauvegardé lors du login, avec étudiant comme valeur de sécurité par défaut.
    final res = await ApiService.getChatRooms(); // Attente de la réponse de l'API appelant la méthode getChatRooms.
    if (mounted) { // Vérification de sécurité pour s'assurer que le widget est toujours visible avant de modifier son état.
      setState(() { // Appel à setState pour reconstruire l'interface avec les nouvelles données.
        if (res['success']) { // Vérification si la requête réseau a réussi.
          rooms = res['rooms']; // Affectation des salons récupérés à la variable locale rooms.
        } // Accolade fermante de la vérification de succès.
        isTeacher = role == 'enseignant'; // Mise à jour de l'état enseignant basé sur le rôle stocké.
        isLoading = false; // Désactivation de l'indicateur de chargement que la requête ait réussi ou échoué.
      }); // Parenthèse fermante de setState.
    } // Accolade fermante de la vérification mounted.
  } // Accolade fermante de _fetchRooms.

  IconData _getIconForType(String type) { // Déclaration de la méthode associant une icône spécifique à chaque type de salon.
    switch (type) { // Début d'une instruction conditionnelle switch basée sur la chaîne de caractères du type.
      case 'global': return Icons.public; // Si le salon est global, retourne l'icône d'un globe terrestre.
      case 'club': return Icons.celebration; // Si le salon est un club, retourne l'icône de célébration/fête.
      case 'class': return Icons.school; // Si le salon est une classe, retourne l'icône de chapeau d'école.
      case 'project': return Icons.code_rounded; // Si le salon est un projet, retourne l'icône de balises de code.
      default: return Icons.chat_bubble; // Par défaut, pour tout autre type inconnu, retourne une bulle de discussion basique.
    } // Accolade fermante du bloc switch pour les icônes.
  } // Accolade fermante de _getIconForType.

  Color _getColorForType(String type) { // Déclaration de la méthode associant une couleur spécifique à chaque type de salon.
    switch (type) { // Début de l'instruction switch sur le type du salon.
      case 'global': return AppColors.accentBlue; // Retourne le bleu d'accentuation pour les salons globaux.
      case 'club': return AppColors.tileOrange; // Retourne l'orange pour les salons des clubs.
      case 'class': return AppColors.tilePurple; // Retourne le violet pour les salons des classes.
      case 'project': return AppColors.tileGreen; // Retourne le vert pour les salons de projets.
      default: return AppColors.textMuted; // Par défaut, retourne une couleur grise/atténuée.
    } // Accolade fermante du bloc switch pour les couleurs.
  } // Accolade fermante de _getColorForType.

  @override // Annotation indiquant la redéfinition de la méthode build pour l'interface graphique.
  Widget build(BuildContext context) { // Déclaration de la méthode build retournant l'arbre des widgets.
    return Scaffold( // Retourne le widget Scaffold principal servant de structure à la page.
      backgroundColor: AppColors.scaffoldBg(context), // Définit la couleur d'arrière-plan globale selon le thème.
      appBar: AppBar( // Définition de la barre d'application en haut de l'écran.
        title: Text("community.title".tr(), style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.headerText(context))), // Titre de la page traduit et stylisé en gras.
        centerTitle: true, // Centrage explicite du titre dans la barre d'application.
        backgroundColor: AppColors.surfaceBg(context), // Définition de la couleur de fond de la barre d'application selon le thème.
        elevation: 0, // Suppression de l'ombre portée (élévation) de l'AppBar.
      ), // Parenthèse fermante de l'AppBar.
      body: isLoading // Évaluation de la condition ternaire basée sur l'état de chargement.
        ? const Center(child: CircularProgressIndicator()) // Si isLoading est vrai, affichage d'un cercle de progression centré.
        : RefreshIndicator( // Sinon (si faux), affichage de la liste enveloppée d'un RefreshIndicator pour le tirage-pour-actualiser.
            onRefresh: _fetchRooms, // Action de rafraîchissement déclenchant la méthode asynchrone _fetchRooms.
            child: ListView.builder( // Création d'une liste défilable générée à la volée.
              padding: const EdgeInsets.all(20), // Ajout d'une marge interne globale de 20 pixels autour de la liste.
              itemCount: rooms.length, // Définition du nombre d'éléments dans la liste en fonction du tableau rooms.
              itemBuilder: (context, index) { // Définition de la fonction de construction pour chaque élément de la liste.
                final room = rooms[index]; // Extraction des données du salon courant via l'index de la liste.
                return GestureDetector( // Enveloppement de l'élément dans un GestureDetector pour capter les clics.
                  onTap: () { // Définition de l'action à exécuter lors d'un appui sur le salon.
                    Navigator.push(context, MaterialPageRoute( // Ajout d'une nouvelle page (l'écran de chat) à la pile de navigation.
                      builder: (context) => ChatRoomScreen(room: room), // Définition du constructeur générant la page ChatRoomScreen avec les données du salon.
                    )); // Parenthèses fermantes de Navigator.push et MaterialPageRoute.
                  }, // Accolade fermante de la méthode onTap.
                  child: ChatTile( // Utilisation du widget personnalisé ChatTile pour le rendu visuel.
                    title: room['name'], // Transmission du nom du salon récupéré des données.
                    subtitle: 'Rejoindre la discussion', // Transmission d'un sous-titre fixe en français invitant à discuter.
                    icon: _getIconForType(room['type']), // Transmission de l'icône dynamique via la méthode auxiliaire.
                    color: _getColorForType(room['type']), // Transmission de la couleur dynamique via la méthode auxiliaire.
                  ), // Parenthèse fermante du widget ChatTile.
                ); // Parenthèse fermante de GestureDetector.
              }, // Accolade fermante de la méthode itemBuilder.
            ), // Parenthèse fermante du ListView.builder.
          ), // Parenthèse fermante du RefreshIndicator.
      floatingActionButton: isTeacher ? FloatingActionButton( // Condition d'affichage : rend ce bouton flottant uniquement si l'utilisateur est un enseignant.
        onPressed: () { // Action exécutée lors de l'appui sur le bouton.
          Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateChatRoomPage())); // Ouvre la page de création d'un nouveau salon de discussion.
        }, // Fin d'action onTap.
        backgroundColor: AppColors.accentBlue, // Couleur d'accentuation standard de l'application ISET pour les actions principales.
        child: const Icon(Icons.add_comment_rounded, color: Colors.white), // Icône indicative d'ajout de discussion (bulle avec un plus), en blanc pur.
      ) : null, // Si ce n'est pas un prof, on n'ajoute absolument aucun bouton (valeur null).
    ); // Parenthèse fermante et point-virgule du widget Scaffold.
  } // Accolade fermante de la méthode build.
} // Accolade fermante définissant la classe d'état _CommunityHubState.
