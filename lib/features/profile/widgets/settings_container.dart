import 'package:flutter/material.dart'; // Importation du framework Flutter pour la création d'interface.
import '../../../core/theme/app_colors.dart'; // Importation de la palette de couleurs.

/// Un widget conteneur stylisé utilisé dans les paramètres du profil (Identity Hub).
/// Il regroupe visuellement une liste de widgets enfants [children] (généralement des [SettingsTile])
/// avec un fond commun, des coins arrondis et des séparateurs entre chaque élément.
class SettingsContainer extends StatelessWidget { // Déclaration de la classe SettingsContainer sans état interne.
  final List<Widget> children; // Liste des widgets (lignes de paramètres) contenus.

  const SettingsContainer({super.key, required this.children}); // Constructeur nécessitant la liste des enfants.

  @override // Annotation de surcharge de la méthode build.
  Widget build(BuildContext context) { // Fonction construisant le rendu visuel.
    return AnimatedContainer( // Conteneur qui anime automatiquement ses changements (comme la couleur lors d'un changement de thème).
      duration: const Duration(milliseconds: 350), // Durée de l'animation de transition de couleur (350 ms).
      curve: Curves.easeInOutCubic, // Courbe d'accélération douce pour l'animation.
      decoration: BoxDecoration( // Application de styles visuels (fond, ombre, coins).
        color: AppColors.cardBg(context), // Couleur de fond adaptative (mode sombre/clair).
        borderRadius: BorderRadius.circular(20), // Coins très arrondis avec un rayon de 20.
        boxShadow: [ // Liste des ombres portées du conteneur.
          BoxShadow(color: AppColors.shadowColor(context), blurRadius: 10, offset: const Offset(0, 4)) // Ombre douce tombant vers le bas pour l'effet de surélévation.
        ], // Fin de la liste d'ombres.
      ), // Fin de la décoration.
      child: Column( // Agencement vertical des éléments internes.
        children: children.asMap().entries.map((entry) { // Transformation de la liste d'enfants avec leur index.
          int index = entry.key; // Récupération de l'index courant.
          Widget child = entry.value; // Récupération du widget enfant courant.
          bool isLast = index == children.length - 1; // Vérification s'il s'agit du dernier élément de la liste.
          
          if (isLast) return child; // Si dernier élément, on l'affiche seul sans séparateur en dessous.
          return Column( // Si ce n'est pas le dernier, on l'enveloppe dans une sous-colonne.
            children: [ // Liste contenant l'élément et son séparateur.
              child, // L'élément lui-même (la ligne de paramètre).
              Divider(height: 1, thickness: 1, color: AppColors.dividerColor(context), indent: 56), // Ligne de séparation très fine, indentée pour s'aligner avec le texte (en passant l'icône).
            ], // Fin de la liste d'éléments de la sous-colonne.
          ); // Fin du retour de la sous-colonne.
        }).toList(), // Fin du mapping et conversion en liste finale.
      ), // Fin de la colonne principale.
    ); // Fin de AnimatedContainer.
  } // Fin de la méthode build.
} // Fin de la classe SettingsContainer.
