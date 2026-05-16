import 'package:flutter/material.dart'; // Importation du framework matériel Flutter pour créer l'interface graphique.
import 'dart:convert'; // Importation de la bibliothèque de conversion de données (notamment pour décoder l'image base64 du QR code).
import 'package:easy_localization/easy_localization.dart'; // Importation de easy_localization pour la traduction des textes.
import 'package:shared_preferences/shared_preferences.dart'; // Importation du package pour lire et écrire des données locales (préférences utilisateur).
import '../../../core/theme/app_colors.dart'; // Importation des couleurs de l'application pour styliser les éléments.
import '../../../core/services/api_service.dart'; // Importation des services réseau pour interagir avec l'API (ex: génération et validation 2FA).
import 'change_password_page.dart'; // Importation de la page dédiée au changement de mot de passe.


/// Fonction utilitaire pour construire la mise en page standardisée des sous-pages de paramètres.
/// Elle englobe les widgets enfants [children] dans une [ListView] à l'intérieur d'un [Scaffold].
Widget _buildSettingsSubPage(BuildContext context, String title, List<Widget> children) { // Déclaration de la fonction créant l'ossature d'une sous-page.
  return Scaffold( // Retourne un Scaffold (échafaudage de base d'un écran Flutter).
    appBar: AppBar( // Définition de la barre d'application en haut de l'écran.
      title: Text(title, style: TextStyle(color: AppColors.headerText(context), fontWeight: FontWeight.bold)), // Titre de la page, stylisé en gras avec la couleur d'en-tête dynamique.
      centerTitle: true, // Centrage du titre dans la barre.
      elevation: 0, // Suppression de l'ombre portée sous la barre.
      iconTheme: IconThemeData(color: AppColors.headerText(context)), // Thème des icônes de la barre (ex: flèche de retour) basé sur le mode sombre/clair.
    ), // Parenthèse fermante de l'AppBar.
    body: ListView( // Corps de la page constitué d'une liste défilable.
      padding: const EdgeInsets.all(20), // Marge interne de 20 pixels tout autour du contenu.
      children: children, // Liste des widgets enfants passés en paramètres.
    ), // Parenthèse fermante du ListView.
  ); // Parenthèse fermante du Scaffold.
} // Accolade fermante de la fonction _buildSettingsSubPage.

/// Fonction utilitaire pour construire une ligne standard affichant un libellé et sa valeur correspondante.
/// Utilisée principalement pour afficher des informations utilisateur en lecture seule.
Widget _buildInfoRow(BuildContext context, String label, String value) { // Déclaration de la fonction dessinant une ligne d'information texte.
  return Padding( // Ajout d'espacement autour de la ligne.
    padding: const EdgeInsets.symmetric(vertical: 12), // Marge verticale de 12 pixels au-dessus et en dessous.
    child: Row( // Agencement horizontal des éléments.
      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Espacement maximum entre l'étiquette à gauche et la valeur à droite.
      children: [ // Liste des éléments de la ligne.
        Text(label, style: TextStyle(color: AppColors.mutedText(context), fontSize: 16)), // Texte de l'étiquette affiché en gris (couleur assourdie), taille 16.
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.mainText(context))), // Texte de la valeur affiché en gras avec la couleur principale du texte.
      ], // Crochet fermant des éléments de la Row.
    ), // Parenthèse fermante du widget Row.
  ); // Parenthèse fermante du widget Padding.
} // Accolade fermante de la fonction _buildInfoRow.

/// Une page affichant les informations personnelles de l'utilisateur telles que son nom, e-mail, téléphone et CIN.
class PersonalInfoPage extends StatefulWidget { // Déclaration de la page des informations personnelles avec état.
  const PersonalInfoPage({super.key}); // Constructeur constant transmettant la clé.

  @override // Annotation de redéfinition.
  State<PersonalInfoPage> createState() => _PersonalInfoPageState(); // Création de l'état lié à cette page.
} // Accolade fermante de PersonalInfoPage.

