import 'package:flutter/material.dart'; // Importation du composant Material de Flutter.
import 'package:google_fonts/google_fonts.dart'; // Importation de Google Fonts pour la typographie.
import 'package:easy_localization/easy_localization.dart'; // Importation de Easy Localization
import '../../core/theme/app_colors.dart'; // Importation des couleurs personnalisées.
import '../home/widgets/dashboard_tile.dart'; // Importation du widget tuile réutilisable du dashboard.
import 'pages/teacher_classes_page.dart'; // Page de gestion des classes.
import 'pages/teacher_students_page.dart'; // Page de gestion des étudiants.
import 'pages/teacher_attendance_page.dart'; // Page pour la saisie des absences.
import 'pages/teacher_grades_page.dart'; // Page pour la saisie des notes.
import 'pages/teacher_documents_page.dart'; // Page pour les documents administratifs de l'enseignant.
import 'pages/teacher_deliberation_page.dart'; // Page pour l'IA Délibération.

class TeacherDashboard extends StatelessWidget { // Écran d'accueil spécifique aux enseignants.
  const TeacherDashboard({super.key}); // Constructeur constant.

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
                      Text("teacher.noNotifications".tr(), style: TextStyle(color: AppColors.mutedText(context))), // Texte d'état vide traduit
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

  @override // Surcharge de la méthode build.
  Widget build(BuildContext context) { // Fonction de dessin de l'interface.
    return Scaffold( // Structure principale.
      backgroundColor: AppColors.scaffoldBg(context), // Couleur de fond dynamique selon le thème.
      body: SafeArea( // Protège le contenu des encoches de l'écran.
        child: Padding( // Ajoute des marges.
          padding: const EdgeInsets.symmetric(horizontal: 20.0), // Marge horizontale de 20.
          child: Column( // Disposition verticale principale.
            children: [ // Liste des éléments.
              // FIXED HEADER // Commentaire d'origine conservé. En-tête fixe.
              Padding( // Marge pour l'en-tête.
                padding: const EdgeInsets.only(top: 10, bottom: 10), // Marges verticales pour la barre supérieure.
                child: Row( // Disposition horizontale pour la barre supérieure.
                  mainAxisAlignment: MainAxisAlignment.spaceBetween, // Espacement maximal entre les éléments de la barre.
                  children: [ // Liste des widgets de l'en-tête.
                    const SizedBox(width: 40), // Spacer for centering title // Espaceur invisible pour aider au centrage du titre.
                    Text( // Le titre de l'écran.
                      "teacher.dashboardTitle".tr(), // Texte traduit dynamiquement.
                      style: GoogleFonts.plusJakartaSans( // Utilisation de la police Plus Jakarta Sans.
                        color: AppColors.headerText(context), // Couleur de texte adaptée au thème.
                        fontWeight: FontWeight.w800, // Texte très gras.
                        fontSize: 18, // Taille de police 18.
                        letterSpacing: 1.2, // Espacement entre les lettres.
                      ), // Fin du style du texte.
                    ), // Fin du texte.
                    IconButton( // Bouton d'icône pour les notifications.
                      icon: const Icon(Icons.notifications_none_rounded), // Icône de cloche vide et arrondie.
                      onPressed: () => _showNotificationsPanel(context), // Ouverture du panneau de notification.
                      color: AppColors.headerText(context), // Couleur de l'icône dynamique.
                    ), // Fin de IconButton.
                  ], // Fin des enfants de Row.
                ), // Fin du Row de la barre supérieure.
              ), // Fin du Padding.

              // CENTERED CONTENT AREA // Zone de contenu centralisée.
              Expanded( // Le contenu restant prend tout l'espace disponible.
                child: SingleChildScrollView( // Permet le défilement vertical si la grille déborde de l'écran.
                  physics: const BouncingScrollPhysics(), // Effet de rebond iOS lors du défilement.
                  child: Column( // Colonne interne.
                    mainAxisAlignment: MainAxisAlignment.center, // Centrage vertical des éléments.
                    children: [ // Liste des éléments défilables.
                      const SizedBox(height: 20), // Espace au-dessus de la carte de bienvenue.
                      // InsightCard equivalent for Teacher // Carte d'introduction.
                      _buildWelcomeCard(context), // Appel à la méthode de création de la carte.
                      const SizedBox(height: 30), // Espace sous la carte.

                      // DASHBOARD GRID // Grille des boutons d'action.
                      GridView.count( // Création d'une grille avec un nombre fixe de colonnes.
                        shrinkWrap: true, // Force la grille à prendre seulement la place de ses enfants.
                        physics: const NeverScrollableScrollPhysics(), // Désactive le défilement interne de la grille au profit de SingleChildScrollView.
                        crossAxisCount: 2, // 2 tuiles par ligne.
                        mainAxisSpacing: 15, // Espace vertical entre les tuiles.
                        crossAxisSpacing: 15, // Espace horizontal entre les tuiles.
                        childAspectRatio: 1.3, // Ratio largeur/hauteur des tuiles.
                        children: [ // Les éléments de la grille.
                          DashboardTile(title: "teacher.myClasses".tr(), icon: Icons.class_rounded, color: AppColors.accentBlue, page: const TeacherClassesPage()), // Bouton Classes.
                          DashboardTile(title: "teacher.myStudents".tr(), icon: Icons.people_alt_rounded, color: AppColors.tileOrange, page: const TeacherStudentsPage()), // Bouton Étudiants.
                          DashboardTile(title: "home.absences".tr(), icon: Icons.how_to_reg_rounded, color: AppColors.tileGreen, page: const TeacherAttendancePage()), // Bouton Absences.
                          DashboardTile(title: "teacher.aiDeliberation".tr(), icon: Icons.auto_awesome_rounded, color: AppColors.tileOrange, page: const TeacherDeliberationPage()), // Bouton Délibération automatisée.
                          DashboardTile(title: "teacher.memos".tr(), icon: Icons.edit_document, color: AppColors.tileRed, page: const TeacherGradesPage()), // Bouton Notes perso.
                          DashboardTile(title: "home.documents".tr(), icon: Icons.folder_rounded, color: Colors.blueGrey, page: const TeacherDocumentsPage()), // Bouton Documents administratifs.
                        ], // Fin des enfants de la grille.
                      ), // Fin du GridView.
                      const SizedBox(height: 40), // Espace en bas de page.
                    ], // Fin des enfants de la colonne défilable.
                  ), // Fin de la colonne.
                ), // Fin du SingleChildScrollView.
              ), // Fin du Expanded.
            ], // Fin des enfants de la colonne principale.
          ), // Fin de la colonne principale.
        ), // Fin du Padding global.
      ), // Fin du SafeArea.
    ); // Fin de Scaffold.
  } // Fin de build.

