import 'dart:io'; // Importation de la bibliothèque dart:io pour manipuler des fichiers locaux (image de profil).
import 'package:flutter/material.dart'; // Importation du framework matériel Flutter pour créer l'interface graphique.
import 'package:image_picker/image_picker.dart'; // Importation du plugin image_picker pour accéder à l'appareil photo et à la galerie.
import 'package:easy_localization/easy_localization.dart'; // Importation d'easy_localization pour traduire les chaînes de l'application.
import '../../core/theme/app_colors.dart'; // Importation de la palette de couleurs globales.
import '../../core/theme/theme_provider.dart'; // Importation du fournisseur de thème (clair/sombre).
import '../../core/services/api_service.dart'; // Importation des services de l'API (déconnexion, téléchargement de l'image).
import '../auth/login_page.dart'; // Importation de la page de connexion pour y rediriger après la déconnexion.
import 'package:shared_preferences/shared_preferences.dart'; // Importation du gestionnaire de préférences partagées pour lire les données locales.
import 'pages/profile_subpages.dart'; // Importation des sous-pages accessibles depuis le profil (info, sécurité, etc.).
import 'widgets/settings_container.dart'; // Importation du conteneur personnalisé encapsulant des paramètres.
import 'widgets/settings_tile.dart'; // Importation des lignes de configuration personnalisées (tuiles).

class IdentityHub extends StatefulWidget { // Déclaration de IdentityHub, le widget d'état pour la page de profil.
  const IdentityHub({super.key}); // Constructeur constant recevant optionnellement une clé.

  @override // Annotation indiquant la redéfinition de la méthode parente createState.
  State<IdentityHub> createState() => _IdentityHubState(); // Création de l'objet d'état associé à cette page de profil.
} // Accolade fermante de la classe IdentityHub.

class _IdentityHubState extends State<IdentityHub> { // Déclaration de la classe d'état privée de IdentityHub.
  String _userName = "..."; // Initialisation du nom d'utilisateur avec des points de suspension (chargement visuel).
  String _userSubtitle = "ISET SILIANA"; // Initialisation du sous-titre de l'utilisateur par défaut à l'institution.
  String? _profilePicUrl; // Déclaration d'une variable optionnelle pour l'URL de la photo de profil (peut être nulle).
  bool _isUploading = false; // Booléen suivant si un téléchargement d'image est actuellement en cours.
  
  final ImagePicker _picker = ImagePicker(); // Instanciation de l'objet ImagePicker pour gérer la sélection d'images.

  void _onThemeChanged() { // Déclaration d'une méthode de rappel exécutée quand le thème global change.
    setState(() {}); // Demande au widget de se reconstruire (mise à jour visuelle des couleurs).
  } // Accolade fermante de _onThemeChanged.

  @override // Annotation de redéfinition de la méthode initState.
  void initState() { // Méthode exécutée une seule fois à la création de l'état du widget.
    super.initState(); // Appel nécessaire de l'initialisation parente.
    themeProvider.addListener(_onThemeChanged); // Inscription de la page aux notifications de changement de thème.
    _loadUserProfile(); // Déclenchement de la récupération asynchrone des données de l'utilisateur.
  } // Accolade fermante de initState.

