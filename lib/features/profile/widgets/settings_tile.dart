import 'package:flutter/material.dart'; // Importation de la base des composants graphiques de Flutter.
import '../../../core/theme/app_colors.dart'; // Accès aux couleurs centralisées de l'application.

/// Un composant réutilisable [ListTile] personnalisé, spécifiquement stylisé pour les écrans de profil et paramètres.
/// Il propose une mise en page cohérente avec une icône de début dans un conteneur stylisé,
/// un widget de fin optionnel, et une flèche de navigation optionnelle.
class SettingsTile extends StatelessWidget { // Déclaration de la classe de tuile de paramètre (sans état).
  final IconData icon; // Variable finale définissant l'icône à afficher.
  final String title; // Variable finale définissant le texte principal.
  final Color iconColor; // Variable finale définissant la couleur de fond de l'icône.
  final Widget? trailing; // Widget optionnel à la fin de la ligne (remplaçant la flèche par défaut).
  final String? trailingText; // Texte optionnel avant la flèche de fin.
  final bool hideArrow; // Booléen permettant de forcer la disparition de la flèche droite.
  final Color? textColor; // Couleur optionnelle forçant la teinte du texte.
  final VoidCallback? onTap; // Fonction exécutée lorsque l'utilisateur tape sur la tuile.

  const SettingsTile({ // Constructeur de la classe SettingsTile.
    super.key, // Clé de widget.
    required this.icon, // L'icône est obligatoire.
    required this.title, // Le titre est obligatoire.
    required this.iconColor, // La couleur de l'icône est obligatoire.
    this.trailing, // Widget de fin facultatif.
    this.trailingText, // Texte de fin facultatif.
    this.hideArrow = false, // Par défaut, la flèche s'affiche.
    this.textColor, // Couleur du texte facultative.
    this.onTap, // Action facultative.
  }); // Fin du constructeur.

  @override // Surcharge du rendu de l'interface.
  Widget build(BuildContext context) { // Fonction construisant le rendu de la tuile.
    return ListTile( // Retourne un widget ListTile standard de Flutter, mais hautement personnalisé.
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), // Marges internes pour espacer le contenu des bords.
      leading: Container( // Widget de tête (l'icône encadrée).
        padding: const EdgeInsets.all(8), // Remplissage intérieur du conteneur de l'icône.
        decoration: BoxDecoration( // Style visuel du conteneur.
          color: iconColor.withValues(alpha: 0.1), // Le fond de l'icône utilise la couleur de l'icône avec une très forte transparence (10% d'opacité).
          borderRadius: BorderRadius.circular(10), // Coins arrondis à 10px pour le fond de l'icône.
        ), // Fin de la décoration de l'icône.
        child: Icon(icon, color: iconColor, size: 20), // Affichage de l'icône elle-même avec sa couleur pleine et une taille de 20.
      ), // Fin du widget Container de l'icône (leading).
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: textColor ?? AppColors.mainText(context))), // Titre affiché en semi-gras, taille 15, avec couleur personnalisée ou par défaut adaptative.
      trailing: trailing ?? (hideArrow // Élément de queue : s'il est fourni on l'utilise, sinon on vérifie si la flèche est cachée.
          ? null // Si flèche cachée, aucun widget de queue.
          : Row( // Si on affiche la flèche, on crée une rangée pour pouvoir ajouter le texte facultatif devant.
              mainAxisSize: MainAxisSize.min, // La ligne prend le minimum d'espace horizontal possible.
              children: [ // Liste des widgets enfants de queue.
                if (trailingText != null) Text(trailingText!, style: TextStyle(color: AppColors.mutedText(context), fontSize: 13)), // Affichage du texte de queue (ex: "Activé") si présent.
                if (trailingText != null) const SizedBox(width: 8), // Petit espace de séparation si le texte est présent.
                Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.mutedText(context)), // Icône de flèche iOS pour indiquer une action possible, colorée en gris discret.
              ], // Fin de la liste d'enfants du widget trailing.
            )), // Fin du bloc conditionnel pour le trailing.
      onTap: onTap, // Branchement de la fonction de clic définie lors de la création de la tuile.
    ); // Fin de ListTile.
  } // Fin de build.
} // Fin de SettingsTile.
