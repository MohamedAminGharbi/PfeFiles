import 'package:flutter/material.dart'; // Importation du package matériel de Flutter pour utiliser les composants visuels.
import 'package:google_fonts/google_fonts.dart'; // Importation du package google_fonts pour personnaliser la typographie.
import 'package:easy_localization/easy_localization.dart'; // Importation du package easy_localization pour la traduction des textes.
import '../../core/theme/app_colors.dart'; // Importation du fichier définissant la palette de couleurs de l'application.
import '../../navigation/app_shell.dart'; // Importation du composant app_shell qui sert de coquille de navigation pour les étudiants.
import '../../core/services/api_service.dart'; // Importation du service api_service pour effectuer les requêtes réseau (login, etc.).
import '../../navigation/teacher_app_shell.dart'; // Importation de teacher_app_shell, l'interface principale pour les enseignants.
import 'package:google_sign_in/google_sign_in.dart'; // Importation du package Google Sign In pour l'authentification tierce.
import 'forgot_password_page.dart'; // Importation de la page de réinitialisation de mot de passe.


class LoginPage extends StatefulWidget { // Déclaration de la classe LoginPage qui hérite de StatefulWidget car son état change (chargement, etc.).
  const LoginPage({super.key}); // Constructeur constant pour LoginPage, qui transfère la clé au parent.

  @override // Annotation indiquant que cette méthode redéfinit celle de la classe parente.
  State<LoginPage> createState() => _LoginPageState(); // Création et retour de l'état mutable _LoginPageState associé à cette page.
} // Accolade fermante de la définition de la classe LoginPage.

class _LoginPageState extends State<LoginPage> { // Déclaration de la classe _LoginPageState qui gère l'état privé de LoginPage.
  final _emailController = TextEditingController(); // Instanciation d'un contrôleur de texte pour lire et modifier le champ email/CIN.
  final _passwordController = TextEditingController(); // Instanciation d'un contrôleur de texte pour lire et modifier le champ mot de passe.
  bool _obscurePassword = true; // Déclaration d'un booléen initialisé à vrai pour masquer le texte du mot de passe par défaut.
  bool _isLoading = false; // Déclaration d'un booléen initialisé à faux pour suivre l'état de chargement lors de la requête de connexion.

