import 'package:flutter/material.dart'; // Importation du framework matériel Flutter.
import 'package:easy_localization/easy_localization.dart'; // Importation pour la traduction.
import '../theme/app_colors.dart'; // Importation des couleurs du thème.

/// Builds a generic placeholder page used for features that are pending or "Coming Soon". // Documentation : Construit une page générique pour les fonctionnalités "Bientôt disponibles".
/// It displays an [icon] and a [subtitle] in the center of the screen, along with an [AppBar] containing the [title]. // Documentation : Affiche une icône, un sous-titre et une barre d'application.
Widget buildPlaceholderPage(String title, IconData icon, Color color, String subtitle) { // Déclaration de la fonction avec ses paramètres.
  return Builder( // Utilisation d'un Builder pour obtenir un contexte propre.
    builder: (context) { // Fonction constructeur du Builder.
      return Scaffold( // Structure de base de la page.
        appBar: AppBar( // En-tête de la page.
          title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.headerText(context))), // Titre en gras avec couleur adaptative.
          centerTitle: true, // Centrage du titre.
          elevation: 0, // Suppression de l'ombre de la barre.
          iconTheme: IconThemeData(color: AppColors.headerText(context)), // Thème des icônes de la barre.
        ), // Fin AppBar.
        body: Center( // Centrage du contenu principal.
          child: Column( // Agencement vertical des éléments.
            mainAxisAlignment: MainAxisAlignment.center, // Alignement vertical au centre.
            children: [ // Liste des widgets enfants.
              Icon(icon, size: 80, color: color.withValues(alpha: 0.5)), // Icône principale de grande taille, semi-transparente.
              const SizedBox(height: 20), // Espacement de 20 pixels.
              Text(subtitle, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.headerText(context))), // Sous-titre textuel.
              const SizedBox(height: 10), // Espacement de 10 pixels.
              Text("common.comingSoon".tr(), style: TextStyle(color: AppColors.mutedText(context))), // Texte "Bientôt disponible" traduit.
            ], // Fin de la liste d'enfants.
          ), // Fin Column.
        ), // Fin Center.
      ); // Fin Scaffold.
    }, // Fin de la fonction builder.
  ); // Fin Builder.
} // Fin de la fonction buildPlaceholderPage.
