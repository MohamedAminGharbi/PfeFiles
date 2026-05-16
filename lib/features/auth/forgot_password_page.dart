import 'package:flutter/material.dart'; // Importation du package flutter material pour l'interface utilisateur
import 'package:google_fonts/google_fonts.dart'; // Importation pour utiliser la typographie Google Fonts
import 'package:easy_localization/easy_localization.dart'; // Importation pour la traduction (i18n)
import '../../core/theme/app_colors.dart'; // Importation des couleurs de l'application
import '../../core/services/api_service.dart'; // Importation du service d'API pour les requêtes HTTP

class ForgotPasswordPage extends StatefulWidget { // Déclaration de la page ForgotPasswordPage (avec état)
  const ForgotPasswordPage({super.key}); // Constructeur de la page

  @override // Redéfinition de createState
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState(); // Création de l'état associé
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> { // Déclaration de la classe d'état
  int _currentStep = 0; // Variable pour suivre l'étape actuelle (0: Email, 1: Code, 2: Nouveau mot de passe)
  bool _isLoading = false; // Booléen pour afficher l'indicateur de chargement
  
  final _emailController = TextEditingController(); // Contrôleur pour le champ email
  final _codeController = TextEditingController(); // Contrôleur pour le champ code de vérification
  final _passwordController = TextEditingController(); // Contrôleur pour le nouveau mot de passe
  final _confirmPasswordController = TextEditingController(); // Contrôleur pour la confirmation du mot de passe

  @override // Redéfinition de dispose
  void dispose() { // Méthode appelée à la destruction du widget
    _emailController.dispose(); // Libération du contrôleur email
    _codeController.dispose(); // Libération du contrôleur code
    _passwordController.dispose(); // Libération du contrôleur mot de passe
    _confirmPasswordController.dispose(); // Libération du contrôleur de confirmation
    super.dispose(); // Appel au parent
  } // Fin de dispose

  void _showError(String message) { // Fonction utilitaire pour afficher une erreur
    ScaffoldMessenger.of(context).showSnackBar( // Affichage d'un SnackBar
      SnackBar(content: Text(message), backgroundColor: AppColors.tileRed) // Configuration avec le message et couleur rouge
    ); // Fin de l'appel
  } // Fin de _showError

  void _showSuccess(String message) { // Fonction utilitaire pour afficher un succès
    ScaffoldMessenger.of(context).showSnackBar( // Affichage d'un SnackBar
      SnackBar(content: Text(message), backgroundColor: AppColors.tileGreen) // Configuration avec le message et couleur verte
    ); // Fin de l'appel
  } // Fin de _showSuccess

  Future<void> _handleSendEmail() async { // Fonction pour envoyer l'email de récupération
    if (_emailController.text.trim().isEmpty) { // Vérification si l'email est vide
      _showError('Veuillez entrer votre email'); // Message d'erreur
      return; // Arrêt
    } // Fin if
    
    setState(() => _isLoading = true); // Début du chargement
    final result = await ApiService.forgotPassword(_emailController.text.trim()); // Appel à l'API pour envoyer le code
    setState(() => _isLoading = false); // Fin du chargement
    
    if (result['success']) { // Si succès
      _showSuccess(result['message'] ?? 'Code envoyé'); // Affichage du message de succès
      if (result['simulated_code'] != null) { // Si un code simulé est renvoyé (mode dev)
        print('Simulated Code: ${result['simulated_code']}'); // Affichage du code dans la console pour faciliter les tests
      } // Fin if
      setState(() => _currentStep = 1); // Passage à l'étape suivante (saisie du code)
    } else { // Si erreur
      _showError(result['message'] ?? 'Erreur serveur'); // Affichage de l'erreur
    } // Fin if
  } // Fin de _handleSendEmail

  Future<void> _handleVerifyCode() async { // Fonction pour vérifier le code reçu
    if (_codeController.text.trim().isEmpty) { // Vérification si le code est vide
      _showError('Veuillez entrer le code de vérification'); // Message d'erreur
      return; // Arrêt
    } // Fin if
    
    setState(() => _isLoading = true); // Début du chargement
    final result = await ApiService.verifyResetCode(_emailController.text.trim(), _codeController.text.trim()); // Appel à l'API
    setState(() => _isLoading = false); // Fin du chargement
    
    if (result['success']) { // Si le code est valide
      _showSuccess(result['message'] ?? 'Code vérifié'); // Affichage du succès
      setState(() => _currentStep = 2); // Passage à l'étape finale (nouveau mot de passe)
    } else { // Si le code est invalide
      _showError(result['message'] ?? 'Code incorrect'); // Affichage de l'erreur
    } // Fin if
  } // Fin de _handleVerifyCode

  Future<void> _handleResetPassword() async { // Fonction pour changer le mot de passe
    if (_passwordController.text.isEmpty || _confirmPasswordController.text.isEmpty) { // Vérification des champs vides
      _showError('Veuillez remplir tous les champs'); // Erreur
      return; // Arrêt
    } // Fin if
    
    if (_passwordController.text != _confirmPasswordController.text) { // Vérification que les mots de passe correspondent
      _showError('Les mots de passe ne correspondent pas'); // Erreur
      return; // Arrêt
    } // Fin if
    
    setState(() => _isLoading = true); // Début du chargement
    final result = await ApiService.resetPassword( // Appel API de réinitialisation
      _emailController.text.trim(), // Transmission de l'email
      _codeController.text.trim(), // Transmission du code de vérification validé
      _passwordController.text // Transmission du nouveau mot de passe
    ); // Fin appel API
    setState(() => _isLoading = false); // Fin du chargement
    
    if (result['success']) { // Si réinitialisation réussie
      _showSuccess(result['message'] ?? 'Mot de passe modifié avec succès'); // Succès
      Navigator.pop(context); // Retour à la page de connexion
    } else { // Si erreur serveur
      _showError(result['message'] ?? 'Erreur lors de la modification'); // Erreur
    } // Fin if
  } // Fin de _handleResetPassword

  @override // Redéfinition de la méthode build
  Widget build(BuildContext context) { // Construction de l'interface graphique
    return Scaffold( // Structure de base de la page
      appBar: AppBar( // Barre d'application en haut
        title: Text("login.forgotPassword".tr(), style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 18)), // Titre traduit
        backgroundColor: Colors.transparent, // Fond transparent
        elevation: 0, // Aucune ombre
        iconTheme: IconThemeData(color: AppColors.mainText(context)), // Thème de l'icône de retour adapté au thème
      ), // Fin AppBar
      body: SafeArea( // Zone sûre pour éviter les encoches
        child: SingleChildScrollView( // Contenu défilable
          padding: const EdgeInsets.all(24.0), // Marges internes
          child: Column( // Structure en colonne
            crossAxisAlignment: CrossAxisAlignment.stretch, // Étirement des enfants
            children: [ // Liste des enfants
              const SizedBox(height: 20), // Espacement
              if (_currentStep == 0) ...[ // Condition : Si étape 0 (Email)
                Text('Réinitialisation du mot de passe', style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.mainText(context))), // Titre
                const SizedBox(height: 10), // Espacement
                Text('Entrez votre adresse email associée à votre compte. Nous vous enverrons un code de vérification.', style: TextStyle(color: AppColors.mutedText(context))), // Instruction
                const SizedBox(height: 30), // Espacement
                _buildTextField(controller: _emailController, label: 'Email', hint: 'exemple@domaine.com', icon: Icons.email_outlined), // Champ email
                const SizedBox(height: 30), // Espacement
                _buildButton(label: 'Envoyer le code', onPressed: _handleSendEmail), // Bouton d'envoi
              ] else if (_currentStep == 1) ...[ // Condition : Si étape 1 (Code)
                Text('Vérification', style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.mainText(context))), // Titre
                const SizedBox(height: 10), // Espacement
                Text('Entrez le code à 6 chiffres envoyé à ${_emailController.text}', style: TextStyle(color: AppColors.mutedText(context))), // Instruction
                const SizedBox(height: 30), // Espacement
                _buildTextField(controller: _codeController, label: 'Code de vérification', hint: '000000', icon: Icons.security, isNumber: true), // Champ code
                const SizedBox(height: 30), // Espacement
                _buildButton(label: 'Vérifier le code', onPressed: _handleVerifyCode), // Bouton de vérification
              ] else ...[ // Condition : Si étape 2 (Nouveau mot de passe)
                Text('Nouveau mot de passe', style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.mainText(context))), // Titre
                const SizedBox(height: 10), // Espacement
                Text('Choisissez un nouveau mot de passe sécurisé.', style: TextStyle(color: AppColors.mutedText(context))), // Instruction
                const SizedBox(height: 30), // Espacement
                _buildTextField(controller: _passwordController, label: 'Nouveau mot de passe', hint: '********', icon: Icons.lock_outline, isPassword: true), // Champ mot de passe
                const SizedBox(height: 20), // Espacement
                _buildTextField(controller: _confirmPasswordController, label: 'Confirmez le mot de passe', hint: '********', icon: Icons.lock_outline, isPassword: true), // Champ confirmation
                const SizedBox(height: 30), // Espacement
                _buildButton(label: 'Réinitialiser', onPressed: _handleResetPassword), // Bouton final
              ] // Fin condition
            ], // Fin liste enfants
          ), // Fin Column
        ), // Fin SingleChildScrollView
      ), // Fin SafeArea
    ); // Fin Scaffold
  } // Fin build

  Widget _buildTextField({required TextEditingController controller, required String label, required String hint, required IconData icon, bool isPassword = false, bool isNumber = false}) { // Widget réutilisable pour champ de texte
    return Column( // Colonne pour le label et le champ
      crossAxisAlignment: CrossAxisAlignment.start, // Alignement à gauche
      children: [ // Enfants de la colonne
        Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.mainText(context))), // Label du champ
        const SizedBox(height: 8), // Espacement
        TextFormField( // Champ de texte
          controller: controller, // Liaison avec le contrôleur
          obscureText: isPassword, // Masquage si c'est un mot de passe
          keyboardType: isNumber ? TextInputType.number : TextInputType.text, // Clavier numérique ou texte
          style: TextStyle(color: AppColors.mainText(context), fontWeight: FontWeight.w500), // Style du texte saisi
          decoration: InputDecoration( // Décoration du champ
            hintText: hint, // Texte indicatif
            hintStyle: TextStyle(color: AppColors.mutedText(context), fontSize: 14), // Style du texte indicatif
            filled: true, // Remplissage activé
            fillColor: AppColors.cardBg(context), // Couleur de fond du champ
            prefixIcon: Icon(icon, color: AppColors.mutedText(context), size: 22), // Icône de préfixe
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16), // Marges internes
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: AppColors.borderColor(context))), // Bordure standard
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: AppColors.borderColor(context))), // Bordure non-focus
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.accentBlue, width: 2)), // Bordure focus (bleue)
          ), // Fin InputDecoration
        ), // Fin TextFormField
      ], // Fin enfants colonne
    ); // Fin Column
  } // Fin _buildTextField

  Widget _buildButton({required String label, required VoidCallback onPressed}) { // Widget réutilisable pour les boutons
    return AnimatedContainer( // Conteneur animé pour le bouton
      duration: const Duration(milliseconds: 300), // Durée d'animation
      height: 56, // Hauteur fixe
      decoration: BoxDecoration( // Décoration avec ombre
        borderRadius: BorderRadius.circular(16), // Bords arrondis
        boxShadow: [BoxShadow(color: AppColors.accentBlue.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 5))] // Ombre portée
      ), // Fin BoxDecoration
      child: ElevatedButton( // Bouton cliquable
        onPressed: _isLoading ? null : onPressed, // Désactivé si chargement en cours
        style: ElevatedButton.styleFrom( // Style du bouton
          backgroundColor: AppColors.accentBlue, // Couleur de fond (bleue)
          foregroundColor: Colors.white, // Couleur du texte (blanc)
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Forme arrondie
          elevation: 0, // Pas d'élévation interne (gérée par le conteneur)
        ), // Fin ElevatedButton.styleFrom
        child: _isLoading // Si chargement
            ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)) // Affichage de l'indicateur de chargement
            : Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5)), // Sinon affichage du label texte
      ), // Fin ElevatedButton
    ); // Fin AnimatedContainer
  } // Fin _buildButton
} // Fin _ForgotPasswordPageState
