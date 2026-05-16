import 'package:flutter/material.dart'; // Importation de la bibliothèque Flutter.
import 'package:google_fonts/google_fonts.dart'; // Typographie personnalisée.
import '../../../core/theme/app_colors.dart'; // Couleurs du projet.

class TeacherStudentsPage extends StatelessWidget { // Page d'affichage des étudiants et du podium.
  const TeacherStudentsPage({super.key}); // Constructeur.

  @override // Surcharge.
  Widget build(BuildContext context) { // Rendu visuel.
    return Scaffold( // Structure d'écran.
      backgroundColor: AppColors.scaffoldBg(context), // Fond dynamique.
      appBar: AppBar( // En-tête de la page.
        title: Text( // Titre.
          "Mes Étudiants", // Nom de la page.
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.headerText(context)), // Style du texte.
        ), // Fin du widget de titre.
        backgroundColor: AppColors.cardBg(context), // Couleur de l'AppBar.
        iconTheme: IconThemeData(color: AppColors.headerText(context)), // Thème de l'icône de retour.
      ), // Fin AppBar.
      body: SingleChildScrollView( // Défilement vertical.
        padding: const EdgeInsets.all(16), // Espacement global.
        child: Column( // Colonne principale.
          crossAxisAlignment: CrossAxisAlignment.start, // Alignement gauche.
          children: [ // Liste des éléments de l'écran.
            Text("Top 3 de la promotion", style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.mainText(context))), // Titre de section Podium.
            const SizedBox(height: 16), // Espacement.
            _buildPodium(context), // Affichage du widget Podium personnalisé.
            const SizedBox(height: 30), // Séparateur vertical.
            Text("Liste par classes", style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.mainText(context))), // Titre de section Liste.
            const SizedBox(height: 16), // Espacement.
            _buildClassGroup(context, "DSI 2"), // Affichage des étudiants de DSI 2.
            const SizedBox(height: 16), // Espacement.
            _buildClassGroup(context, "RSI 2"), // Affichage des étudiants de RSI 2.
          ], // Fin de la liste des éléments.
        ), // Fin de la colonne.
      ), // Fin de SingleChildScrollView.
    ); // Fin de Scaffold.
  } // Fin du build.

  Widget _buildPodium(BuildContext context) { // Widget construisant le Top 3.
    return Row( // Disposition horizontale des podiums.
      mainAxisAlignment: MainAxisAlignment.spaceEvenly, // Espacement égal.
      crossAxisAlignment: CrossAxisAlignment.end, // Alignement par le bas.
      children: [ // Les trois marches.
        _buildPodiumStep(context, 2, "Ahmed M.", 14.5, const Color(0xFFC0C0C0), 100), // Deuxième place (Argent).
        _buildPodiumStep(context, 1, "Sarra B.", 16.2, const Color(0xFFFFD700), 130), // Première place (Or).
        _buildPodiumStep(context, 3, "Youssef T.", 13.8, const Color(0xFFCD7F32), 80), // Troisième place (Bronze).
      ], // Fin des marches.
    ); // Fin du Row podium.
  } // Fin méthode _buildPodium.

  Widget _buildPodiumStep(BuildContext context, int rank, String name, double score, Color color, double height) { // Widget individuel d'une marche de podium.
    return Column( // Empilement vertical (Avatar, Nom, Marche).
      mainAxisSize: MainAxisSize.min, // Taille minimale.
      children: [ // Éléments empilés.
        CircleAvatar( // Photo de profil de l'étudiant.
          radius: 24, // Taille moyenne.
          backgroundColor: color.withValues(alpha: 0.2), // Fond teinté.
          child: Text("$rank", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: color, fontSize: 18)), // Affichage du rang au lieu de l'image.
        ), // Fin de l'avatar.
        const SizedBox(height: 8), // Marge.
        Text(name, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.mainText(context))), // Nom de l'étudiant.
        Text("$score/20", style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.mutedText(context))), // Note moyenne.
        const SizedBox(height: 8), // Marge.
        Container( // Représentation de la marche physique.
          width: 80, // Largeur de la colonne.
          height: height, // Hauteur dynamique selon le rang.
          decoration: BoxDecoration( // Style 3D et couleur.
            color: color.withValues(alpha: 0.8), // Couleur de la médaille.
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)), // Arrondi en haut.
            boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 10, offset: const Offset(0, 5))], // Lueur colorée.
          ), // Fin de la décoration de la marche.
          child: Center( // Centrage du numéro.
            child: Text("$rank", style: GoogleFonts.plusJakartaSans(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white.withValues(alpha: 0.5))), // Grand chiffre stylisé en filigrane.
          ), // Fin du texte central.
        ), // Fin de la forme de marche.
      ], // Fin de la liste de composants d'une étape.
    ); // Fin de Column.
  } // Fin méthode _buildPodiumStep.

  Widget _buildClassGroup(BuildContext context, String className) { // Bloc affichant les étudiants par classe.
    return Column( // Colonne du groupe.
      crossAxisAlignment: CrossAxisAlignment.start, // Alignement gauche.
      children: [ // Titre de classe puis liste.
        Container( // Étiquette de classe.
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), // Aération interne.
          decoration: BoxDecoration( // Mise en forme de l'étiquette.
            color: AppColors.accentBlue.withValues(alpha: 0.1), // Couleur bleue translucide.
            borderRadius: BorderRadius.circular(8), // Bords arrondis.
          ), // Fin décoration.
          child: Text("Classe $className", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.accentBlue)), // Texte du groupe.
        ), // Fin de l'étiquette.
        const SizedBox(height: 10), // Espace.
        ListView.builder( // Liste des élèves (désactivée pour ne pas interférer avec le scroll global).
          shrinkWrap: true, // S'adapte à la taille des enfants.
          physics: const NeverScrollableScrollPhysics(), // Désactive le scroll de cette liste.
          itemCount: 3, // Nombre de faux étudiants.
          itemBuilder: (context, index) { // Générateur de tuiles étudiantes.
            return ListTile( // Ligne étudiant.
              contentPadding: EdgeInsets.zero, // Retire les marges inutiles.
              leading: CircleAvatar( // Photo ou initiale.
                backgroundColor: AppColors.tilePurple.withValues(alpha: 0.1), // Couleur pastelle.
                child: const Icon(Icons.person, color: AppColors.tilePurple), // Icône personne.
              ), // Fin du leading.
              title: Text("Étudiant ${index + 1}", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, color: AppColors.mainText(context))), // Nom de l'étudiant.
              subtitle: Text("Matricule: 123456$index", style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context))), // Info supplémentaire.
              trailing: IconButton( // Bouton de profil détaillé.
                icon: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.mutedText(context)), // Flèche miniature.
                onPressed: () {}, // Action future.
              ), // Fin du bouton.
            ); // Fin de ligne étudiante.
          }, // Fin constructeur item.
        ), // Fin liste classe.
      ], // Fin éléments de _buildClassGroup.
    ); // Fin de la colonne du groupe.
  } // Fin méthode _buildClassGroup.
} // Fin de la classe.
