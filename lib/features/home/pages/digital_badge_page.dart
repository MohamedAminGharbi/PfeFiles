import 'package:flutter/material.dart'; // Importation du composant visuel de base de Flutter.
import 'package:google_fonts/google_fonts.dart'; // Outil pour utiliser des polices de caractères Google personnalisées.
import 'package:qr_flutter/qr_flutter.dart'; // Paquet permettant la génération et l'affichage de codes QR.
import 'package:shared_preferences/shared_preferences.dart'; // Gestionnaire pour le stockage local des données de session.
import 'package:easy_localization/easy_localization.dart'; // Extension pour l'internationalisation et la traduction des textes.
import '../../../core/theme/app_colors.dart'; // Définitions centralisées des couleurs de l'interface.
import '../../../core/services/api_service.dart'; // Classe centralisant les communications avec le serveur.

class DigitalBadgePage extends StatefulWidget { // Page affichant la carte étudiante dématérialisée.
  const DigitalBadgePage({super.key}); // Constructeur avec clé d'identification.

  @override // Substitution de la fonction de création de l'état.
  State<DigitalBadgePage> createState() => _DigitalBadgePageState(); // Initialisation de l'état associé au widget.
} // Fin de la déclaration de la classe widget.

class _DigitalBadgePageState extends State<DigitalBadgePage> with SingleTickerProviderStateMixin { // Gestionnaire d'état incluant un ticker pour les animations.
  late AnimationController _animController; // Contrôleur principal gérant la chronologie de l'animation.
  late Animation<double> _fadeAnim; // Valeur d'animation d'opacité (apparition en fondu).
  late Animation<Offset> _slideAnim; // Valeur d'animation de déplacement vertical (glissement).

  // Data loaded from SharedPreferences // Variables locales stockant les informations issues du cache.
  String _studentName = "Loading..."; // Nom par défaut durant le chargement.
  String _studentMajor = "Loading..."; // Spécialité par défaut durant le chargement.
  String _studentId = "..."; // Identifiant par défaut durant le chargement.
  String _studentCIN = "..."; // CIN par défaut durant le chargement.
  String? _profilePicUrl; // URL optionnelle pointant vers l'image de profil de l'utilisateur.

