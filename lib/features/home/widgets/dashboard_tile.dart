import 'package:flutter/material.dart'; // Importe le toolkit UI Flutter.
import '../../../core/theme/app_colors.dart'; // Couleurs du projet.

/// A clickable tile widget used in the dashboard grid. // Documentation : Widget de tuile cliquable utilisé dans la grille du tableau de bord.
/// It displays an [icon] and a [title] with a specific [color], // Documentation : Affiche une icône et un titre avec une couleur spécifique,
/// and navigates to the provided [page] when tapped. // Documentation : et navigue vers la page fournie au clic.
class DashboardTile extends StatelessWidget { // Déclaration de la classe de la tuile.
  final String title; // Titre de la tuile.
  final IconData icon; // Icône de la tuile.
  final Color color; // Couleur principale de la tuile (icône et fond d'icône).
  final Widget? page; // Page de destination (optionnelle).

  const DashboardTile({ // Constructeur.
    super.key, // Clé de widget.
    required this.title, // Titre requis.
    required this.icon, // Icône requise.
    required this.color, // Couleur requise.
    this.page, // Page optionnelle.
  }); // Fin constructeur.

  @override // Surcharge build.
  Widget build(BuildContext context) { // Fonction de dessin.
    return GestureDetector( // Détecteur de gestes tactiles.
      onTap: () { // Action au clic.
        if (page != null) { // Si une page est définie.
          Navigator.push(context, MaterialPageRoute(builder: (context) => page!)); // Navigue vers cette page.
        } // Fin if.
      }, // Fin onTap.
      child: AnimatedContainer( // Conteneur avec animation implicite.
        duration: const Duration(milliseconds: 350), // Durée de l'animation de thème.
        curve: Curves.easeInOutCubic, // Courbe d'animation.
        padding: const EdgeInsets.all(15), // Rembourrage interne.
        decoration: BoxDecoration( // Décoration de la boîte.
          color: AppColors.cardBg(context), // Fond de carte adaptatif.
          borderRadius: BorderRadius.circular(22), // Coins arrondis.
          border: Border.all(color: AppColors.borderColor(context), width: 1), // Bordure légère.
          boxShadow: [ // Ombre portée.
            BoxShadow(color: AppColors.shadowColor(context), blurRadius: 10, offset: const Offset(0, 4)) // Ombre orientée vers le bas.
          ], // Fin liste ombres.
        ), // Fin décoration.
        child: Column( // Colonne d'alignement.
          crossAxisAlignment: CrossAxisAlignment.start, // Aligne à gauche.
          mainAxisAlignment: MainAxisAlignment.spaceBetween, // Espace maximal entre l'icône et le texte.
          children: [ // Enfants de la colonne.
            Container( // Conteneur pour le fond de l'icône.
              padding: const EdgeInsets.all(8), // Marges internes autour de l'icône.
              decoration: BoxDecoration( // Décoration de l'icône.
                color: color.withValues(alpha: 0.1), // Couleur avec forte transparence.
                borderRadius: BorderRadius.circular(12), // Coins légèrement arrondis.
              ), // Fin de BoxDecoration.
              child: Icon(icon, color: color, size: 24), // Icône elle-même.
            ), // Fin du conteneur icône.
            AnimatedDefaultTextStyle( // Animation du texte lors d'un changement de thème.
              duration: const Duration(milliseconds: 350), // Durée.
              curve: Curves.easeInOutCubic, // Courbe.
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.headerText(context)), // Style de texte adaptatif.
              child: Text(title), // Texte du titre.
            ), // Fin texte animé.
          ], // Fin enfants.
        ), // Fin colonne.
      ), // Fin conteneur.
    ); // Fin détecteur de gestes.
  } // Fin méthode.
} // Fin classe.