  Future<void> _loadUserProfile() async { // Déclaration de la méthode asynchrone chargeant le profil sauvegardé localement.
    final prefs = await SharedPreferences.getInstance(); // Accès asynchrone à l'instance SharedPreferences pour la lecture.
    if (!mounted) return; // Sécurité : si le widget a été détruit entre temps, on s'arrête ici.
    
    setState(() { // Appel à setState pour injecter les nouvelles valeurs lues dans l'interface.
      _userName = prefs.getString('user_name') ?? "common.notDefined".tr(); // Lecture du nom, ou traduction d'une chaîne par défaut.
      _profilePicUrl = prefs.getString('user_profile_picture'); // Lecture de l'URL de la photo de profil.
      if (_profilePicUrl != null && _profilePicUrl!.isEmpty) { // Vérification si la chaîne est non-nulle mais vide.
         _profilePicUrl = null; // Si c'est le cas, on la force explicitement à null.
      } // Accolade fermante de cette condition.
      
      final classe = prefs.getString('user_classe') ?? ""; // Lecture de la classe de l'étudiant (ex: DSI2.1).
      final department = prefs.getString('user_department') ?? ""; // Lecture du département de l'étudiant.
      
      if (classe.isNotEmpty && department.isNotEmpty) { // Vérifie si on a à la fois la classe et le département.
        _userSubtitle = "$classe - $department"; // Si oui, création du sous-titre combiné "Classe - Département".
      } else if (classe.isNotEmpty) { // Sinon, vérifie si on n'a que la classe.
        _userSubtitle = "$classe - ISET SILIANA"; // Si oui, combinaison "Classe - Institut".
      } else { // Si on n'a aucune des deux infos.
        _userSubtitle = "ISET SILIANA"; // Maintien du nom de l'institut comme sous-titre par défaut.
      } // Accolade fermante des vérifications de sous-titre.
    }); // Parenthèse fermante du setState.
  } // Accolade fermante de _loadUserProfile.