class _PersonalInfoPageState extends State<PersonalInfoPage> { // État privé pour la page d'informations personnelles.
  String _name = "..."; // Initialisation du nom avec un indicateur de chargement.
  String _email = "..."; // Initialisation de l'email avec un indicateur de chargement.
  String _phone = "..."; // Initialisation du téléphone avec un indicateur de chargement.
  String _cin = "..."; // Initialisation du CIN (carte d'identité) avec un indicateur de chargement.

  @override // Annotation de redéfinition de la méthode d'initialisation.
  void initState() { // Méthode appelée une seule fois à la création de la page.
    super.initState(); // Appel de l'initialisation du parent.
    _loadData(); // Lancement du chargement asynchrone des données utilisateur.
  } // Accolade fermante de initState.

  Future<void> _loadData() async { // Méthode asynchrone pour lire les préférences enregistrées.
    final prefs = await SharedPreferences.getInstance(); // Récupération de l'instance des préférences partagées.
    if (!mounted) return; // Sécurité : arrêt si la page n'est plus à l'écran.
    setState(() { // Demande de rafraîchissement de l'interface avec les nouvelles données.
      _name  = prefs.getString('user_name')       ?? "common.notDefined".tr(); // Lecture du nom, ou texte "Non défini" par défaut si manquant.
      _email = prefs.getString('user_email')       ?? "common.notDefined".tr(); // Lecture de l'email, avec fallback.
      _phone = prefs.getString('user_telephone')   ?? "common.notDefined".tr(); // Lecture du numéro de téléphone, avec fallback.
      _cin   = prefs.getString('user_cin')         ?? "common.notDefined".tr(); // Lecture de la carte d'identité, avec fallback.
    }); // Parenthèse fermante du setState.
  } // Accolade fermante de _loadData.

  @override // Annotation de redéfinition pour la méthode build.
  Widget build(BuildContext context) { // Construit l'interface graphique de la page.
    return _buildSettingsSubPage(context, "personal.title".tr(), [ // Utilisation de la fonction utilitaire pour générer la page complète, avec titre traduit.
      _buildInfoRow(context, "personal.fullName".tr(), _name), // Ligne pour le nom complet traduit.
      _buildInfoRow(context, "personal.email".tr(), _email), // Ligne pour l'adresse e-mail traduite.
      _buildInfoRow(context, "personal.phone".tr(), _phone), // Ligne pour le numéro de téléphone traduit.
      _buildInfoRow(context, "personal.cin".tr(), _cin), // Ligne pour la carte d'identité traduite.
    ]); // Parenthèse fermante de l'appel à _buildSettingsSubPage.
  } // Accolade fermante de build.
} // Accolade fermante de l'état _PersonalInfoPageState.

/// Une page affichant les détails académiques de l'utilisateur incluant le niveau, département, spécialité et classe.
class AcademicPathPage extends StatefulWidget { // Déclaration de la page du parcours académique (avec état).
  const AcademicPathPage({super.key}); // Constructeur constant.

  @override // Surcharge de la méthode parente.
  State<AcademicPathPage> createState() => _AcademicPathPageState(); // Création de l'objet d'état.
} // Accolade fermante de AcademicPathPage.

class _AcademicPathPageState extends State<AcademicPathPage> { // Classe d'état privée de la page académique.
  String _niveau = "..."; // Initialisation du niveau d'études.
  String _department = "..."; // Initialisation du département d'études.
  String _specialite = "..."; // Initialisation de la spécialité étudiée.
  String _classe = "..."; // Initialisation du nom de la classe.

  @override // Surcharge de initState.
  void initState() { // Initialisation du cycle de vie du widget.
    super.initState(); // Appel parent.
    _loadData(); // Déclenchement de la récupération des données.
  } // Accolade fermante de initState.