  void _handleLogin() async { // Déclaration de la méthode asynchrone _handleLogin appelée lors du clic sur le bouton de connexion.
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) { // Vérification si l'un des deux champs (email ou mot de passe) est vide.
      ScaffoldMessenger.of(context).showSnackBar( // Affichage d'une bannière de notification (SnackBar) en bas de l'écran via le contexte.
        SnackBar( // Instanciation du widget SnackBar pour afficher le message d'erreur.
          content: Text("common.fillAllFields".tr(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), // Contenu du SnackBar : texte traduit indiquant de remplir tous les champs, en blanc et en gras.
          backgroundColor: AppColors.tileRed, // Définition de la couleur de fond du SnackBar à rouge (indiquant une erreur).
          behavior: SnackBarBehavior.floating, // Comportement du SnackBar configuré comme flottant au-dessus du contenu.
        ) // Parenthèse fermante de l'instanciation du SnackBar.
      ); // Parenthèse fermante et point-virgule de l'appel à showSnackBar.
      return; // Interruption de la méthode pour empêcher la requête réseau si les champs sont vides.
    } // Accolade fermante du bloc conditionnel de validation des champs.

    setState(() { // Appel à setState pour déclencher la reconstruction de l'interface et afficher l'indicateur de chargement.
      _isLoading = true; // Modification de la variable d'état _isLoading à vrai pour indiquer que le traitement est en cours.
    }); // Fin de l'appel à setState.

    final result = await ApiService.login( // Déclaration de la variable result et attente (await) de la réponse de la méthode de connexion de l'API.
      _emailController.text.trim(), // Transmission du texte du champ email, en enlevant les espaces au début et à la fin.
      _passwordController.text, // Transmission du texte du champ mot de passe sans modification.
    ); // Parenthèse fermante et point-virgule de l'appel à ApiService.login.

    if (!mounted) return; // Vérification de sécurité pour s'assurer que le widget est toujours dans l'arbre avant de mettre à jour l'état.

    setState(() { // Nouvel appel à setState pour reconstruire l'interface après la fin de la requête réseau.
      _isLoading = false; // Remise de _isLoading à faux pour cacher l'indicateur de chargement.
    }); // Fin de l'appel à setState.

    if (result['require2FA'] == true) { // Vérification si la réponse de l'API indique qu'une double authentification (2FA) est requise.
      _show2FADialog(result['userId']); // Si oui, appel de la méthode _show2FADialog en lui passant l'identifiant de l'utilisateur.
      return; // Interruption de la méthode car l'utilisateur doit d'abord passer l'étape 2FA.
    } // Accolade fermante du bloc conditionnel vérifiant la condition 2FA.

    if (result['success']) { // Vérification si la connexion classique (sans 2FA ou après validation implicite) a réussi.
      final role = result['data']['user']['role'] ?? 'student'; // Extraction du rôle de l'utilisateur depuis les données, ou 'student' par défaut si absent.
      
      if (role == 'admin') { // Vérification si le rôle de l'utilisateur connecté est administrateur.
        ScaffoldMessenger.of(context).showSnackBar( // Affichage d'une notification SnackBar pour informer l'administrateur.
          SnackBar( // Instanciation du widget SnackBar pour l'administrateur.
            content: Text( // Création d'un widget Text pour le contenu de la notification.
              "common.adminWebOnly".tr(), // Utilisation du texte traduit indiquant que les administrateurs doivent utiliser le web.
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), // Style du texte : couleur blanche et épaisseur de police en gras.
            ), // Parenthèse fermante du widget Text.
            backgroundColor: AppColors.tileRed, // Définition du fond en rouge pour signaler que l'accès mobile est refusé.
            behavior: SnackBarBehavior.floating, // Positionnement flottant pour la notification.
            duration: const Duration(seconds: 4), // Maintien de la notification affichée pendant 4 secondes.
          ), // Parenthèse fermante de l'instanciation du SnackBar.
        ); // Parenthèse fermante et point-virgule de showSnackBar.
        return; // Interruption de la méthode pour empêcher la navigation d'un administrateur dans l'app mobile.
      } // Accolade fermante du bloc conditionnel de l'administrateur.

      Widget nextScreen; // Déclaration d'une variable de type Widget pour stocker l'écran de destination selon le rôle.
      if (role == 'teacher') { // Vérification si le rôle de l'utilisateur est enseignant (teacher).
        nextScreen = const TeacherAppShell(); // Si oui, affectation du widget TeacherAppShell à la variable nextScreen.
      } else { // Bloc exécuté si l'utilisateur n'est pas enseignant (ni admin), donc un étudiant.
        nextScreen = const AppShell(); // Affectation du widget AppShell (pour étudiants) à la variable nextScreen.
      } // Accolade fermante du bloc conditionnel else.

      Navigator.pushReplacement( // Remplacement de l'écran actuel (login) par l'écran de destination dans la pile de navigation.
        context, // Transmission du contexte actuel pour le Navigator.
        MaterialPageRoute(builder: (context) => nextScreen), // Création d'une route matérielle (MaterialPageRoute) qui construit l'écran ciblé.
      ); // Parenthèse fermante de l'appel à pushReplacement.
    } else { // Bloc exécuté si la tentative de connexion a échoué (succès == false).
      String errorMsg = result['message'] ?? "common.serverError".tr(); // Récupération du message d'erreur de l'API, ou texte d'erreur serveur par défaut.
      if (errorMsg.contains("Erreur de connexion") || errorMsg.contains("Unable to reach")) { // Vérification si l'erreur concerne un problème de réseau ou d'injoignabilité.
        errorMsg = "common.serverError".tr(); // Si oui, forçage d'un message générique d'erreur serveur traduit.
      } // Accolade fermante de la condition vérifiant les erreurs réseau.
      
      ScaffoldMessenger.of(context).showSnackBar( // Affichage d'une notification SnackBar pour relayer l'erreur à l'utilisateur.
        SnackBar( // Création de l'objet SnackBar d'erreur.
          content: Text(errorMsg, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), // Affichage du texte d'erreur en blanc et en gras.
          backgroundColor: AppColors.tileRed, // Définition de l'arrière-plan du message d'erreur en rouge.
          behavior: SnackBarBehavior.floating, // Configuration du SnackBar pour être flottant.
          duration: const Duration(seconds: 4), // Durée d'affichage de l'erreur définie à 4 secondes.
        ) // Parenthèse fermante de l'objet SnackBar.
      ); // Parenthèse fermante de showSnackBar.
    } // Accolade fermante du bloc conditionnel if-else gérant le succès ou l'échec de la connexion.
  } // Accolade fermante de la méthode _handleLogin.

  Future<void> _handleGoogleSignIn() async { // Déclaration de la méthode asynchrone gérant la connexion via Google
    // Simulation ou désactivation temporaire pour corriger l'erreur de compilation GoogleSignIn
    ScaffoldMessenger.of(context).showSnackBar( // Affichage d'un message d'information
      const SnackBar(content: Text("La connexion Google est temporairement désactivée."), backgroundColor: AppColors.tileOrange) // Configuration du SnackBar d'information
    ); // Fin de l'appel à showSnackBar
  } // Fin de la méthode _handleGoogleSignIn

  void _show2FADialog(int userId) { // Déclaration de la méthode privée affichant la boîte de dialogue pour la double authentification.
    final TextEditingController tokenController = TextEditingController(); // Création d'un contrôleur de texte local pour le champ du code 2FA.
    bool isVerifying = false; // Variable booléenne locale pour suivre l'état de vérification en cours du code 2FA.

    showDialog( // Appel à la fonction showDialog de Flutter pour afficher une modale.
      context: context, // Transmission du contexte de la page pour attacher la boîte de dialogue.
      barrierDismissible: false, // Empêche la fermeture de la boîte de dialogue en cliquant à l'extérieur.
      builder: (context) => StatefulBuilder( // Utilisation d'un StatefulBuilder pour pouvoir modifier l'état à l'intérieur du dialogue.
        builder: (context, setDialogState) { // Définition de la fonction builder recevant un setDialogState pour mettre à jour la modale.
          return AlertDialog( // Retourne un widget AlertDialog représentant la fenêtre modale.
            backgroundColor: AppColors.surfaceBg(context), // Définition de la couleur de fond dynamique selon le thème clair/sombre.
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Application de coins arrondis (16 pixels) à la boîte de dialogue.
            title: Text( // Titre principal de la boîte de dialogue.
              "twofa.title".tr(), // Utilisation de la clé de traduction pour afficher le titre de la 2FA.
              style: TextStyle(color: AppColors.mainText(context), fontWeight: FontWeight.bold), // Application de la couleur de texte principale et mise en gras.
            ), // Parenthèse fermante du widget Text du titre.
            content: Column( // Corps du dialogue structuré dans une colonne verticale.
              mainAxisSize: MainAxisSize.min, // La colonne prend le minimum d'espace vertical nécessaire.
              children: [ // Liste des widgets enfants de la colonne.
                Text( // Texte affichant les instructions pour l'utilisateur.
                  "twofa.instruction".tr(), // Utilisation du texte traduit indiquant d'entrer le code à 6 chiffres.
                  style: TextStyle(color: AppColors.mutedText(context), fontSize: 13), // Application d'un style de texte atténué et de taille 13.
                ), // Parenthèse fermante du widget Text d'instruction.
                const SizedBox(height: 16), // Ajout d'un espacement vertical fixe de 16 pixels.
                TextField( // Champ de saisie de texte pour le code 2FA.
                  controller: tokenController, // Liaison du champ avec le contrôleur local tokenController.
                  keyboardType: TextInputType.number, // Affichage d'un clavier numérique sur mobile.
                  maxLength: 6, // Limitation stricte de la saisie à 6 caractères.
                  style: TextStyle(color: AppColors.mainText(context), letterSpacing: 5, fontSize: 24, fontWeight: FontWeight.bold), // Style du texte saisi : espacé, grand, gras.
                  textAlign: TextAlign.center, // Centrage horizontal du texte à l'intérieur du champ.
                  decoration: InputDecoration( // Définition des éléments de décoration visuelle du champ.
                    counterText: "", // Masquage du compteur de caractères par défaut (ex: "0/6").
                    filled: true, // Activation du remplissage du fond du champ.
                    fillColor: AppColors.cardBg(context), // Définition de la couleur de remplissage (identique aux cartes).
                    hintText: "000000", // Texte d'indication (placeholder) affiché quand le champ est vide.
                    hintStyle: TextStyle(color: AppColors.mutedText(context).withValues(alpha: 0.5)), // Style semi-transparent du placeholder.
                    border: OutlineInputBorder( // Bordure extérieure entourant le champ.
                      borderRadius: BorderRadius.circular(12), // Bordure arrondie de 12 pixels.
                      borderSide: BorderSide.none, // Suppression du trait de bordure pour un effet plat.
                    ), // Parenthèse fermante de OutlineInputBorder.
                  ), // Parenthèse fermante de InputDecoration.
                ), // Parenthèse fermante de TextField.
              ], // Crochet fermant de la liste des enfants de Column.
            ), // Parenthèse fermante de Column.
            actions: [ // Liste des boutons d'action situés en bas de la boîte de dialogue.
              TextButton( // Bouton "Annuler" sous forme de texte simple.
                onPressed: isVerifying ? null : () => Navigator.pop(context), // Désactivation du bouton si vérification en cours, sinon ferme la modale.
                child: Text("common.cancel".tr(), style: TextStyle(color: AppColors.mutedText(context))), // Texte du bouton traduit, de couleur atténuée.
              ), // Parenthèse fermante de TextButton.
              ElevatedButton( // Bouton "Vérifier" mis en évidence.
                onPressed: isVerifying ? null : () async { // Désactivation si déjà en cours de vérification, sinon définition d'une action asynchrone.
                  if (tokenController.text.length != 6) return; // Si le code saisi ne fait pas exactement 6 caractères, ne rien faire.
                  
                  setDialogState(() => isVerifying = true); // Mise à jour de l'état de la modale pour afficher le chargement (isVerifying = true).
                  
                  final result = await ApiService.verifyLogin2FA(userId, tokenController.text); // Requête réseau pour vérifier le code 2FA de cet utilisateur.
                  
                  setDialogState(() => isVerifying = false); // Fin du chargement, remise à jour de l'état de la modale à false.

                  if (result['success']) { // Vérification si le code 2FA a été validé avec succès par l'API.
                    Navigator.pop(context); // Fermeture de la boîte de dialogue 2FA.
                    _proceedToApp(result['user']['role']); // Appel de la méthode _proceedToApp avec le rôle récupéré de l'API.
                  } else { // Si la vérification a échoué (code invalide, expiré).
                    ScaffoldMessenger.of(context).showSnackBar( // Affichage d'un message d'erreur via SnackBar.
                      SnackBar(content: Text(result['message'] ?? "twofa.invalidCode".tr()), backgroundColor: AppColors.tileRed) // Le texte d'erreur serveur ou par défaut, sur fond rouge.
                    ); // Parenthèse fermante de l'appel à showSnackBar.
                  } // Accolade fermante de la condition d'échec 2FA.
                }, // Accolade fermante de l'action onPressed.
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentBlue), // Configuration du style du bouton avec la couleur accentuée (bleu).
                child: isVerifying // Condition : si isVerifying est vrai.
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) // Affichage d'un petit indicateur de chargement circulaire blanc.
                    : Text("common.verify".tr(), style: const TextStyle(color: Colors.white)), // Sinon, affichage du texte traduit "Vérifier".
              ), // Parenthèse fermante du ElevatedButton.
            ], // Crochet fermant des actions.
          ); // Parenthèse fermante de l'AlertDialog.
        } // Accolade fermante de la fonction builder interne.
      ), // Parenthèse fermante du StatefulBuilder.
    ); // Parenthèse fermante et point-virgule de l'appel showDialog.
  } // Accolade fermante de la méthode _show2FADialog.

  void _proceedToApp(String role) { // Déclaration de la méthode routant l'utilisateur vers la bonne interface selon son rôle.
    if (role == 'admin') { // Vérification si l'utilisateur possède le rôle administrateur.
      ScaffoldMessenger.of(context).showSnackBar( // Affichage d'une notification refusant l'accès.
        SnackBar(content: Text("common.adminWebOnly".tr()), backgroundColor: AppColors.tileRed) // Message spécifiant que le tableau de bord admin est sur le web uniquement.
      ); // Parenthèse fermante de showSnackBar.
      return; // Interruption pour empêcher la navigation.
    } // Accolade fermante de la vérification administrateur.
    Navigator.pushReplacement( // Redirection de l'utilisateur en remplaçant la page de connexion.
      context, // Contexte de navigation.
      MaterialPageRoute(builder: (context) => role == 'teacher' ? const TeacherAppShell() : const AppShell()), // Route menant vers l'interface enseignant si le rôle est teacher, sinon vers l'interface étudiant.
    ); // Parenthèse fermante de l'appel à pushReplacement.
  } // Accolade fermante de la méthode _proceedToApp.

  @override // Annotation de la surcharge de la méthode dispose.
  void dispose() { // Déclaration de la méthode dispose, appelée lorsque le widget est détruit de manière permanente.
    _emailController.dispose(); // Nettoyage et libération de la mémoire utilisée par le contrôleur email.
    _passwordController.dispose(); // Nettoyage et libération de la mémoire utilisée par le contrôleur de mot de passe.
    super.dispose(); // Appel obligatoire de la méthode dispose parente pour finaliser la destruction.
  } // Accolade fermante de la méthode dispose.

  @override // Annotation de la surcharge de la méthode build chargée de construire le rendu graphique.
  Widget build(BuildContext context) { // Déclaration de la méthode build renvoyant l'arbre de widgets.
    return Scaffold( // Retourne le widget Scaffold principal servant de canevas à l'écran.
      body: SafeArea( // Utilisation de SafeArea pour éviter que le contenu ne chevauche l'encoche, la barre d'état ou de navigation du téléphone.
        child: SingleChildScrollView( // Composant rendant le contenu défilable, utile pour les petits écrans ou lors de l'ouverture du clavier.
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0), // Application de marges internes sur les côtés (24px) et en haut/bas (40px).
          child: Column( // Colonne principale agençant les éléments verticalement.
            crossAxisAlignment: CrossAxisAlignment.stretch, // Les enfants s'étirent horizontalement pour occuper toute la largeur disponible.
            children: [ // Liste des éléments enfants de la colonne.
              const SizedBox(height: 40), // Espace vertical de 40 pixels au-dessus du logo.
              Center( // Widget permettant de centrer son enfant horizontalement.
                child: Container( // Conteneur servant de fond décoratif au logo.
                  padding: const EdgeInsets.all(12), // Marge interne de 12 pixels autour de l'image.
                  decoration: BoxDecoration( // Définition des styles visuels du conteneur.
                    color: AppColors.accentBlue.withValues(alpha: 0.1), // Couleur de fond bleue avec une très faible opacité (10%).
                    borderRadius: BorderRadius.circular(24), // Arrondissement des angles du conteneur à 24 pixels.
                  ), // Parenthèse fermante de BoxDecoration.
                  child: ClipRRect( // Widget permettant de rogner les bords de son enfant (l'image).
                    borderRadius: BorderRadius.circular(16), // Rayon de courbure de rognage de 16 pixels.
                    child: Image.asset( // Affichage d'une image stockée en local dans les ressources du projet.
                      'assets/images/login_logo.png', // Chemin d'accès relatif vers l'image du logo de connexion.
                      width: 100, // Largeur fixe imposée à l'image (100 pixels).
                      height: 100, // Hauteur fixe imposée à l'image (100 pixels).
                      fit: BoxFit.cover, // Mode d'ajustement : l'image couvre entièrement son espace alloué, quitte à être recadrée.
                    ), // Parenthèse fermante de Image.asset.
                  ), // Parenthèse fermante de ClipRRect.
                ), // Parenthèse fermante de Container.
              ), // Parenthèse fermante de Center.
              const SizedBox(height: 30), // Espacement vertical de 30 pixels.
              Text( // Widget affichant le texte principal de bienvenue.
                "login.title".tr(), // Traduction du titre via la clé login.title.
                textAlign: TextAlign.center, // Centrage du texte horizontalement.
                style: GoogleFonts.plusJakartaSans( // Application de la police Plus Jakarta Sans au texte.
                  fontSize: 28, // Taille imposante de 28 pixels pour un titre.
                  fontWeight: FontWeight.w800, // Graisse importante (ExtraBold) pour marquer l'impact.
                  color: AppColors.mainText(context), // Couleur du texte adaptative selon le thème actif.
                  letterSpacing: -0.5, // Resserrement léger des lettres pour un rendu plus moderne.
                ), // Parenthèse fermante du style de texte.
              ), // Parenthèse fermante du widget Text du titre.
              const SizedBox(height: 8), // Petit espacement de 8 pixels sous le titre.
              Text( // Widget affichant le sous-titre de la page de connexion.
                "login.subtitle".tr(), // Traduction du sous-titre via la clé login.subtitle.
                textAlign: TextAlign.center, // Centrage du texte.
                style: TextStyle( // Style de base de Flutter pour ce texte.
                  fontSize: 15, // Taille intermédiaire de 15 pixels.
                  color: AppColors.mutedText(context), // Utilisation de la couleur atténuée pour un meilleur contraste hiérarchique.
                ), // Parenthèse fermante du style TextStyle.
              ), // Parenthèse fermante du widget Text du sous-titre.
              const SizedBox(height: 50), // Espacement de 50 pixels avant le premier champ de formulaire.
              _buildTextField( // Appel de la méthode personnalisée pour générer le champ e-mail.
                controller: _emailController, // Transmission du contrôleur lié au champ e-mail.
                label: "login.cinEmailLabel".tr(), // Traduction de l'étiquette (label) demandant le CIN ou l'E-mail.
                hint: "login.cinEmailHint".tr(), // Traduction du texte d'aide (placeholder) du champ e-mail.
                icon: Icons.person_outline_rounded, // Attribution de l'icône de profil en trait continu.
              ), // Parenthèse fermante de la création du champ e-mail.
              const SizedBox(height: 20), // Espacement de 20 pixels entre les deux champs.
              _buildTextField( // Appel de la méthode personnalisée pour générer le champ mot de passe.
                controller: _passwordController, // Transmission du contrôleur lié au champ mot de passe.
                label: "login.passwordLabel".tr(), // Traduction de l'étiquette du champ mot de passe.
                hint: "login.passwordHint".tr(), // Traduction du texte d'aide du champ mot de passe.
                icon: Icons.lock_outline_rounded, // Attribution de l'icône de cadenas stylisé.
                isPassword: true, // Paramètre booléen spécifiant qu'il s'agit d'un mot de passe (activation du masquage et bouton oeil).
              ), // Parenthèse fermante de la création du champ mot de passe.
              const SizedBox(height: 12), // Espacement de 12 pixels sous le mot de passe.
              Align( // Widget servant à aligner son enfant spécifique sur l'axe défini.
                alignment: Alignment.centerRight, // Alignement du lien sur la droite de l'écran.
                child: TextButton( // Bouton textuel sans bordure, cliquable.
                  onPressed: () { // Action lorsqu'on clique sur "Mot de passe oublié".
                    Navigator.push( // Navigation vers la nouvelle page en l'ajoutant à la pile
                      context, // Contexte
                      MaterialPageRoute(builder: (context) => const ForgotPasswordPage()), // Route vers ForgotPasswordPage
                    ); // Fin de l'appel à push
                  }, // Fin de la fonction onPressed
                  style: TextButton.styleFrom( // Configuration du style de ce bouton texte.
                    foregroundColor: AppColors.accentBlue, // La couleur du texte et de l'onde de clic est définie sur la couleur d'accentuation.
                    padding: EdgeInsets.zero, // Suppression des marges internes du bouton pour l'aligner parfaitement.
                  ), // Parenthèse fermante de TextButton.styleFrom.
                  child: Text( // Le texte affiché sur le bouton.
                    "login.forgotPassword".tr(), // Récupération et traduction de la chaîne de mot de passe oublié.
                    style: const TextStyle(fontWeight: FontWeight.w600), // Application d'un style semi-gras pour plus de visibilité.
                  ), // Parenthèse fermante de Text.
                ), // Parenthèse fermante du TextButton.
              ), // Parenthèse fermante du Align.
              const SizedBox(height: 30), // Espacement vertical de 30 pixels avant le bouton de soumission principal.
              AnimatedContainer( // Conteneur capable d'animer ses propriétés (ombre, taille) au fil du temps.
                duration: const Duration(milliseconds: 300), // L'animation de transition dure 300 millisecondes.
                height: 56, // Le bouton aura une hauteur imposée et fixe de 56 pixels.
                decoration: BoxDecoration( // Configuration des décorations de la boîte (bordures, ombres).
                  borderRadius: BorderRadius.circular(16), // Bordures arrondies à 16 pixels.
                  boxShadow: [ // Liste des ombres portées du conteneur.
                    BoxShadow( // Création d'une ombre.
                      color: AppColors.accentBlue.withValues(alpha: 0.3), // Ombre de la même couleur que le bouton, avec 30% d'opacité.
                      blurRadius: 15, // Rayon de flou de l'ombre de 15 pixels pour un effet diffus.
                      offset: const Offset(0, 5), // Décalage de l'ombre de 5 pixels vers le bas (axe Y).
                    ), // Parenthèse fermante du BoxShadow.
                  ] // Fermeture de la liste des ombres.
                ), // Parenthèse fermante du BoxDecoration.
                child: ElevatedButton( // Bouton surélevé principal pour déclencher l'action de connexion.
                  onPressed: _isLoading ? null : _handleLogin, // Si un chargement est en cours, le bouton est désactivé (null), sinon on appelle _handleLogin.
                  style: ElevatedButton.styleFrom( // Personnalisation visuelle du bouton ElevatedButton.
                    backgroundColor: AppColors.accentBlue, // Couleur d'arrière-plan du bouton définie sur la couleur primaire.
                    foregroundColor: Colors.white, // Couleur de premier plan (texte et icônes) définie sur blanc.
                    shape: RoundedRectangleBorder( // Redéfinition de la forme du bouton.
                      borderRadius: BorderRadius.circular(16), // Correspondance de l'arrondi (16px) avec le conteneur extérieur.
                    ), // Parenthèse fermante de RoundedRectangleBorder.
                    elevation: 0, // Suppression de l'élévation native (ombre propre de Flutter) puisqu'on gère l'ombre manuellement.
                  ), // Parenthèse fermante de styleFrom.
                  child: _isLoading // Expression ternaire pour vérifier si l'application est en phase de chargement.
                      ? const SizedBox( // Vrai : affichage d'une boîte aux dimensions strictes.
                          height: 24, // Hauteur de 24 pixels pour contenir le loader.
                          width: 24, // Largeur de 24 pixels.
                          child: CircularProgressIndicator( // Widget d'indication de progression tournante.
                            color: Colors.white, // Couleur blanche pour le cercle de chargement.
                            strokeWidth: 2.5, // Épaisseur du trait de chargement réduite à 2.5.
                          ), // Parenthèse fermante du CircularProgressIndicator.
                        ) // Parenthèse fermante du SizedBox.
                      : Text( // Faux : affichage du libellé textuel du bouton.
                          "login.signInButton".tr(), // Traduction du mot "Se connecter".
                          style: GoogleFonts.plusJakartaSans( // Typographie du bouton.
                            fontSize: 16, // Taille 16 pour la lisibilité.
                            fontWeight: FontWeight.bold, // Caractères en gras.
                            letterSpacing: 0.5, // Petit espacement des lettres pour aérer le mot.
                          ), // Parenthèse fermante de GoogleFonts.
                        ), // Parenthèse fermante de Text.
                ), // Parenthèse fermante du ElevatedButton.
              ), // Parenthèse fermante de AnimatedContainer.
              const SizedBox(height: 24), // Espacement entre le bouton normal et le diviseur
              Row( // Disposition horizontale pour le séparateur "Ou"
                children: [ // Liste des widgets enfants
                  Expanded(child: Divider(color: AppColors.borderColor(context), thickness: 1)), // Ligne gauche
                  Padding( // Marge pour le texte "Ou"
                    padding: const EdgeInsets.symmetric(horizontal: 16), // Marges latérales
                    child: Text("Ou", style: TextStyle(color: AppColors.mutedText(context), fontWeight: FontWeight.w500)), // Texte "Ou"
                  ), // Fin Padding
                  Expanded(child: Divider(color: AppColors.borderColor(context), thickness: 1)), // Ligne droite
                ], // Fin liste enfants Row
              ), // Fin Row
              const SizedBox(height: 24), // Espacement avant le bouton Google
              OutlinedButton.icon( // Bouton avec bordure et icône pour Google
                onPressed: _isLoading ? null : _handleGoogleSignIn, // Désactivé si chargement, sinon lance _handleGoogleSignIn
                icon: Image.asset('assets/images/google_logo.png', height: 24, width: 24, errorBuilder: (context, error, stackTrace) => const Icon(Icons.g_mobiledata, size: 30)), // Icône Google (image locale si existante, fallback icône)
                label: Text( // Texte du bouton
                  "Continuer avec Google", // Libellé
                  style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.mainText(context)), // Style de texte adapté
                ), // Fin Text
                style: OutlinedButton.styleFrom( // Style du bouton
                  padding: const EdgeInsets.symmetric(vertical: 16), // Hauteur interne
                  side: BorderSide(color: AppColors.borderColor(context), width: 1.5), // Bordure légère
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Bords arrondis
                ), // Fin OutlinedButton.styleFrom
              ), // Fin OutlinedButton.icon
              const SizedBox(height: 40), // Espacement vertical final de 40 pixels en bas de page.
            ], // Crochet fermant terminant la liste des enfants de la colonne.
          ), // Parenthèse fermante de la Column.
        ), // Parenthèse fermante du SingleChildScrollView.
      ), // Parenthèse fermante de SafeArea.
    ); // Parenthèse fermante et point-virgule de Scaffold.
  } // Accolade fermante de la méthode build de _LoginPageState.

  Widget _buildTextField({ // Déclaration d'une méthode auxiliaire réutilisable renvoyant un champ texte formatté.
    required TextEditingController controller, // Paramètre requis : le contrôleur de gestion d'état du texte.
    required String label, // Paramètre requis : le libellé affiché au-dessus du champ.
    required String hint, // Paramètre requis : le texte d'aide affiché dans le champ vide.
    required IconData icon, // Paramètre requis : l'icône d'illustration affichée à gauche.
    bool isPassword = false, // Paramètre optionnel : si vrai, il s'agit d'un mot de passe (défaut: faux).
  }) { // Accolade ouvrante du bloc _buildTextField.
    return Column( // Retourne une colonne alignant le label et le champ d'entrée.
      crossAxisAlignment: CrossAxisAlignment.start, // Alignement de tous les enfants de la colonne sur la gauche.
      children: [ // Liste des widgets enfants de la colonne.
        Text( // Widget affichant le label d'identification.
          label, // La chaîne de caractères du label reçue en argument.
          style: TextStyle( // Style appliqué au label.
            fontSize: 14, // Petite taille de 14 pixels.
            fontWeight: FontWeight.w600, // Poids semi-gras.
            color: AppColors.mainText(context), // Couleur normale de texte adaptative au thème.
          ), // Parenthèse fermante de TextStyle.
        ), // Parenthèse fermante de Text.
        const SizedBox(height: 8), // Espace de 8 pixels entre le label et le champ d'entrée.
        TextFormField( // Widget complexe gérant une entrée textuelle.
          controller: controller, // Rattachement du contrôleur pour la saisie et lecture des caractères.
          obscureText: isPassword ? _obscurePassword : false, // Masquage du texte activé uniquement si c'est un mot de passe et que _obscurePassword est vrai.
          style: TextStyle( // Style du texte saisi par l'utilisateur.
            color: AppColors.mainText(context), // Couleur de texte adaptée.
            fontWeight: FontWeight.w500, // Poids de police medium.
          ), // Parenthèse fermante de TextStyle.
          decoration: InputDecoration( // Définition de l'apparence complète du champ TextFormField.
            hintText: hint, // Renseignement du placeholder textuel (ex: mail@iset.tn).
            hintStyle: TextStyle( // Style du texte indicatif.
              color: AppColors.mutedText(context), // Utilisation de la couleur atténuée.
              fontSize: 14, // Taille 14, comme le label.
              fontWeight: FontWeight.normal, // Poids normal (non-gras).
            ), // Parenthèse fermante de TextStyle.
            filled: true, // Autorise le remplissage du fond avec une couleur unie.
            fillColor: AppColors.cardBg(context), // Remplissage avec la couleur de fond des cartes de l'application.
            prefixIcon: Icon( // Définition de l'icône à gauche (prefix).
              icon, // L'icône reçue en argument de la méthode.
              color: AppColors.mutedText(context), // Couleur de l'icône en teinte assourdie.
              size: 22, // Taille modérée de 22 pixels.
            ), // Parenthèse fermante de Icon.
            suffixIcon: isPassword // Condition : l'icône de droite n'apparaît que si c'est un mot de passe.
                ? IconButton( // Si oui, ajout d'un bouton cliquable (IconButton) pour basculer la visibilité.
                    icon: Icon( // Élément visuel du bouton.
                      _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, // Icône variant selon que le mdp est masqué ou visible.
                      color: AppColors.mutedText(context), // Couleur de l'icône d'œil.
                      size: 22, // Taille de 22 pixels.
                    ), // Parenthèse fermante de Icon.
                    onPressed: () { // Action déclenchée par l'appui sur l'œil.
                      setState(() { // Notification du changement d'état.
                        _obscurePassword = !_obscurePassword; // Inversion du flag booléen masquant/affichant le mot de passe.
                      }); // Parenthèse fermante de setState.
                    }, // Parenthèse fermante de la fonction onPressed.
                  ) // Parenthèse fermante de IconButton.
                : null, // Si ce n'est pas un mot de passe, aucun widget (null) n'est affiché à droite.
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16), // Espacement généreux interne au champ pour le texte.
            border: OutlineInputBorder( // Style de bordure par défaut, appliqué tout autour.
              borderRadius: BorderRadius.circular(16), // Rayon de bordure doux de 16 pixels.
              borderSide: BorderSide( // Style du trait de la bordure.
                color: AppColors.borderColor(context), // Couleur de bordure standard du thème.
                width: 1, // Épaisseur de 1 pixel.
              ), // Parenthèse fermante de BorderSide.
            ), // Parenthèse fermante de OutlineInputBorder.
            enabledBorder: OutlineInputBorder( // Style de la bordure quand le champ est activé mais pas encore cliqué.
              borderRadius: BorderRadius.circular(16), // Identique au rayon par défaut.
              borderSide: BorderSide( // Trait de bordure.
                color: AppColors.borderColor(context), // Couleur de bordure non focus.
                width: 1, // Épaisseur de 1 pixel.
              ), // Parenthèse fermante de BorderSide.
            ), // Parenthèse fermante de OutlineInputBorder.
            focusedBorder: OutlineInputBorder( // Style de la bordure quand l'utilisateur clique et tape dans le champ.
              borderRadius: BorderRadius.circular(16), // Maintien du rayon à 16 pixels.
              borderSide: const BorderSide( // Mise en valeur du trait.
                color: AppColors.accentBlue, // Utilisation de la couleur primaire pour signifier le focus.
                width: 2, // Augmentation de l'épaisseur à 2 pixels pour un contraste plus fort.
              ), // Parenthèse fermante de BorderSide.
            ), // Parenthèse fermante de OutlineInputBorder.
          ), // Parenthèse fermante de InputDecoration.
        ), // Parenthèse fermante de TextFormField.
      ], // Crochet fermant terminant la liste des enfants de la colonne du TextField.
    ); // Parenthèse fermante de Column et fin de la méthode _buildTextField.
  } // Accolade fermante englobant _buildTextField.
} // Accolade fermante marquant la fin de la classe _LoginPageState.