  Widget _buildWelcomeCard(BuildContext context) { // Fonction privée générant la carte de bienvenue visuelle.
    final isDark = Theme.of(context).brightness == Brightness.dark; // Variable déterminant si le thème sombre est actif.
    final bg     = isDark ? AppColors.darkSurface : AppColors.navy; // Couleur de fond selon le thème.
    final shadow = isDark // Couleur de l'ombre de la carte selon le thème.
        ? Colors.black.withValues(alpha: 0.4) // Ombre foncée pour thème sombre.
        : AppColors.navy.withValues(alpha: 0.2); // Ombre bleu nuit légère pour thème clair.

    return AnimatedContainer( // Conteneur avec transition fluide de couleurs.
      duration: const Duration(milliseconds: 350), // Durée d'animation des changements de thème.
      curve: Curves.easeInOutCubic, // Courbe d'animation fluide.
      width: double.infinity, // Prend toute la largeur.
      padding: const EdgeInsets.all(24), // Rembourrage interne spacieux.
      decoration: BoxDecoration( // Décoration de la carte.
        color: bg, // Couleur d'arrière-plan.
        borderRadius: BorderRadius.circular(28), // Bords très arrondis.
        border: isDark ? Border.all(color: AppColors.darkDivider, width: 1) : null, // Bordure subtile uniquement en mode sombre.
        boxShadow: [BoxShadow(color: shadow, blurRadius: 20, offset: const Offset(0, 10))], // Ombre portée pour l'effet de profondeur.
      ), // Fin de BoxDecoration.
      child: Column( // Colonne interne de la carte.
        crossAxisAlignment: CrossAxisAlignment.start, // Alignement des éléments à gauche.
        children: [ // Liste des éléments internes.
          Row( // Première ligne (Tag).
            children: [ // Enfants de la rangée.
              Text( // Mot de bienvenue.
                "teacher.welcome".tr(), // Mis en majuscules et traduit.
                style: const TextStyle(color: Colors.white60, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold), // Style du texte, couleur claire.
              ), // Fin du Text.
              const Spacer(), // Pousse l'icône complètement à droite.
              const Icon(Icons.school_rounded, color: Colors.white54, size: 16), // Icône académique discrète.
            ], // Fin de Row.
          ), // Fin de la ligne.
          const SizedBox(height: 12), // Espacement vertical.
          Text( // Message principal.
            "teacher.welcomeDesc".tr(), // Texte d'accroche traduit pour les professeurs.
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, height: 1.2), // Texte blanc imposant.
            maxLines: 2, // Limite à 2 lignes maximum.
          ), // Fin Text.
          const SizedBox(height: 18), // Espace avant l'étiquette informative.
          Container( // Badge d'information visuel.
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7), // Espacements du badge.
            decoration: BoxDecoration( // Décoration du badge.
              color: Colors.white.withValues(alpha: 0.10), // Fond très transparent sur base blanche.
              borderRadius: BorderRadius.circular(12), // Coins arrondis.
            ), // Fin BoxDecoration.
            child: Row( // Contenu du badge.
              mainAxisSize: MainAxisSize.min, // Prend juste la taille nécessaire.
              children: [ // Icône et texte du badge.
                const Icon(Icons.info_outline_rounded, color: AppColors.accentBlue, size: 15), // Petite icône info bleue.
                const SizedBox(width: 6), // Petit espace.
                Text( // Texte du badge.
                  "teacher.readyForToday".tr(), // Mot d'encouragement/statut traduit.
                  style: const TextStyle(color: AppColors.accentBlue, fontSize: 12, fontWeight: FontWeight.bold), // Texte coloré et gras.
                ), // Fin de Text.
              ], // Fin enfants Row.
            ), // Fin de Row.
          ), // Fin du Container.
        ], // Fin enfants Column.
      ), // Fin de la Column interne.
    ); // Fin AnimatedContainer.
  } // Fin méthode.
} // Fin de la classe.