  Future<void> _loadData() async { // Fonction asynchrone de chargement des informations académiques.
    final prefs = await SharedPreferences.getInstance(); // Accès aux préférences locales.
    if (!mounted) return; // Arrêt si le widget est démonté de l'arbre.
    setState(() { // Modification d'état pour re-dessiner.
      _niveau     = prefs.getString('user_niveau')     ?? "common.notDefined".tr(); // Lecture du niveau ou valeur par défaut.
      _department = prefs.getString('user_department') ?? "common.notDefined".tr(); // Lecture du département ou valeur par défaut.
      _specialite = prefs.getString('user_specialite') ?? "common.notDefined".tr(); // Lecture de la spécialité ou valeur par défaut.
      _classe     = prefs.getString('user_classe')     ?? "common.notDefined".tr(); // Lecture de la classe ou valeur par défaut.
    }); // Parenthèse fermante de setState.
  } // Accolade fermante de _loadData.

  @override // Surcharge de build.
  Widget build(BuildContext context) { // Rendu de la page.
    return _buildSettingsSubPage(context, "academic.title".tr(), [ // Création de l'écran avec la méthode utilitaire standardisée.
       _buildInfoRow(context, "academic.level".tr(), _niveau), // Ligne d'affichage du niveau traduite.
       _buildInfoRow(context, "academic.department".tr(), _department), // Ligne d'affichage du département traduite.
       _buildInfoRow(context, "academic.specialty".tr(), _specialite), // Ligne d'affichage de la spécialité traduite.
       _buildInfoRow(context, "academic.class".tr(), _classe), // Ligne d'affichage de la classe traduite.
    ]); // Parenthèse fermante de _buildSettingsSubPage.
  } // Accolade fermante de build.
} // Accolade fermante de _AcademicPathPageState.

/// Une page permettant à l'utilisateur de configurer ses préférences de notifications (Push et Email).
class NotificationsSettingsPage extends StatefulWidget { // Déclaration de la page des paramètres de notifications.
  const NotificationsSettingsPage({super.key}); // Constructeur.
  @override // Surcharge.
  State<NotificationsSettingsPage> createState() => _NotificationsSettingsPageState(); // Génération de l'état.
} // Accolade fermante.

class _NotificationsSettingsPageState extends State<NotificationsSettingsPage> { // Classe d'état privée pour les paramètres de notification.
  bool push = true; // État initial des notifications push (activé par défaut).
  bool email = false; // État initial des notifications e-mail (désactivé par défaut).
  bool _isLoading = true; // Indicateur de chargement réseau.

  @override // Surcharge
  void initState() { // Initialisation
    super.initState(); // Appel parent
    _loadSettings(); // Chargement des paramètres depuis l'API
  } // Fin initState

  Future<void> _loadSettings() async { // Fonction asynchrone pour lire les préférences enregistrées en DB
    final prefs = await SharedPreferences.getInstance(); // Accès aux préférences
    final userId = prefs.getString('user_id'); // ID de l'utilisateur
    if (userId != null && userId.isNotEmpty) { // Si connecté
      final data = await ApiService.getNotificationSettings(userId); // Appel API
      if (mounted && data['success'] == true) { // Si données reçues
        setState(() { // Mise à jour de l'interface
          push = data['data']['push_notifications'] ?? true; // Lecture de push
          email = data['data']['email_notifications'] ?? false; // Lecture d'email
          _isLoading = false; // Fin chargement
        }); // Fin setState
      } else if (mounted) { // En cas d'erreur
        setState(() => _isLoading = false); // Fin chargement sans changer
      } // Fin condition
    } else if (mounted) { // Pas d'ID
      setState(() => _isLoading = false); // Fin chargement
    } // Fin condition
  } // Fin _loadSettings

  Future<void> _updateSettings(bool newPush, bool newEmail) async { // Mise à jour réseau
    setState(() { push = newPush; email = newEmail; }); // Mise à jour locale immédiate pour la réactivité
    final prefs = await SharedPreferences.getInstance(); // Préférences
    final userId = prefs.getString('user_id'); // Lecture ID
    if (userId != null && userId.isNotEmpty) { // Si valide
      await ApiService.updateNotificationSettings(userId, push, email); // Enregistrement en base de données
    } // Fin condition
  } // Fin _updateSettings

