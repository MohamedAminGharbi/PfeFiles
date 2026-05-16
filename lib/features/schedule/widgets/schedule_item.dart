import 'package:flutter/material.dart'; // Importation du framework Flutter.
import '../../../core/theme/app_colors.dart'; // Importation des couleurs du thème.

/// A custom widget representing a single class or event item within the user's schedule. // Documentation : Composant pour un cours ou événement.
/// It displays the event's start time, subject, room, type (e.g., Lecture, TD, TP), // Documentation : Affiche l'heure, matière, salle, type.
/// and uses a designated color to visually distinguish different subjects or types. // Documentation : Utilise une couleur pour différencier.
class ScheduleItem extends StatelessWidget { // Déclaration du widget sans état.
  final String time; // Heure du cours.
  final String subject; // Nom de la matière.
  final String room; // Salle de classe.
  final String type; // Type de cours (TD, TP...).
  final Color color; // Couleur associée.

  const ScheduleItem({ // Constructeur.
    super.key, // Clé.
    required this.time, // Paramètre requis.
    required this.subject, // Paramètre requis.
    required this.room, // Paramètre requis.
    required this.type, // Paramètre requis.
    required this.color, // Paramètre requis.
  }); // Fin du constructeur.

  @override // Surcharge build.
  Widget build(BuildContext context) { // Fonction de construction d'UI.
    return IntrinsicHeight( // Ajuste la hauteur en fonction des enfants.
      child: Row( // Ligne horizontale.
        children: [ // Enfants de la ligne.
          SizedBox( // Boîte de taille fixe pour l'heure.
            width: 60, // Largeur de 60 pixels.
            child: AnimatedDefaultTextStyle( // Animation du texte de l'heure.
              duration: const Duration(milliseconds: 350), // Durée de 350ms.
              curve: Curves.easeInOutCubic, // Courbe fluide.
              style: TextStyle(color: AppColors.mutedText(context), fontSize: 12, fontWeight: FontWeight.bold), // Style de l'heure.
              child: Text(time), // Affichage de la variable time.
            ), // Fin du texte animé.
          ), // Fin du SizedBox.
          Column( // Colonne pour la timeline visuelle.
            children: [ // Éléments graphiques.
              Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)), // Point coloré.
              Expanded(child: Container(width: 2, color: color.withValues(alpha: 0.2))), // Ligne verticale (tige).
            ], // Fin enfants Column.
          ), // Fin Column timeline.
          const SizedBox(width: 20), // Espace avant la carte.
          Expanded( // La carte du cours s'étend sur le reste de la largeur.
            child: AnimatedContainer( // Conteneur de carte avec animations.
              duration: const Duration(milliseconds: 350), // Durée d'animation.
              curve: Curves.easeInOutCubic, // Courbe d'animation.
              margin: const EdgeInsets.only(bottom: 20), // Marge en bas pour espacer les cours.
              padding: const EdgeInsets.all(16), // Espacement interne.
              decoration: BoxDecoration( // Décoration de la carte.
                color: AppColors.cardBg(context), // Couleur de fond.
                borderRadius: BorderRadius.circular(20), // Coins arrondis.
                boxShadow: [BoxShadow(color: AppColors.shadowColor(context), blurRadius: 10)], // Ombre.
              ), // Fin BoxDecoration.
              child: Column( // Colonne des infos dans la carte.
                crossAxisAlignment: CrossAxisAlignment.start, // Alignement à gauche.
                children: [ // Lignes d'informations.
                  Row( // Première ligne (Matière + Type).
                    mainAxisAlignment: MainAxisAlignment.spaceBetween, // Espacement maximal.
                    children: [ // Textes de la première ligne.
                      Flexible( // Rend le texte flexible s'il est trop long.
                        child: AnimatedDefaultTextStyle( // Animation du nom de matière.
                          duration: const Duration(milliseconds: 350), // 350ms.
                          curve: Curves.easeInOutCubic, // Courbe.
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.mainText(context)), // Style de texte.
                          child: Text(subject), // Affichage de la matière.
                        ), // Fin AnimatedDefaultTextStyle.
                      ), // Fin Flexible.
                      Container( // Badge pour le type de cours.
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), // Petites marges.
                        decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), // Fond teinté.
                        child: Text(type, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)), // Texte du type (TD/TP).
                      ), // Fin Container badge.
                    ], // Fin enfants Row.
                  ), // Fin Row matière.
                  const SizedBox(height: 6), // Espacement.
                  Row( // Ligne pour la salle.
                    children: [ // Icône et texte.
                      Icon(Icons.location_on_outlined, size: 14, color: AppColors.mutedText(context)), // Icône de position.
                      const SizedBox(width: 4), // Espace.
                      AnimatedDefaultTextStyle( // Animation du nom de salle.
                        duration: const Duration(milliseconds: 350), // 350ms.
                        curve: Curves.easeInOutCubic, // Courbe.
                        style: TextStyle(color: AppColors.mutedText(context), fontSize: 13), // Style texte gris.
                        child: Text(room), // Affichage de la salle.
                      ), // Fin AnimatedDefaultTextStyle.
                    ], // Fin enfants Row.
                  ), // Fin Row salle.
                ], // Fin enfants Column principale.
              ), // Fin Column principale.
            ), // Fin AnimatedContainer.
          ), // Fin Expanded.
        ], // Fin enfants Row globale.
      ), // Fin Row globale.
    ); // Fin IntrinsicHeight.
  } // Fin build.
} // Fin ScheduleItem.