  Future<void> _pickAndUploadImage(ImageSource source) async { // Déclaration de la méthode asynchrone pour la sélection et l'envoi d'image.
    Navigator.pop(context); // Fermeture de la fenêtre modale (bottom sheet) de sélection d'origine (caméra/galerie).
    final pickedFile = await _picker.pickImage(source: source, maxWidth: 800, maxHeight: 800); // Lancement de l'outil natif de capture avec une contrainte de taille.
    
    if (pickedFile != null) { // Vérification si l'utilisateur a effectivement pris/sélectionné une photo.
      if (!mounted) return; // Vérification de sécurité avant modification d'état.
      setState(() => _isUploading = true); // Mise à jour de l'interface pour afficher la barre/roue de progression.
      
      final prefs = await SharedPreferences.getInstance(); // Accès asynchrone aux préférences pour récupérer l'identifiant.
      final userId = prefs.getString('user_id') ?? ''; // Lecture de l'identifiant utilisateur courant.
      
      if (userId.isNotEmpty) { // Si un identifiant valide existe.
        final result = await ApiService.uploadProfilePicture(userId, File(pickedFile.path)); // Envoi du fichier image à l'API via son chemin physique.
        if (result['success']) { // Si la requête réseau de téléchargement réussit.
          setState(() { // Modification de l'état pour finaliser l'upload.
            _profilePicUrl = result['url']; // Sauvegarde de la nouvelle URL renvoyée par le serveur.
            _isUploading = false; // Désactivation de l'indicateur de progression.
          }); // Parenthèse fermante de setState.
          if (!mounted) return; // Sécurité avant affichage d'une notification.
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("common.profilePhotoUpdated".tr()))); // Affichage d'une notification confirmant la mise à jour traduite.
        } else { // Si le téléchargement échoue du côté API.
          setState(() => _isUploading = false); // Annulation du mode de chargement.
          if (!mounted) return; // Sécurité.
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message']))); // Affichage d'une notification contenant le message d'erreur serveur.
        } // Accolade fermante de l'alternative d'échec API.
      } else { // Si l'identifiant utilisateur n'a pas pu être lu.
        setState(() => _isUploading = false); // Annulation de l'état de téléchargement.
      } // Accolade fermante du bloc vérifiant l'ID utilisateur.
    } // Accolade fermante de la sélection d'image.
  } // Accolade fermante de _pickAndUploadImage.

  void _showImagePickerBottomSheet() { // Déclaration d'une méthode pour afficher un panneau glissant de sélection.
    showModalBottomSheet( // Appel à la fonction Flutter ouvrant un menu en bas de l'écran.
      context: context, // Transmission du contexte actuel.
      backgroundColor: AppColors.cardBg(context), // Définition du fond dynamique de la modale.
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), // Arrondissement des deux coins supérieurs à 20px.
      builder: (context) { // Constructeur du contenu de cette fenêtre modale.
        return SafeArea( // Emballage dans SafeArea pour ne pas chevaucher la barre de navigation du système.
          child: Wrap( // Utilisation de Wrap pour que le panneau s'adapte verticalement à son contenu.
            children: [ // Liste des éléments du menu de sélection.
              ListTile( // Élément de liste standard (bouton ligne).
                leading: const Icon(Icons.photo_library, color: AppColors.accentBlue), // Icône de bibliothèque média bleue à gauche.
                title: Text("common.chooseGallery".tr(), style: const TextStyle(fontWeight: FontWeight.bold)), // Texte gras "Choisir de la galerie".
                onTap: () => _pickAndUploadImage(ImageSource.gallery), // Action au clic : lancer la méthode avec la source Galerie.
              ), // Parenthèse fermante de ce premier ListTile.
              ListTile( // Deuxième élément de liste.
                leading: const Icon(Icons.camera_alt, color: AppColors.tileOrange), // Icône de caméra orange.
                title: Text("common.takePhoto".tr(), style: const TextStyle(fontWeight: FontWeight.bold)), // Texte gras "Prendre une photo".
                onTap: () => _pickAndUploadImage(ImageSource.camera), // Action au clic : lancer la méthode avec la source Appareil Photo.
              ), // Parenthèse fermante du ListTile de la caméra.
            ], // Crochet fermant des éléments du Wrap.
          ), // Parenthèse fermante de Wrap.
        ); // Parenthèse fermante de SafeArea.
      } // Accolade fermante du builder de la modale.
    ); // Parenthèse fermante de showModalBottomSheet.
  } // Accolade fermante de _showImagePickerBottomSheet.

  @override // Annotation redéfinissant la méthode dispose.
  void dispose() { // Méthode de destruction finale du widget.
    themeProvider.removeListener(_onThemeChanged); // Désabonnement de l'écouteur de thème pour éviter des fuites mémoire.
    super.dispose(); // Appel indispensable de la méthode de destruction parente.
  } // Accolade fermante de dispose.

  void _navigateTo(BuildContext context, Widget page) { // Méthode utilitaire pour naviguer facilement vers un autre widget écran.
    Navigator.push(context, MaterialPageRoute(builder: (context) => page)); // Pousse la page demandée sur la pile de navigation.
  } // Accolade fermante de _navigateTo.

  void _showLogoutDialog(BuildContext context) { // Déclaration de la méthode affichant une pop-up de confirmation de déconnexion.
    showDialog( // Appel à la fonction Flutter de boîte de dialogue.
      context: context, // Contexte utilisé pour ancrer la dialogue.
      builder: (context) => AlertDialog( // Création du composant visuel AlertDialog.
        title: Text("profile.logoutConfirmTitle".tr(), style: TextStyle(color: AppColors.mainText(context))), // Titre de la boîte (ex: "Se déconnecter ?").
        content: Text("profile.logoutConfirmDesc".tr(), style: TextStyle(color: AppColors.mutedText(context))), // Description ou question au centre de la boîte.
        actions: [ // Liste des boutons de décision.
          TextButton( // Bouton de type texte (Annuler).
            onPressed: () => Navigator.pop(context), // Clic : Ferme uniquement la boîte de dialogue.
            child: Text("profile.cancel".tr(), style: TextStyle(color: AppColors.mainText(context))), // Texte du bouton d'annulation stylisé.
          ), // Parenthèse fermante du bouton Annuler.
          TextButton( // Bouton de type texte (Confirmer).
            onPressed: () async { // Action asynchrone de confirmation.
              Navigator.pop(context); // Fermeture immédiate de la boîte de dialogue pour ne pas bloquer l'interface.
              await ApiService.logout(); // Appel de la méthode d'API asynchrone qui efface le token et les données locales.
              if (!mounted) return; // Vérification de sécurité standard.
              Navigator.pushAndRemoveUntil( // Fonction de navigation supprimant tout l'historique derrière elle.
                context, // Contexte de navigation.
                MaterialPageRoute(builder: (context) => const LoginPage()), // Redirection vers la page de connexion (LoginPage).
                (route) => false, // Condition 'false' signifiant "supprimer absolument toutes les routes précédentes".
              ); // Parenthèse fermante du système de routage.
            }, // Accolade fermante de l'action de confirmation.
            child: Text("profile.confirmLogout".tr(), style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)), // Texte gras rouge pour souligner l'aspect critique de l'action.
          ), // Parenthèse fermante du bouton de confirmation.
        ], // Crochet fermant des actions.
      ), // Parenthèse fermante de AlertDialog.
    ); // Parenthèse fermante de showDialog.
  } // Accolade fermante de _showLogoutDialog.

  @override // Annotation redéfinissant la méthode constructrice d'interface.
  Widget build(BuildContext context) { // Méthode build retournant les éléments graphiques finaux.
    return Scaffold( // Retourne l'échafaudage de base de l'écran.
      appBar: AppBar( // Définition de l'en-tête (barre d'application).
        title: Text("profile.title".tr(), style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.headerText(context))), // Titre gras traduit (ex: Profil).
        centerTitle: true, // Centrage visuel du titre.
        elevation: 0, // AppBar entièrement plate (aucune ombre en dessous).
      ), // Parenthèse fermante de l'AppBar.
      body: ListView( // Corps principal constitué d'une liste défilable d'éléments.
        padding: const EdgeInsets.all(20), // Marge généreuse de 20 pixels sur tous les bords de la liste.
        children: [ // Début de la liste des widgets enfants verticaux.
          Center( // Centrage horizontal de l'en-tête de profil.
            child: Column( // Colonne regroupant l'avatar, le nom et le sous-titre.
              children: [ // Début des enfants de cette colonne centrale.
                GestureDetector( // Détecteur de clics sur l'avatar pour lancer le changement de photo.
                  onTap: _isUploading ? null : _showImagePickerBottomSheet, // Si téléchargement en cours, clic désactivé (null), sinon ouverture de la sélection.
                  child: Stack( // Utilisation d'un empilement (Stack) pour superposer l'avatar, le loader et la petite icône de caméra.
                    children: [ // Éléments empilés.
                      CircleAvatar( // Widget affichant un cercle pour l'image.
                        radius: 50, // Grand rayon de 50 pixels (diamètre 100).
                        backgroundColor: AppColors.navBarBg(context), // Fond utilisé par défaut s'il n'y a pas d'image.
                        backgroundImage: _profilePicUrl != null // Condition ternaire testant si une image existe.
                            ? NetworkImage("${ApiService.baseUrl.replaceAll('/api', '')}$_profilePicUrl") // Si oui, création de l'image réseau avec base d'URL.
                            : null, // Sinon, pas d'image de fond.
                        child: _profilePicUrl == null // Condition ternaire pour l'enfant interne du cercle.
                            ? const Icon(Icons.person, size: 50, color: Colors.white) // Si aucune image, on y place une grosse icône de personne blanche.
                            : null, // Sinon, rien en plus de l'image.
                      ), // Parenthèse fermante du CircleAvatar.
                      if (_isUploading) // Condition affichant un loader par dessus si un upload est actif.
                        const Positioned.fill( // Ce widget occupe 100% de la zone de l'avatar.
                          child: CircularProgressIndicator(color: AppColors.accentBlue), // Le spinner bleu tournant.
                        ), // Parenthèse fermante de Positioned.fill.
                      if (!_isUploading) // Condition de repos affichant l'icône de la caméra.
                        Positioned( // Positionnement absolu par rapport au parent (la Stack).
                          bottom: 0, // Placement tout en bas.
                          right: 0, // Placement tout à droite.
                          child: Container( // Création d'un petit badge circulaire contenant l'icône.
                            padding: const EdgeInsets.all(6), // Espace intérieur du badge.
                            decoration: BoxDecoration( // Aspect du badge.
                              color: AppColors.accentBlue, // Remplissage bleu.
                              shape: BoxShape.circle, // Forme ronde.
                              border: Border.all(color: AppColors.cardBg(context), width: 2), // Bordure externe pour faire un "trou" visuel autour.
                            ), // Parenthèse fermante de BoxDecoration.
                            child: const Icon(Icons.camera_alt, size: 14, color: Colors.white), // Petite icône de caméra blanche de 14 pixels.
                          ), // Parenthèse fermante du conteneur du badge.
                        ), // Parenthèse fermante de Positioned.
                    ], // Crochet fermant des éléments de la Stack.
                  ), // Parenthèse fermante de la Stack.
                ), // Parenthèse fermante du GestureDetector.
                const SizedBox(height: 16), // Espacement de 16 pixels entre la photo et le nom.
                Text( // Affichage textuel du nom d'utilisateur.
                  _userName, // Variable contenant le nom.
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.mainText(context)), // Grande police (22), grasse, couleur adaptative.
                ), // Parenthèse fermante du Text du nom.
                const SizedBox(height: 4), // Très petit espace de 4 pixels.
                Text(_userSubtitle, style: TextStyle(color: AppColors.mutedText(context), fontSize: 14)), // Affichage de la classe/département en plus petit (14) et couleur assourdie.
              ], // Crochet fermant de la colonne d'en-tête de profil.
            ), // Parenthèse fermante de Column.
          ), // Parenthèse fermante de Center.
          
          const SizedBox(height: 30), // Espace large (30px) avant la première section de configuration.

          Text("profile.general".tr(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.mutedText(context), letterSpacing: 1.2)), // Titre de section "Général", traduit, tout petit et espacé.
          const SizedBox(height: 10), // Espace entre le titre de section et le bloc de paramètres.
          SettingsContainer( // Utilisation d'un bloc regroupant visuellement des options de paramétrage.
            children: [ // Liste des tuiles (boutons de configuration) à l'intérieur du conteneur.
              SettingsTile( // Tuile dirigeant vers les informations personnelles.
                icon: Icons.person_outline, title: "profile.personalInfo".tr(), iconColor: AppColors.accentBlue, // Définition de l'icône, du texte traduit et de la couleur bleue.
                onTap: () => _navigateTo(context, const PersonalInfoPage()) // Navigation lors du clic vers la page PersonalInfoPage.
              ), // Parenthèse fermante de cette première SettingsTile.
              SettingsTile( // Tuile dirigeant vers le parcours académique.
                icon: Icons.school_outlined, title: "profile.academicPath".tr(), iconColor: AppColors.tilePurple, // Configuration de l'icône (école), titre, et couleur (violet).
                onTap: () => _navigateTo(context, const AcademicPathPage()) // Action de navigation.
              ), // Parenthèse fermante de la deuxième tuile.
              SettingsTile( // Tuile dirigeant vers la page de configuration des notifications.
                icon: Icons.notifications_none_rounded, title: "profile.notifications".tr(), iconColor: AppColors.tileOrange, // Configuration icône/titre/couleur orange.
                onTap: () => _navigateTo(context, const NotificationsSettingsPage()) // Redirection vers la page dédiée.
              ), // Parenthèse fermante de la troisième tuile.
            ], // Crochet fermant de la première grappe de tuiles.
          ), // Parenthèse fermante du SettingsContainer Général.

          const SizedBox(height: 25), // Espace vertical de séparation entre les sections (25 pixels).

          Text("profile.preferences".tr(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.mutedText(context), letterSpacing: 1.2)), // Titre de section "Préférences", traduit et formaté.
          const SizedBox(height: 10), // Espace avant les tuiles.
          SettingsContainer( // Second regroupement visuel pour les options techniques.
            children: [ // Liste des éléments techniques.
              SettingsTile( // Tuile dirigeant vers la sélection de la langue.
                icon: Icons.language, // Icône de globe terrestre.
                title: "profile.language".tr(), // Traduction du mot Langue.
                iconColor: AppColors.tileGreen, // Couleur verte assignée.
                trailingText: context.locale.languageCode == 'en' ? "settings.en".tr() : context.locale.languageCode == 'ar' ? "settings.ar".tr() : "settings.fr".tr(), // Évaluation de la langue active pour afficher "English", "العربية" ou "Français" dynamiquement à droite.
                onTap: () => _navigateTo(context, const LanguageSettingsPage()) // Au clic, redirection vers l'écran dédié.
              ), // Parenthèse fermante de la tuile Langue.
              SettingsTile( // Tuile de gestion directe du mode Sombre.
                icon: Icons.dark_mode_outlined, title: "profile.darkMode".tr(), iconColor: Colors.blueGrey, // Icône de lune, titre traduit, couleur gris bleuté.
                trailing: Switch( // Widget interactif de type commutateur (Switch) affiché à la place de la flèche standard.
                  value: themeProvider.isDark, // La valeur du switch (vrai/faux) lit l'état actuel du thème sombre depuis le themeProvider.
                  onChanged: (val) { // Action déclenchée par l'interaction avec le switch.
                    themeProvider.toggleTheme(val); // Appel de la méthode globale de basculement avec la nouvelle valeur.
                  }, // Accolade fermante de onChanged.
                  activeColor: AppColors.accentBlue // Couleur bleue du commutateur quand il est à ON.
                ) // Parenthèse fermante de l'instanciation de Switch.
              ), // Parenthèse fermante de la tuile du mode sombre.
              SettingsTile( // Tuile menant aux réglages de sécurité.
                icon: Icons.lock_outline, title: "profile.security".tr(), iconColor: AppColors.tileRed, // Icône de cadenas, mot "Sécurité", couleur rouge.
                onTap: () => _navigateTo(context, const SecuritySettingsPage()) // Redirection classique.
              ), // Parenthèse fermante de la tuile Sécurité.
            ], // Crochet fermant pour la section des préférences.
          ), // Parenthèse fermante du second SettingsContainer.

          const SizedBox(height: 25), // Nouvel espacement de séparation (25px).
          
          SettingsContainer( // Dernier regroupement (divers et sortie).
            children: [ // Tuiles associées.
              SettingsTile( // Tuile pour la page d'aide/FAQ.
                icon: Icons.help_outline, title: "profile.helpSupport".tr(), iconColor: Colors.blueGrey, // Point d'interrogation, traduction "Aide", couleur gris.
                onTap: () => _navigateTo(context, const HelpSupportPage()) // Redirection vers le support.
              ), // Parenthèse fermante de la tuile de support.
              SettingsTile( // Dernière tuile critique : la déconnexion.
                icon: Icons.logout_rounded, title: "profile.logout".tr(), iconColor: Colors.redAccent, hideArrow: true, textColor: Colors.redAccent, // Icône de porte, mot "Déconnexion", masquage explicite de la flèche de droite, forçage des couleurs au rouge.
                onTap: () => _showLogoutDialog(context) // Appel direct de la méthode générant le pop-up d'avertissement.
              ), // Parenthèse fermante de la tuile de déconnexion.
            ], // Crochet fermant du dernier conteneur.
          ), // Parenthèse fermante du troisième SettingsContainer.

          const SizedBox(height: 100), // Très large espace vide final (100px) pour permettre de défiler au-delà de la barre de navigation incurvée.
        ], // Crochet fermant des widgets enfants du ListView global.
      ), // Parenthèse fermante du widget ListView (le corps principal).
    ); // Parenthèse fermante de la méthode retournant Scaffold.
  } // Accolade fermante de la méthode build.
} // Accolade fermante de l'état privé _IdentityHubState.
