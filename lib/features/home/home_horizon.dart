import 'package:flutter/material.dart'; // Importation du package matériel de Flutter pour utiliser les widgets et composants d'interface.
import 'package:google_fonts/google_fonts.dart'; // Importation du package Google Fonts pour utiliser des typographies personnalisées.
import 'package:easy_localization/easy_localization.dart'; // Importation du système de localisation pour gérer la traduction des textes.
import '../../core/theme/app_colors.dart'; // Importation de la palette de couleurs partagée de l'application.
import 'pages/digital_badge_page.dart'; // Importation de la page du badge numérique.
import 'pages/dashboard_pages.dart'; // Importation des autres sous-pages liées au tableau de bord (délibération, documents, etc.).
import 'widgets/dashboard_tile.dart'; // Importation du composant personnalisé représentant une tuile cliquable du tableau de bord.
import 'widgets/insight_card.dart'; // Importation de la carte d'aperçu (insight) affichée au-dessus des tuiles.

class HomeHorizon extends StatelessWidget { // Déclaration de la classe HomeHorizon, widget sans état représentant l'écran d'accueil principal.
  const HomeHorizon({super.key}); // Constructeur constant pour le widget HomeHorizon, recevant une clé optionnelle.

  void _showNotificationsPanel(BuildContext context) { // Méthode affichant le panneau des notifications
    showModalBottomSheet( // Ouverture d'une fenêtre modale glissante depuis le bas
      context: context, // Contexte UI
      backgroundColor: AppColors.surfaceBg(context), // Couleur de fond du panneau
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), // Bords arrondis en haut
      builder: (context) { // Constructeur du contenu
        return SafeArea( // Évitement des barres système
          child: Column( // Structure verticale
            mainAxisSize: MainAxisSize.min, // Taille minimale nécessaire
            children: [ // Liste des éléments
              Padding( // Marges pour l'en-tête
                padding: const EdgeInsets.all(16.0), // Marges uniformes
                child: Row( // Ligne pour le titre et bouton fermer
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // Espacement
                  children: [ // Enfants
                    Text("settings.notifications".tr(), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.mainText(context))), // Titre traduit
                    IconButton(icon: Icon(Icons.close, color: AppColors.mutedText(context)), onPressed: () => Navigator.pop(context)), // Bouton de fermeture
                  ], // Fin enfants Row
                ), // Fin Row
              ), // Fin Padding
              Divider(height: 1, color: AppColors.borderColor(context)), // Séparateur
              Padding( // Contenu principal du panneau
                padding: const EdgeInsets.symmetric(vertical: 40.0), // Marge verticale
                child: Center( // Centrage du contenu
                  child: Column( // Colonne pour l'icône et le texte
                    children: [ // Enfants
                      Icon(Icons.notifications_off_outlined, size: 48, color: AppColors.mutedText(context)), // Icône cloche barrée
                      const SizedBox(height: 16), // Espacement
                      Text("Aucune notification pour le moment", style: TextStyle(color: AppColors.mutedText(context))), // Texte d'état vide
                    ], // Fin enfants
                  ), // Fin Column
                ), // Fin Center
              ), // Fin Padding
            ], // Fin enfants du panneau
          ), // Fin Column
        ); // Fin SafeArea
      }, // Fin constructeur
    ); // Fin affichage
  } // Fin de la méthode _showNotificationsPanel

  @override // Annotation spécifiant que cette méthode redéfinit la méthode build de la classe parente StatelessWidget.
  Widget build(BuildContext context) { // Déclaration de la méthode build chargée de construire l'arborescence des widgets de la page.
    return SafeArea( // Retourne un widget SafeArea pour garantir que l'interface ne soit pas cachée par l'encoche de l'écran ou la barre d'état.
      child: Padding( // Widget permettant d'appliquer une marge interne (padding) autour de son contenu.
        padding: const EdgeInsets.symmetric(horizontal: 20.0), // Application d'un espacement symétrique de 20 pixels sur les côtés gauche et droit.
        child: Column( // Déclaration d'une colonne pour empiler les widgets enfants verticalement.
          children: [ // Début de la liste des widgets contenus dans la colonne principale.
            Padding( // Ajout d'un espacement spécifique autour de l'en-tête.
              padding: const EdgeInsets.only(top: 10, bottom: 10), // Application de marges de 10 pixels en haut et en bas de l'en-tête.
              child: Row( // Déclaration d'une ligne pour aligner les éléments de l'en-tête horizontalement.
                mainAxisAlignment: MainAxisAlignment.spaceBetween, // Répartition de l'espace disponible au maximum entre les éléments de la ligne.
                children: [ // Début de la liste des éléments de la ligne d'en-tête.
                  const SizedBox(width: 40), // Espace invisible de 40 pixels à gauche pour contrebalancer l'icône de droite et centrer le titre.
                  Text( // Widget affichant le titre de l'application ou du portail.
                    "ISET SILIANA", // Chaîne de caractères en dur définissant le titre principal.
                    style: GoogleFonts.plusJakartaSans( // Utilisation de la police Plus Jakarta Sans pour styliser le texte.
                      color: AppColors.headerText(context), // Appel dynamique de la couleur du texte de l'en-tête selon le thème actif.
                      fontWeight: FontWeight.w800, // Définition d'un poids de police extra-gras (w800) pour un aspect massif.
                      fontSize: 18, // Taille de la police fixée à 18 pixels pour le titre.
                      letterSpacing: 1.2, // Espacement des lettres augmenté de 1.2 pour un rendu plus aéré et moderne.
                    ), // Parenthèse fermante du TextStyle personnalisé via GoogleFonts.
                  ), // Parenthèse fermante du widget Text du titre.
                  IconButton( // Widget sous forme de bouton d'icône cliquable (ici pour les notifications).
                    onPressed: () => _showNotificationsPanel(context), // Action ouvrant le panneau des notifications au clic.
                    icon: Icon(Icons.notifications_none_rounded, color: AppColors.headerText(context)), // Utilisation de l'icône de cloche vide avec la couleur du texte d'en-tête.
                  ), // Parenthèse fermante du bouton d'icône (IconButton).
                ], // Crochet fermant terminant la liste des enfants de la ligne d'en-tête.
              ), // Parenthèse fermante du widget Row (l'en-tête).
            ), // Parenthèse fermante du widget Padding contenant l'en-tête.

            Expanded( // Widget demandant à son enfant de remplir tout l'espace vertical restant disponible dans la colonne.
              child: Column( // Colonne imbriquée contenant la partie centrale (la carte d'aperçu et la grille).
                mainAxisAlignment: MainAxisAlignment.center, // Alignement vertical de l'ensemble du contenu au centre de l'espace alloué.
                children: [ // Début de la liste des widgets de la zone centrale.
                  const InsightCard(), // Insertion de la carte d'aperçu personnalisée (informations importantes ou résumé).
                  const SizedBox(height: 30), // Espace vertical de 30 pixels séparant la carte d'aperçu et la grille des tuiles.

                  GridView.count( // Création d'une grille dont le nombre de colonnes est prédéfini.
                    shrinkWrap: true, // Demande à la grille de s'adapter à la taille de son contenu pour éviter une erreur de hauteur infinie.
                    physics: const NeverScrollableScrollPhysics(), // Désactive le défilement de la grille elle-même car le parent peut scroller.
                    crossAxisCount: 2, // Configuration de la grille pour afficher 2 tuiles par ligne.
                    mainAxisSpacing: 15, // Espacement vertical de 15 pixels entre chaque rangée de tuiles.
                    crossAxisSpacing: 15, // Espacement horizontal de 15 pixels entre chaque colonne de tuiles.
                    childAspectRatio: 1.3, // Ratio largeur/hauteur fixé à 1.3, rendant les tuiles légèrement rectangulaires horizontalement.
                    children: [ // Début de la liste des tuiles de la grille de navigation.
                      DashboardTile(title: "Digital Badge", icon: Icons.badge_rounded, color: AppColors.accentBlue, page: const DigitalBadgePage()), // Création de la première tuile : Badge Numérique en bleu.
                      DashboardTile(title: "home.deliberation".tr(), icon: Icons.grade_rounded, color: AppColors.tileOrange, page: const DeliberationPage()), // Création de la tuile Délibérations avec texte traduit et couleur orange.
                      DashboardTile(title: "home.documents".tr(), icon: Icons.folder_rounded, color: AppColors.tilePurple, page: const DocumentsPage()), // Création de la tuile Documents avec texte traduit et couleur violette.
                      DashboardTile(title: "home.internships".tr(), icon: Icons.business_center_rounded, color: AppColors.tileGreen, page: const StageEmploisPage()), // Création de la tuile Stages avec texte traduit et couleur verte.
                      DashboardTile(title: "home.announcements".tr(), icon: Icons.campaign_rounded, color: AppColors.tileRed, page: const AnnoncesPage()), // Création de la tuile Annonces avec texte traduit et couleur rouge.
                      DashboardTile(title: "home.examCalendar".tr(), icon: Icons.event_note_rounded, color: Colors.blueGrey, page: const CalendrierExamenPage()), // Création de la tuile Calendrier avec texte traduit et couleur gris-bleu.
                    ], // Crochet fermant terminant la liste des enfants de la GridView.
                  ), // Parenthèse fermante du widget GridView.count.
                ], // Crochet fermant terminant la liste des enfants de la colonne centrale.
              ), // Parenthèse fermante de la colonne centrale englobée par Expanded.
            ), // Parenthèse fermante du widget Expanded.
            const SizedBox(height: 40), // Espacement final de 40 pixels en bas pour éviter que le contenu ne chevauche la barre de navigation.
          ], // Crochet fermant terminant la liste des enfants de la colonne principale.
        ), // Parenthèse fermante du widget Column principal.
      ), // Parenthèse fermante du widget Padding principal.
    ); // Parenthèse fermante et point-virgule du retour du widget SafeArea.
  } // Accolade fermante de la méthode build.
} // Accolade fermante de la classe HomeHorizon.
