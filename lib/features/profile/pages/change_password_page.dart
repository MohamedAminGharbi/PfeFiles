import 'package:flutter/material.dart'; // Importation du framework matériel Flutter pour créer l'interface graphique.
import 'package:easy_localization/easy_localization.dart'; // Importation d'easy_localization pour la traduction des textes.
import 'package:shared_preferences/shared_preferences.dart'; // Importation du package pour lire et écrire des données locales (ex: user_id).
import '../../../core/theme/app_colors.dart'; // Importation des couleurs de l'application pour styliser les éléments.
import '../../../core/services/api_service.dart'; // Importation des services réseau pour interagir avec l'API (changement de mot de passe).

class ChangePasswordPage extends StatefulWidget { // Déclaration de la page de changement de mot de passe (avec état).
  const ChangePasswordPage({super.key}); // Constructeur constant.

  @override // Surcharge standard.
  State<ChangePasswordPage> createState() => _ChangePasswordPageState(); // Création de son état interne.
} // Fin de ChangePasswordPage.

class _ChangePasswordPageState extends State<ChangePasswordPage> { // Classe gérant l'état de la page.
  final _formKey = GlobalKey<FormState>(); // Clé globale pour identifier et valider le formulaire.
  final _oldPasswordController = TextEditingController(); // Contrôleur pour le champ de l'ancien mot de passe.
  final _newPasswordController = TextEditingController(); // Contrôleur pour le champ du nouveau mot de passe.
  final _confirmPasswordController = TextEditingController(); // Contrôleur pour le champ de confirmation.
  bool _isLoading = false; // Booléen pour activer ou désactiver l'état de chargement lors de la requête API.
  bool _obscureOld = true; // Booléen pour masquer ou afficher l'ancien mot de passe.
  bool _obscureNew = true; // Booléen pour masquer ou afficher le nouveau mot de passe.
  bool _obscureConfirm = true; // Booléen pour masquer ou afficher la confirmation.

  @override // Surcharge de la méthode de destruction.
  void dispose() { // Libération des ressources allouées à ce widget.
    _oldPasswordController.dispose(); // Destruction du contrôleur de l'ancien mot de passe.
    _newPasswordController.dispose(); // Destruction du contrôleur du nouveau mot de passe.
    _confirmPasswordController.dispose(); // Destruction du contrôleur de confirmation.
    super.dispose(); // Appel parent.
  } // Fin de dispose.