  @override // Substitution de la fonction d'initialisation de l'état.
  void initState() { // Fonction appelée lors de l'insertion du widget dans l'arbre visuel.
    super.initState(); // Exécution obligatoire de l'initialisation du parent.
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600)); // Création du contrôleur d'animation sur 600 millisecondes.
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn); // Configuration de l'apparition progressive (fondu enchaîné).
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero) // Translation de 10% vers le bas à sa position initiale.
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutQuart)); // Adoucissement du mouvement de glissement.

    _animController.forward(); // Lancement effectif des animations.
    _loadUserProfile(); // Appel à la méthode de récupération des données locales.
  } // Fin du bloc d'initialisation.

  Future<void> _loadUserProfile() async { // Fonction asynchrone lisant la mémoire du téléphone.
    final prefs = await SharedPreferences.getInstance(); // Accès aux préférences locales sauvegardées.
    if (!mounted) return; // Sécurité : interruption si le widget n'est plus à l'écran.
    
    setState(() { // Rafraîchissement asynchrone de l'interface utilisateur.
      _studentName = prefs.getString('user_name') ?? "common.notDefined".tr(); // Lecture du nom ou valeur de secours traduite.
      _studentId = prefs.getString('user_id') ?? "0000"; // Lecture de l'identifiant interne.
      _studentCIN = prefs.getString('user_cin') ?? "00000000"; // Lecture de la carte d'identité (CIN).
      
      _profilePicUrl = prefs.getString('user_profile_picture'); // Tente de récupérer l'URL de la photo.
      if (_profilePicUrl != null && _profilePicUrl!.isEmpty) { // Si l'URL existe mais est vide.
         _profilePicUrl = null; // On force la valeur à nulle pour afficher l'icône par défaut.
      } // Fin de la condition.
      
      final classe = prefs.getString('user_classe') ?? ""; // Récupère la section d'étude.
      final department = prefs.getString('user_department') ?? ""; // Récupère le département.
      
      if (classe.isNotEmpty && department.isNotEmpty) { // Si les deux informations sont disponibles.
        _studentMajor = "$classe - $department"; // On crée une chaîne composée.
      } else if (classe.isNotEmpty) { // Si seule la classe est connue.
        _studentMajor = classe; // On assigne uniquement la classe.
      } else if (department.isNotEmpty) { // Si seul le département est connu.
        _studentMajor = department; // On assigne uniquement le département.
      } else { // Si aucune des deux infos n'est présente.
        _studentMajor = "ISET SILIANA"; // On affiche le nom générique de l'institut.
      } // Fin des conditions de formatage de la spécialité.
    }); // Fin du rafraîchissement.
  } // Fin de la méthode asynchrone.

  @override // Substitution de la fonction de destruction.
  void dispose() { // Fonction de libération des ressources.
    _animController.dispose(); // Détruit l'objet d'animation pour éviter les fuites de mémoire.
    super.dispose(); // Appel au nettoyage de la classe parente.
  } // Fin du nettoyage.

  @override // Écrasement de la méthode de rendu graphique.
  Widget build(BuildContext context) { // Constitution de l'arborescence UI.
    final isDark = Theme.of(context).brightness == Brightness.dark; // Variable de détection du thème système actuel.
    final surfaceColor = AppColors.surfaceBg(context); // Récupération de la couleur de surface adaptée.
    const themeColor = AppColors.accentBlue; // Déclaration d'une couleur principale constante pour l'esthétique.

    return Scaffold( // Cadre général englobant la page complète.
      backgroundColor: AppColors.scaffoldBg(context), // Peinture du fond selon les paramètres du thème.
      appBar: AppBar( // Barre de navigation supérieure.
        title: Text( // Composant affichant du texte.
          "home.digitalBadge".tr(), // Intitulé de la page traduit.
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.headerText(context)), // Paramétrage du style, épaisseur et lisibilité du titre.
        ), // Fin du widget de titre.
        backgroundColor: surfaceColor, // Peinture de l'en-tête avec la couleur de surface locale.
        elevation: 1, // Ombre projetée très légère sous l'en-tête.
        iconTheme: IconThemeData(color: AppColors.headerText(context)), // Alignement colorimétrique de la flèche de retour.
        centerTitle: true, // Force la position centrale du titre sur tous les systèmes.
      ), // Fin de l'AppBar.
      body: SafeArea( // S'assure que le contenu n'est pas caché par des encoches physiques.
        child: Center( // Cadrage parfait du contenu au milieu de l'écran.
          child: SlideTransition( // Widget d'application de l'animation de translation.
            position: _slideAnim, // Assignation du mouvement vertical.
            child: FadeTransition( // Widget d'application de l'effet d'apparition en fondu.
              opacity: _fadeAnim, // Assignation de l'opacité variable.
              child: SingleChildScrollView( // Autorise le scroll si l'écran est petit.
                child: Padding( // Gestion des espaces vides autour des éléments.
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20), // Réserve des bordures de 20 pixels de tous côtés.
                  child: Column( // Empilement ordonné des éléments graphiques.
                    mainAxisAlignment: MainAxisAlignment.center, // Distribution alignée au centre.
                    children: [ // Liste des fils de la colonne.
                      // Glow effect container behind the card // Conteneur créant un effet de lueur lumineuse derrière la carte.
                      Container( // Bloc conteneur.
                        decoration: BoxDecoration( // Attributs esthétiques.
                          boxShadow: [ // Liste d'ombres lumineuses.
                            BoxShadow( // Ombre unique paramétrée.
                              color: themeColor.withValues(alpha: 0.25), // Couleur de l'ombre à 25% d'opacité.
                              blurRadius: 40, // Très grand flou pour l'effet de lueur "glow".
                              spreadRadius: 5, // Diffusion large de l'ombre de la carte.
                            ) // Fin des paramètres d'ombre.
                          ] // Fin liste.
                        ), // Fin de la décoration de boîte.
                        child: _buildIdCard(context, isDark, themeColor), // Dessin du visuel physique de la carte étudiante.
                      ), // Fin du conteneur d'ombre.
                      const SizedBox(height: 30), // Espace d'aération inférieur.
                      Text( // Widget d'explication de l'utilisation.
                        "badge.instruction".tr(), // Message guidant l'étudiant traduit.
                        textAlign: TextAlign.center, // Format de texte centré.
                        style: TextStyle(color: AppColors.mutedText(context), fontSize: 13), // Choix d'une couleur plus effacée pour ne pas distraire.
                      ) // Fin widget explication.
                    ], // Fin de liste d'enfants de la colonne.
                  ), // Fin de la structure Column.
                ), // Fin de la marge interne (Padding).
              ), // Fin du scroll.
            ), // Fin de l'animation fade.
          ), // Fin de l'animation slide.
        ), // Fin du centrage général.
      ), // Fin de protection SafeArea.
    ); // Fin de la structure Scaffold de la vue.
  } // Fin du processus build.

  Widget _buildIdCard(BuildContext context, bool isDark, Color themeColor) { // Méthode de création de la carte d'étudiant visuelle.
    return Container( // Enveloppe de la carte.
      width: double.infinity, // Prend le maximum de place horizontale disponible.
      constraints: const BoxConstraints(maxWidth: 400), // Empêche la carte d'être trop large sur tablette.
      // Styling the physical card look // Conception de l'apparence physique de la carte.
      decoration: BoxDecoration( // Bordures et fond.
        color: isDark ? AppColors.darkCard : Colors.white, // Peinture du fond selon la luminosité.
        borderRadius: BorderRadius.circular(20), // Arrondis prononcés des coins.
        border: Border.all(color: AppColors.borderColor(context), width: 1.5), // Contour fin entourant la carte entière.
        gradient: LinearGradient( // Dégradé de couleurs sur l'ensemble de la carte.
          begin: Alignment.topLeft, // Le dégradé part en haut à gauche.
          end: Alignment.bottomRight, // Il se termine en bas à droite.
          colors: [ // Les teintes de dégradé.
            isDark ? AppColors.darkCard : Colors.white, // Début clair ou foncé selon le mode.
            isDark ? const Color(0xFF1E2638) : const Color(0xFFF8FAFC), // Fin légèrement teintée pour un effet de matière premium.
          ], // Fin de la liste de couleurs.
        ) // Fin du gradient.
      ), // Fin de la décoration.
      child: Column( // Composant qui structure le haut (en-tête) et le corps de la carte.
        children: [ // Contenu vertical.
          // Header of the ID Card // La partie supérieure colorée de la carte.
          Container( // Boîte d'en-tête.
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20), // Espacement interne de la bannière.
            decoration: BoxDecoration( // Décoration locale.
              color: themeColor, // Couleur pleine de la bannière (bleue par défaut).
              borderRadius: const BorderRadius.only( // Arrondi spécifique pour correspondre au contenant global.
                topLeft: Radius.circular(18.5), // Coin supérieur gauche.
                topRight: Radius.circular(18.5), // Coin supérieur droit.
              ), // Fin de définition des coins.
            ), // Fin des paramètres décoratifs.
            child: Row( // Alignement horizontal des logos et texte.
              mainAxisAlignment: MainAxisAlignment.spaceBetween, // Envoie le texte à gauche et le logo à droite.
              children: [ // Éléments dans la bannière.
                Column( // Regroupement des libellés textuels.
                  crossAxisAlignment: CrossAxisAlignment.start, // Alignement typographique à gauche.
                  children: [ // Titre et sous-titre.
                    Text( // Titre principal de la carte.
                      "ISET SILIANA", // Nom officiel.
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1), // Typographie dense, espacée et bien visible.
                    ), // Fin texte ISET.
                    Text( // Sous-titre officiel.
                      "badge.studentCard".tr(), // Type de carte traduit (ex: Carte d'Étudiant).
                      style: GoogleFonts.plusJakartaSans(color: Colors.white.withValues(alpha: 0.8), fontSize: 12), // Texte plus petit et légèrement transparent.
                    ), // Fin texte étudiant.
                  ], // Fin de la colonne textuelle.
                ), // Fin du bloc conteneur texte.
                Container( // Zone du logo circulaire.
                  padding: const EdgeInsets.all(4), // Marges pour décoller l'icône du bord du cercle.
                  decoration: const BoxDecoration( // Aspect circulaire.
                    color: Colors.white, // Disque blanc pur en arrière-plan.
                    shape: BoxShape.circle, // Forme géométrique imposée (Cercle).
                  ), // Fin de décoration de forme.
                  child: Image.asset('assets/images/login_logo.png', width: 24, height: 24), // Utilisation du logo officiel de l'application ISET.
                ) // Fin du bloc icône.
              ], // Fin enfants Row.
            ), // Fin du layout de la bannière.
          ), // Fin du bloc entête couleur.
          
          // Body of the ID card // Structure de la partie inférieure blanche de la carte.
          Padding( // Conteneur avec espacement général.
            padding: const EdgeInsets.all(24.0), // Marge large tout autour du contenu.
            child: Column( // Organisation en liste verticale.
              children: [ // Les éléments intérieurs.
                // Photo and Basic Info Row // Bande horizontale contenant la photo de profil et l'identité.
                Row( // Disposés l'un à côté de l'autre.
                  crossAxisAlignment: CrossAxisAlignment.start, // Accrochés par le bord supérieur.
                  children: [ // Contenu.
                    // Profile Photo // Section de l'image de profil.
                    Container( // Cadre encadrant l'image.
                      width: 80, // Largeur fixe.
                      height: 100, // Hauteur format portrait standard.
                      decoration: BoxDecoration( // Bordure et fond de l'image.
                        color: AppColors.scaffoldBg(context), // Fond en cas de transparence.
                        borderRadius: BorderRadius.circular(8), // Lissage des arêtes du portrait.
                        border: Border.all(color: AppColors.borderColor(context)), // Contours physiques.
                        image: _profilePicUrl != null // Déclaration conditionnelle de l'image réseau.
                            ? DecorationImage( // L'image téléchargée.
                                image: NetworkImage("${ApiService.baseUrl.replaceAll('/api', '')}$_profilePicUrl"), // Nettoyage de l'URL et construction complète du lien.
                                fit: BoxFit.cover, // Redimensionnement en recadrant l'excédent (remplit).
                              ) // Fin de l'objet image.
                            : null, // Si vide, pas d'image de décoration.
                      ), // Fin décoration de l'image.
                      child: _profilePicUrl == null // Conditions du contenu (fallback).
                          ? Icon(Icons.person_rounded, size: 50, color: AppColors.mutedText(context)) // Icône générique si l'URL manque.
                          : null, // Sinon on laisse le DecorationImage travailler.
                    ), // Fin conteneur de la photo.
                    const SizedBox(width: 20), // Écart avec les données.
                    // Information // Bloc de données textuelles.
                    Expanded( // Permet aux informations de prendre le reste de la place sans déborder.
                      child: Column( // Piles de texte d'identité.
                        crossAxisAlignment: CrossAxisAlignment.start, // Calées à gauche.
                        children: [ // Les lignes individuelles.
                          _buildInfoRow(context, "badge.fullName".tr(), _studentName, true, themeColor), // Widget personnalisé pour le patronyme traduit.
                          const SizedBox(height: 12), // Saut de ligne logique.
                          _buildInfoRow(context, "badge.major".tr(), _studentMajor, false, themeColor), // Widget personnalisé pour la branche traduit.
                        ], // Fin des lignes.
                      ), // Fin du stack identité.
                    ) // Fin de l'expansion.
                  ], // Fin des enfants row identité.
                ), // Fin de la Row de présentation.
                
                const Padding( // Ligne de séparation horizontale.
                  padding: EdgeInsets.symmetric(vertical: 24), // Marges pour écarter le trait.
                  child: Divider(), // Trait fin naturel du système.
                ), // Fin du padding séparateur.
                
                // The Scannable QR Code // Conteneur du QR code généré.
                Container( // Bloc visuel du QR.
                  padding: const EdgeInsets.all(12), // Marge évitant au code de toucher la bordure.
                  decoration: BoxDecoration( // Conception visuelle de la zone QR.
                    color: Colors.white, // QR codes need high contrast (always white bg) // Fond blanc absolu pour une lecture garantie par les scanners optiques.
                    borderRadius: BorderRadius.circular(12), // Carré arrondi.
                    border: Border.all(color: Colors.grey.shade300), // Trait de séparation gris subtil.
                  ), // Fin des paramètres visuels.
                  child: QrImageView( // Widget d'implémentation du code QR complexe.
                    data: "ISET_$_studentId", // L'information chiffrée dans les pixels du QR (format 'ISET_123').
                    version: QrVersions.auto, // Le composant choisit lui-même la version selon la taille de la donnée.
                    size: 160.0, // Dimension fixe de 160 points.
                    backgroundColor: Colors.white, // Sécurité de contraste (pixels OFF).
                    foregroundColor: Colors.black87, // Sécurité de contraste (pixels ON noirs).
                  ), // Fin composant QR.
                ), // Fin conteneur du QR.
                
                const SizedBox(height: 16), // Décalage de l'identifiant.
                Text( // Affichage en clair du numéro de CIN.
                  "CIN: $_studentCIN", // Valeur texte de la carte d'identité.
                  style: GoogleFonts.jetBrainsMono( // Utilisation d'une police monospaced (de type code) pour l'effet technique.
                    color: AppColors.mutedText(context), // Peinture effacée.
                    fontWeight: FontWeight.w600, // Semi-gras pour la lisibilité de loin.
                    letterSpacing: 1.5, // Espacement qui simule un identifiant de série.
                  ), // Fin du style monospaced.
                ) // Fin du texte d'ID brut.
              ], // Fin enfants liste principale.
            ), // Fin empilement central.
          ), // Fin marges internes carte.
        ], // Fin enfants Column carte.
      ), // Fin architecture fondation.
    ); // Fin objet englobant carte.
  } // Fin méthode rendu de carte.

  Widget _buildInfoRow(BuildContext context, String label, String value, bool isHighlight, Color themeColor) { // Méthode de création générique d'un champ Label/Valeur.
    return Column( // Alignement vertical strict.
      crossAxisAlignment: CrossAxisAlignment.start, // Bloc texte à gauche.
      children: [ // Libellé et valeur.
        Text( // Le libellé en lui-même.
          label.toUpperCase(), // Conversion constante en majuscule (Ex: "NOM ET PRÉNOM").
          style: GoogleFonts.plusJakartaSans( // Choix typo.
            fontSize: 9, // Très petite taille.
            color: AppColors.mutedText(context), // Teinte grisée en arrière-plan perceptif.
            fontWeight: FontWeight.bold, // Contraste avec sa taille en forçant l'épaisseur.
            letterSpacing: 0.5, // Espace pour l'effet de petit tag.
          ), // Fin configuration typo.
        ), // Fin text label.
        const SizedBox(height: 2), // Séparation microscopique.
        Text( // Le contenu ou la donnée.
          value, // La variable string injectée.
          style: GoogleFonts.plusJakartaSans( // Choix typo.
            fontSize: isHighlight ? 16 : 14, // Taille grossie si la variable isHighlight est vraie.
            color: isHighlight ? themeColor : AppColors.mainText(context), // Colorise avec la couleur d'accentuation si important.
            fontWeight: isHighlight ? FontWeight.w800 : FontWeight.w600, // Plus lourd si important.
          ), // Fin du style conditionnel.
        ), // Fin text valeur.
      ], // Fin hiérarchie interne.
    ); // Fin retour widget composite.
  } // Fin utilitaire.
} // Clôture finale du fichier.
