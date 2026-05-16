import 'package:flutter/material.dart'; // Importation du framework matériel Flutter.
import '../../../core/theme/app_colors.dart'; // Importation des couleurs de l'application.

/// A custom list tile used within the [CommunityHub] to represent a single chat or group. // Documentation : Tuile personnalisée pour représenter un chat ou groupe.
/// Features a visually appealing [icon], [title], [subtitle], and an optional notification dot for unread messages. // Documentation : Affiche une icône, un titre, un sous-titre et un point de notification.
class ChatTile extends StatelessWidget { // Déclaration du composant d'interface sans état.
  final String title; // Titre du chat (ex: nom du salon).
  final String subtitle; // Sous-titre du chat (ex: dernier message).
  final IconData icon; // Icône associée au chat.
  final Color color; // Couleur dominante de la tuile.
  final bool hasUnread; // Booléen indiquant s'il y a des messages non lus.

  const ChatTile({ // Constructeur de ChatTile.
    super.key, // Clé parente.
    required this.title, // Titre obligatoire.
    required this.subtitle, // Sous-titre obligatoire.
    required this.icon, // Icône obligatoire.
    required this.color, // Couleur obligatoire.
    this.hasUnread = false, // Par défaut, pas de messages non lus.
  }); // Fin du constructeur.

  @override // Surcharge de la méthode build.
  Widget build(BuildContext context) { // Fonction de dessin de l'interface.
    return AnimatedContainer( // Conteneur avec animation fluide des propriétés.
      duration: const Duration(milliseconds: 350), // Durée de l'animation.
      curve: Curves.easeInOutCubic, // Courbe de transition fluide.
      margin: const EdgeInsets.only(bottom: 15), // Marge inférieure de 15 pixels.
      padding: const EdgeInsets.all(16), // Espacement interne de 16 pixels.
      decoration: BoxDecoration( // Style visuel du conteneur.
        color: AppColors.cardBg(context), // Fond de carte adaptatif.
        borderRadius: BorderRadius.circular(20), // Coins arrondis.
        boxShadow: [BoxShadow(color: AppColors.shadowColor(context), blurRadius: 10)], // Ombre portée douce.
      ), // Fin BoxDecoration.
      child: Row( // Agencement horizontal.
        children: [ // Liste des éléments de la ligne.
          CircleAvatar( // Cercle pour l'icône de profil.
            backgroundColor: color.withValues(alpha: 0.1), // Fond légèrement teinté de la couleur.
            child: Icon(icon, color: color, size: 20), // Icône centrée.
          ), // Fin CircleAvatar.
          const SizedBox(width: 15), // Espace horizontal.
          Expanded( // Extension pour prendre tout l'espace disponible.
            child: Column( // Empilement vertical du texte.
              crossAxisAlignment: CrossAxisAlignment.start, // Alignement à gauche.
              children: [ // Textes.
                AnimatedDefaultTextStyle( // Texte animé pour le titre.
                  duration: const Duration(milliseconds: 350), // Durée d'animation du style.
                  curve: Curves.easeInOutCubic, // Courbe d'animation.
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.mainText(context)), // Style du titre.
                  child: Text(title), // Titre du salon.
                ), // Fin AnimatedDefaultTextStyle.
                AnimatedDefaultTextStyle( // Texte animé pour le sous-titre.
                  duration: const Duration(milliseconds: 350), // Durée d'animation.
                  curve: Curves.easeInOutCubic, // Courbe.
                  style: TextStyle(color: AppColors.mutedText(context), fontSize: 12), // Style grisé.
                  child: Text(subtitle), // Sous-titre.
                ), // Fin AnimatedDefaultTextStyle.
              ], // Fin enfants Column.
            ), // Fin Column.
          ), // Fin Expanded.
          if (hasUnread) // S'il y a un message non lu.
            Container(width: 10, height: 10, decoration: const BoxDecoration(color: AppColors.tileRed, shape: BoxShape.circle)), // Point rouge de notification.
          Icon(Icons.chevron_right_rounded, color: AppColors.mutedText(context)), // Flèche chevron vers la droite.
        ], // Fin enfants Row.
      ), // Fin Row.
    ); // Fin AnimatedContainer.
  } // Fin méthode build.
} // Fin classe ChatTile.