  Future<void> _changePassword() async { // Fonction asynchrone pour soumettre le changement de mot de passe.
    if (!_formKey.currentState!.validate()) return; // Vérifie que tous les champs respectent leurs règles (ex: longueur, correspondance). Stoppe si invalide.

    setState(() => _isLoading = true); // Affiche le cercle de chargement.

    try { // Début du bloc sécurisé d'appel réseau.
      final prefs = await SharedPreferences.getInstance(); // Accès aux préférences locales de l'utilisateur.
      final userId = prefs.getString('user_id'); // Récupération de l'ID utilisateur stocké lors de la connexion.

      if (userId == null) { // Si l'ID est introuvable (session corrompue).
        if (mounted) { // Vérifie que la page est toujours affichée.
          ScaffoldMessenger.of(context).showSnackBar( // Affiche une erreur.
            const SnackBar(content: Text('Erreur: Utilisateur non identifié')), // Texte de l'erreur en français forcé.
          ); // Fin de la SnackBar.
        } // Fin if mounted.
        return; // Arrêt du processus.
      } // Fin if userId null.

      final result = await ApiService.changePassword( // Appel de la méthode API pour envoyer les données au backend.
        userId, // Transmission de l'ID.
        _oldPasswordController.text, // Transmission de l'ancien mot de passe.
        _newPasswordController.text, // Transmission du nouveau mot de passe.
      ); // Fin de l'appel API.

      if (mounted) { // Vérification de sécurité de contexte.
        if (result['success']) { // Si le serveur répond avec succès.
          ScaffoldMessenger.of(context).showSnackBar( // Affiche un message de succès.
            SnackBar( // Création de la barre de notification.
              content: Text(result['message'] ?? 'Mot de passe mis à jour'), // Affiche le message du serveur ou un texte par défaut.
              backgroundColor: Colors.green, // Fond vert pour symboliser le succès.
            ), // Fin SnackBar.
          ); // Fin affichage SnackBar.
          Navigator.pop(context); // Retour à la page précédente (les paramètres de sécurité).
        } else { // Si l'API retourne une erreur fonctionnelle (ex: ancien mot de passe faux).
          ScaffoldMessenger.of(context).showSnackBar( // Affiche un message d'erreur rouge.
            SnackBar( // Barre de notification.
              content: Text(result['message'] ?? 'Erreur lors de la mise à jour'), // Message d'erreur renvoyé par l'API.
              backgroundColor: Colors.red, // Fond rouge pour alerter.
            ), // Fin SnackBar.
          ); // Fin affichage SnackBar.
        } // Fin du else succès.
      } // Fin if mounted.
    } catch (e) { // Capture les erreurs inattendues (ex: pas de connexion internet).
      if (mounted) { // Sécurité.
        ScaffoldMessenger.of(context).showSnackBar( // Message d'erreur générique.
          const SnackBar(content: Text('Une erreur est survenue')), // Texte générique.
        ); // Fin SnackBar.
      } // Fin if mounted.
    } finally { // Bloc exécuté dans tous les cas à la fin.
      if (mounted) setState(() => _isLoading = false); // Désactive le loader.
    } // Fin du bloc finally.
  } // Fin de la méthode _changePassword.