  @override // Surcharge de build.
  Widget build(BuildContext context) { // Construction de l'interface.
    return Scaffold( // Utilisation d'un Scaffold direct sans passer par l'utilitaire car l'implémentation est simple.
      appBar: AppBar( // En-tête de la page.
        title: Text("settings.notifications".tr(), style: TextStyle(color: AppColors.headerText(context), fontWeight: FontWeight.bold)), // Titre traduit des notifications.
        centerTitle: true, // Centrage.
        elevation: 0, // Aucune ombre de barre.
        iconTheme: IconThemeData(color: AppColors.headerText(context)), // Thème de l'icône de retour.
      ), // Fin de l'AppBar.
      body: _isLoading // Si en cours de chargement
          ? const Center(child: CircularProgressIndicator()) // Spinner au centre
          : ListView( // Corps avec défilement vertical.
              padding: const EdgeInsets.all(20), // Marges internes généreuses.
              children: [ // Liste des éléments bascules.
                SwitchListTile(title: Text("settings.push".tr()), value: push, onChanged: (v) => _updateSettings(v, email), activeColor: AppColors.accentBlue), // Ligne avec commutateur pour Push, changeant l'état et sauvegardant.
                SwitchListTile(title: Text("settings.email".tr()), value: email, onChanged: (v) => _updateSettings(push, v), activeColor: AppColors.accentBlue), // Ligne avec commutateur pour Email, changeant l'état et sauvegardant.
              ], // Fin de la liste.
            ) // Fin du corps.
    ); // Fin de Scaffold.
  } // Fin de build.
} // Fin de l'état.

/// Une page où l'utilisateur peut sélectionner sa langue préférée pour l'interface de l'application.
class LanguageSettingsPage extends StatelessWidget { // Déclaration d'un widget sans état pour la sélection de la langue.
  const LanguageSettingsPage({super.key}); // Constructeur.
  @override // Surcharge de build.
  Widget build(BuildContext context) { // Fonction de construction.
    String currentLocale = context.locale.languageCode; // Récupération du code langue actuel de l'application (ex: 'fr', 'en', 'ar').
    return _buildSettingsSubPage(context, "settings.language".tr(), [ // Appel à la structure globale pour afficher la sélection.
       ListTile( // Élément de liste pour le choix "Français".
         title: Text("settings.fr".tr()), // Titre affichant "Français" (traduit).
         trailing: currentLocale == 'fr' ? const Icon(Icons.check, color: AppColors.accentBlue) : null, // Si c'est la langue actuelle, affiche une encoche bleue à droite, sinon rien.
         onTap: () { // Action effectuée lors du clic.
           context.setLocale(const Locale('fr')); // Changement dynamique de la langue de l'application via easy_localization.
           Navigator.pop(context); // Retour à la page précédente après le choix.
         } // Fin du bloc onTap.
       ), // Fin du ListTile pour le français.
       ListTile( // Élément de liste pour le choix "Anglais".
         title: Text("settings.en".tr()), // Titre de la langue.
         trailing: currentLocale == 'en' ? const Icon(Icons.check, color: AppColors.accentBlue) : null, // Encoche si sélectionné.
         onTap: () { // Action de clic.
           context.setLocale(const Locale('en')); // Passage de l'application en anglais.
           Navigator.pop(context); // Fermeture de la page.
         } // Fin du bloc onTap.
       ), // Fin du ListTile anglais.
       ListTile( // Élément de liste pour le choix "Arabe".
         title: Text("settings.ar".tr()), // Titre de la langue.
         trailing: currentLocale == 'ar' ? const Icon(Icons.check, color: AppColors.accentBlue) : null, // Encoche si actif.
         onTap: () { // Événement de clic.
           context.setLocale(const Locale('ar')); // Passage au dialecte/langue arabe.
           Navigator.pop(context); // Retour arrière.
         } // Fin du bloc onTap.
       ), // Fin du ListTile arabe.
    ]); // Parenthèse fermante de la création de la sous-page.
  } // Accolade fermante de la méthode build.
} // Accolade fermante de la classe LanguageSettingsPage.

class SecuritySettingsPage extends StatefulWidget { // Déclaration de la page des paramètres de sécurité (ex: changement mot de passe, 2FA).
  const SecuritySettingsPage({super.key}); // Constructeur.

  @override // Surcharge standard.
  State<SecuritySettingsPage> createState() => _SecuritySettingsPageState(); // Création de son état.
} // Accolade fermante.

class _SecuritySettingsPageState extends State<SecuritySettingsPage> { // Classe d'état pour gérer la sécurité.
  bool _is2faEnabled = false; // Booléen indiquant si l'authentification à deux facteurs est activée pour l'utilisateur.

  @override // Surcharge du cycle de vie initial.
  void initState() { // Initialisation du widget de sécurité.
    super.initState(); // Appel parent.
    _check2faStatus(); // Appel initial pour vérifier si la 2FA est déjà activée.
  } // Fin de initState.

  Future<void> _check2faStatus() async { // Méthode fictive de vérification d'état 2FA.
    // Dans une application réelle, nous irions chercher cela depuis l'endpoint de profil utilisateur
    // Pour ce MVP, supposons que si la génération déclenche une erreur "déjà actif", c'est qu'il est activé.
    // En effet, nous pouvons simplement nous reposer sur l'API de génération renvoyant le message approprié.
  } // Fin de la méthode factice.