  @override // Surcharge standard.
  Widget build(BuildContext context) { // Construction de l'interface utilisateur.
    final isDark = Theme.of(context).brightness == Brightness.dark; // Variable déterminant si le thème sombre est actif.

    return Scaffold( // Structure de base de l'écran.
      backgroundColor: AppColors.scaffoldBg(context), // Fond dynamique selon le thème.
      appBar: AppBar( // En-tête.
        title: Text( // Titre.
          "settings.changePass".tr(), // Traduction du titre.
          style: TextStyle( // Style.
            color: AppColors.headerText(context), // Couleur de texte adaptée.
            fontWeight: FontWeight.bold, // Texte en gras.
          ), // Fin du TextStyle.
        ), // Fin du Text.
        centerTitle: true, // Titre centré.
        backgroundColor: Colors.transparent, // Fond transparent.
        elevation: 0, // Aucune ombre.
        iconTheme: IconThemeData(color: AppColors.headerText(context)), // Flèche de retour colorée.
      ), // Fin de l'AppBar.
      body: SingleChildScrollView( // Permet au contenu de défiler si l'écran est petit (notamment avec le clavier ouvert).
        padding: const EdgeInsets.all(24.0), // Marge large de 24 pixels.
        child: Form( // Début du formulaire.
          key: _formKey, // Assignation de la clé globale.
          child: Column( // Empilement vertical.
            crossAxisAlignment: CrossAxisAlignment.stretch, // Étire les champs texte et le bouton pour prendre toute la largeur.
            children: [ // Liste des éléments du formulaire.
              _buildLargeIcon(context), // Icône décorative en haut.
              const SizedBox(height: 32), // Espace vertical de 32px.
              _buildPasswordField( // Construit le premier champ de mot de passe.
                controller: _oldPasswordController, // Associe son contrôleur.
                label: "settings.oldPass".tr(), // Titre traduit.
                obscure: _obscureOld, // État de visibilité.
                onToggle: () => setState(() => _obscureOld = !_obscureOld), // Inverse l'état de visibilité lors du clic sur l'œil.
                validator: (v) => v!.isEmpty ? "Veuillez entrer l'ancien mot de passe" : null, // Vérifie que le champ n'est pas vide.
              ), // Fin du champ "Ancien mot de passe".
              const SizedBox(height: 20), // Espace 20px.
              _buildPasswordField( // Deuxième champ.
                controller: _newPasswordController, // Contrôleur du nouveau mot de passe.
                label: "settings.newPass".tr(), // Titre traduit.
                obscure: _obscureNew, // Visibilité.
                onToggle: () => setState(() => _obscureNew = !_obscureNew), // Bascule de l'œil.
                validator: (v) { // Règle de validation plus complexe.
                  if (v!.isEmpty) return "Veuillez entrer un nouveau mot de passe"; // Vérifie si vide.
                  if (v.length < 6) return "Le mot de passe doit contenir au moins 6 caractères"; // Vérifie la longueur minimale.
                  return null; // Valide si aucune erreur.
                }, // Fin du validateur.
              ), // Fin du champ "Nouveau mot de passe".
              const SizedBox(height: 20), // Espace 20px.
              _buildPasswordField( // Troisième champ.
                controller: _confirmPasswordController, // Contrôleur de confirmation.
                label: "settings.confirmPass".tr(), // Titre traduit.
                obscure: _obscureConfirm, // Visibilité.
                onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm), // Bascule de l'œil.
                validator: (v) { // Validateur de correspondance.
                  if (v != _newPasswordController.text) return "Les mots de passe ne correspondent pas"; // Compare les deux champs.
                  return null; // Valide.
                }, // Fin du validateur.
              ), // Fin du champ "Confirmer le mot de passe".
              const SizedBox(height: 48), // Grand espace final avant le bouton.
              ElevatedButton( // Bouton principal de soumission.
                onPressed: _isLoading ? null : _changePassword, // Désactivé si un chargement est en cours, sinon lance la fonction.
                style: ElevatedButton.styleFrom( // Personnalisation visuelle du bouton.
                  backgroundColor: AppColors.accentBlue, // Fond bleu primaire.
                  foregroundColor: Colors.white, // Texte blanc.
                  padding: const EdgeInsets.symmetric(vertical: 16), // Hauteur confortable.
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // Coins arrondis.
                  elevation: 0, // Plat sans ombre.
                ), // Fin du style.
                child: _isLoading // Condition pour le contenu du bouton.
                    ? const SizedBox( // Si chargement en cours.
                        height: 20, // Taille de l'indicateur.
                        width: 20, // Taille.
                        child: CircularProgressIndicator( // Spinner de chargement.
                          strokeWidth: 2, // Finesse du trait.
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white), // Blanc forcé.
                        ), // Fin du CircularProgressIndicator.
                      ) // Fin du SizedBox.
                    : Text( // Si inactif, affiche simplement le texte.
                        "settings.update".tr(), // "Mettre à jour".
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), // Texte un peu plus grand et gras.
                      ), // Fin du Text.
              ), // Fin du ElevatedButton.

            ], // Fin des enfants de Column.
          ), // Fin du Column.
        ), // Fin du Form.
      ), // Fin du SingleChildScrollView.
    ); // Fin du Scaffold.
  } // Fin du build.

  Widget _buildLargeIcon(BuildContext context) { // Méthode pour afficher le gros cadenas décoratif.
    return Container( // Conteneur pour créer le fond circulaire.
      padding: const EdgeInsets.all(20), // Espace intérieur large.
      decoration: BoxDecoration( // Décoration.
        color: AppColors.accentBlue.withValues(alpha: 0.1), // Bleu de l'application très transparent.
        shape: BoxShape.circle, // Forme ronde.
      ), // Fin BoxDecoration.
      child: const Icon( // Icône de cadenas au centre.
        Icons.lock_outline, // Cadenas vide.
        size: 64, // Très grande taille.
        color: AppColors.accentBlue, // Teinte bleue.
      ), // Fin Icon.
    ); // Fin Container.
  } // Fin de _buildLargeIcon.

  Widget _buildPasswordField({ // Paramétrisation d'un widget champ de mot de passe réutilisable.
    required TextEditingController controller, // Contrôleur passé en argument obligatoire.
    required String label, // Titre obligatoire.
    required bool obscure, // État de visibilité obligatoire.
    required VoidCallback onToggle, // Fonction callback pour changer la visibilité, obligatoire.
    String? Function(String?)? validator, // Fonction de validation optionnelle.
  }) { // Fin des arguments.
    return Column( // Colonne locale englobant le label et le champ texte.
      crossAxisAlignment: CrossAxisAlignment.start, // Alignement à gauche.
      children: [ // Liste.
        Text( // Libellé situé au-dessus du champ.
          label, // Texte reçu en paramètre.
          style: TextStyle( // Style du texte.
            color: AppColors.mutedText(context), // Gris ou sombre selon thème.
            fontWeight: FontWeight.w500, // Semi-gras.
            fontSize: 14, // Taille moyenne-petite.
          ), // Fin TextStyle.
        ), // Fin Text.
        const SizedBox(height: 8), // Petit espace de 8 pixels.
        TextFormField( // Le champ d'entrée de texte.
          controller: controller, // Association avec le contrôleur.
          obscureText: obscure, // Propriété activant les puces pour cacher le mot de passe.
          validator: validator, // Application de la règle de validation.
          style: TextStyle(color: AppColors.mainText(context)), // Couleur du texte tapé.
          decoration: InputDecoration( // Décoration complète de la "boîte" de texte.
            filled: true, // Oblige le fond à être rempli.
            fillColor: AppColors.surfaceBg(context), // Couleur de fond.
            hintText: "••••••••", // Indice visuel de puces noires.
            hintStyle: TextStyle(color: AppColors.mutedText(context).withValues(alpha: 0.5)), // Style gris pâle pour l'indice.
            suffixIcon: IconButton( // Icône affichée à l'extrémité droite (le bouton œil).
              icon: Icon( // Modification dynamique de l'icône selon l'état.
                obscure ? Icons.visibility_off : Icons.visibility, // Œil barré si masqué, œil ouvert si visible.
                color: AppColors.mutedText(context), // Gris pour ne pas distraire.
                size: 20, // Taille de 20px.
              ), // Fin Icon.
              onPressed: onToggle, // Exécute la méthode passée en paramètre pour inverser la visibilité.
            ), // Fin du IconButton.
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16), // Espacements internes généreux.
            border: OutlineInputBorder( // Bordure de base.
              borderRadius: BorderRadius.circular(12), // Coins très arrondis (12px).
              borderSide: BorderSide(color: AppColors.borderColor(context)), // Couleur bordure légère.
            ), // Fin border.
            enabledBorder: OutlineInputBorder( // Bordure quand inactif mais pas d'erreur.
              borderRadius: BorderRadius.circular(12), // Coins arrondis.
              borderSide: BorderSide(color: AppColors.borderColor(context)), // Maintient une couleur discrète.
            ), // Fin enabledBorder.
            focusedBorder: OutlineInputBorder( // Bordure quand l'utilisateur clique dedans pour taper.
              borderRadius: BorderRadius.circular(12), // Coins arrondis.
              borderSide: const BorderSide(color: AppColors.accentBlue, width: 2), // Mise en valeur bleue plus épaisse (2px).
            ), // Fin focusedBorder.
            errorBorder: OutlineInputBorder( // Bordure rouge en cas de validation échouée.
              borderRadius: BorderRadius.circular(12), // Coins.
              borderSide: const BorderSide(color: Colors.redAccent), // Rouge.
            ), // Fin errorBorder.
          ), // Fin InputDecoration.
        ), // Fin TextFormField.
      ], // Fin de children de Column.
    ); // Fin de la Column retournée.
  } // Fin de la fonction _buildPasswordField.
} // Fin de _ChangePasswordPageState.

// Helper for rounded corners that avoids Material 3 default and looks cleaner
class RoundedRectanglePlatform { // Classe utilitaire (non utilisée directement dans ce fichier, potentiellement relique ou utilitaire global local).
  static BorderRadius borderRadius(double radius) => BorderRadius.circular(radius); // Méthode de confort pour un coin arrondi simple.
} // Fin RoundedRectanglePlatform.