  Future<void> _setup2FA() async { // Déclaration de la fonction gérant le flux complexe d'activation de la 2FA.
    showDialog( // Affiche une boîte de dialogue de type "Chargement".
      context: context, // Ancrage visuel.
      barrierDismissible: false, // Empêche la fermeture par un clic à l'extérieur.
      builder: (context) => const Center(child: CircularProgressIndicator()), // Affiche un simple indicateur circulaire au centre.
    ); // Fin de l'appel showDialog de chargement.

    final result = await ApiService.generate2FA(); // Requête asynchrone pour demander la création du code secret 2FA au serveur.
    if (!mounted) return; // Sécurité contre les erreurs si l'écran est fermé pendant la requête.
    Navigator.pop(context); // Fermeture du pop-up de chargement après la réponse réseau.

    if (!result['success']) { // Si la requête API a échoué (par exemple: la 2FA est déjà activée).
      // Peut-être déjà activé.
      ScaffoldMessenger.of(context).showSnackBar( // Affiche une bannière d'information temporaire (SnackBar).
        SnackBar(content: Text(result['message'])), // Insère le message renvoyé par le serveur.
      ); // Fin de l'affichage du message d'erreur.
      if (result['message'].toString().contains("twofa.alreadyEnabled".tr())) { // Test basique pour voir si l'erreur signifie "déjà activé".
        setState(() => _is2faEnabled = true); // Mise à jour de l'état interne pour refléter cette activation existante.
      } // Fin de la condition interne.
      return; // Arrêt anticipé du flux de configuration.
    } // Fin de la vérification d'échec de la requête.

    final String qrBase64 = result['qr_code'].toString().split(',')[1]; // Récupération et nettoyage de la chaîne Base64 du QR code renvoyé.
    final TextEditingController tokenController = TextEditingController(); // Création d'un contrôleur pour le champ de texte où on tape le code 2FA.
    bool isVerifying = false; // Booléen pour empêcher le spam du bouton pendant la vérification du code.

    showDialog( // Affichage d'une nouvelle fenêtre modale pour scanner le QR code et entrer le jeton.
      context: context, // Contexte.
      barrierDismissible: false, // Empêche la fermeture accidentelle.
      builder: (context) => StatefulBuilder( // Utilisation d'un StatefulBuilder pour pouvoir modifier l'état à l'intérieur de la boîte de dialogue (comme le bouton de validation).
        builder: (context, setDialogState) { // Fonction constructrice recevant une fonction setDialogState locale.
          return AlertDialog( // Retourne une boîte de dialogue d'alerte classique.
            backgroundColor: AppColors.surfaceBg(context), // Fond de l'alerte ajusté au thème.
            title: Text("twofa.setup".tr(), style: TextStyle(color: AppColors.mainText(context), fontSize: 18, fontWeight: FontWeight.bold)), // Titre de configuration 2FA.
            content: Column( // Corps de l'alerte structuré en colonne.
              mainAxisSize: MainAxisSize.min, // La colonne prend le minimum d'espace vertical nécessaire.
              children: [ // Liste des éléments enfants de l'alerte.
                Text("twofa.setupInstruction".tr(), style: TextStyle(color: AppColors.mutedText(context), fontSize: 13)), // Texte d'instructions invitant à utiliser Google Authenticator.
                const SizedBox(height: 16), // Espacement vertical.
                Container( // Conteneur pour afficher le QR code.
                  color: Colors.white, // Fond blanc forcé car le QR code est noir, pour garantir le contraste de scan.
                  padding: const EdgeInsets.all(8), // Petite bordure blanche intérieure pour aérer l'image.
                  child: Image.memory( // Widget affichant une image depuis un tampon mémoire (Base64).
                    base64Decode(qrBase64), // Décodage de la chaîne texte en bytes binaires réels d'image.
                    height: 200, width: 200, // Forçage de la taille de l'image QR code à 200x200 pixels.
                  ), // Fin du widget image.
                ), // Fin du conteneur du QR code.
                const SizedBox(height: 16), // Espacement.
                TextField( // Champ de texte pour saisir le code à 6 chiffres.
                  controller: tokenController, // Association du contrôleur.
                  keyboardType: TextInputType.number, // Ouverture du clavier numérique (numpad).
                  maxLength: 6, // Limitation stricte de l'entrée à 6 caractères.
                  textAlign: TextAlign.center, // Centrage visuel du texte tapé.
                  style: TextStyle(color: AppColors.mainText(context), letterSpacing: 5, fontSize: 20, fontWeight: FontWeight.bold), // Style spécifique : gros chiffres bien espacés (lettre spacing).
                  decoration: InputDecoration(hintText: "000000", counterText: ""), // Indice visuel de zéros, et masquage du compteur de caractères "/6" en bas à droite.
                ), // Fin du champ texte 2FA.
              ], // Fin des enfants de la colonne.
            ), // Fin du Column.
            actions: [ // Liste des boutons de décision en bas de la boîte.
              TextButton(onPressed: isVerifying ? null : () => Navigator.pop(context), child: Text("common.cancel".tr())), // Bouton Annuler fermant la dialogue, désactivé si vérification en cours.
              ElevatedButton( // Bouton principal de validation avec fond.
                onPressed: isVerifying ? null : () async { // Exécution asynchrone lors de la validation, bloquée si déjà en train de vérifier.
                  if (tokenController.text.length != 6) return; // Ignore l'appui si l'utilisateur n'a pas rentré 6 chiffres.
                  setDialogState(() => isVerifying = true); // Indique à l'état de la dialogue de lancer l'indicateur de chargement.
                  final verifyResult = await ApiService.enable2FA(tokenController.text); // Envoi réseau du jeton saisi pour vérifier et activer définitivement la 2FA sur l'API.
                  setDialogState(() => isVerifying = false); // Fin de la phase de validation, arrêt de l'indicateur.

                  if (verifyResult['success']) { // Si le serveur répond que le jeton est valide et la 2FA est activée.
                    Navigator.pop(context); // Fermeture du pop-up de scan QR.
                    setState(() => _is2faEnabled = true); // Mise à jour de l'état du widget parent pour cocher visuellement l'option.
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("twofa.activatedSuccess".tr()))); // Message de succès à l'utilisateur.
                  } else { // Si l'activation serveur échoue (code invalide ou expiré).
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(verifyResult['message']))); // Affiche le message d'erreur du serveur.
                  } // Fin des alternatives réseau.
                }, // Fin du callback d'action du bouton.
                child: isVerifying ? const CircularProgressIndicator() : Text("common.verifyActivate".tr()), // Affiche un loader si on vérifie, sinon affiche le texte "Vérifier et activer".
              ) // Fin du ElevatedButton.
            ], // Fin de la liste d'actions de l'AlertDialog.
          ); // Fin de l'instruction retournant l'AlertDialog.
        } // Fin de la méthode builder de StatefulBuilder.
      ), // Fin de StatefulBuilder.
    ); // Fin de l'affichage de la fenêtre modale showDialog.
  } // Fin de la méthode _setup2FA.

  @override // Surcharge du constructeur d'interface de la page.
  Widget build(BuildContext context) { // Rend la structure finale de la page de sécurité.
      return _buildSettingsSubPage(context, "settings.security".tr(), [ // Utilisation de l'architecture commune de paramètres avec son titre.
        ListTile( // Ligne pour changer le mot de passe.
          title: Text("settings.changePass".tr()), // Titre pour changer de mot de passe.
          leading: const Icon(Icons.lock_reset), // Icône représentant la réinitialisation d'un verrou.
          onTap: () { // Action effectuée lors du clic.
            Navigator.push( // Demande d'empiler une nouvelle page sur la navigation.
              context, // Contexte système.
              MaterialPageRoute(builder: (context) => const ChangePasswordPage()), // Route vers la page du formulaire de mot de passe.
            ); // Fin de la directive de navigation.
          } // Fin du bloc d'action onTap.
        ), // Fin du widget ListTile mot de passe.
        ListTile( // Ligne pour configurer ou afficher le statut de l'authentification forte 2FA.
          title: Text("Google Authenticator (2FA)"), // Titre descriptif de l'action.
          leading: const Icon(Icons.security), // Icône de bouclier de sécurité.
          trailing: Text(_is2faEnabled ? "common.enabled".tr() : "settings.disabled".tr(), style: TextStyle(color: _is2faEnabled ? Colors.green : AppColors.mutedText(context), fontWeight: FontWeight.bold)), // Texte situé à l'extrémité droite (Activé en vert, ou Désactivé en gris).
          onTap: _is2faEnabled ? null : _setup2FA // Si déjà activé, on empêche le clic (null), sinon on lance le processus d'installation.
        ), // Fin de la tuile 2FA.
      ]); // Fermeture de la liste des options et de l'appel global à la structure des pages.
  } // Fin de build.
} // Fin de la classe d'état _SecuritySettingsPageState.

/// Une page contenant les ressources et options pour l'aide et le support aux utilisateurs (FAQ, contact, signaler des problèmes).
class HelpSupportPage extends StatelessWidget { // Déclaration simple de la page de support sans état.
  const HelpSupportPage({super.key}); // Constructeur standard.
  @override // Surcharge méthode d'affichage.
  Widget build(BuildContext context) { // Fonction construisant le rendu.
    return _buildSettingsSubPage(context, "settings.help".tr(), [ // Création encapsulée de la page.
       ListTile(title: Text("settings.faq".tr()), leading: const Icon(Icons.question_answer), onTap: (){}), // Tuile cliquable vers la FAQ (fonction non définie pour l'instant).
       ListTile(title: Text("settings.contactAdmin".tr()), leading: const Icon(Icons.email), onTap: (){}), // Tuile pour le contact d'assistance par email (fonction vide).
       ListTile(title: Text("settings.reportBug".tr()), leading: const Icon(Icons.bug_report), onTap: (){}), // Tuile pour remonter un rapport de bug au système de ticketing.
    ]); // Fin de l'assemblage de la liste de support.
  } // Fin du build.
} // Fin de la classe HelpSupportPage.
