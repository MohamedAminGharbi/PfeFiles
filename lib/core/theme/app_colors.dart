import 'package:flutter/material.dart'; // Importation du package matériel de Flutter pour utiliser les composants d'interface utilisateur.

class AppColors { // Déclaration de la classe centralisée contenant les palettes de couleurs pour l'application entière.
  static const Color navy = Color(0xFF0F172A); // Déclaration d'une constante de couleur "navy" (bleu marine) utilisée en mode clair.
  static const Color slateBg = Color(0xFFF8FAFC); // Déclaration d'une constante de couleur "slateBg" pour l'arrière-plan principal en mode clair.
  static const Color accentBlue = Color(0xFF3B82F6); // Déclaration d'une constante "accentBlue" pour mettre en évidence les éléments interactifs.
  static const Color textMain = Color(0xFF1E293B); // Déclaration d'une constante "textMain" pour la couleur du texte principal en mode clair.
  static const Color textMuted = Color(0xFF64748B); // Déclaration d'une constante "textMuted" pour la couleur du texte secondaire en mode clair.

  static const Color tileGreen = Color(0xFF10B981); // Déclaration d'une constante "tileGreen" pour la couleur des tuiles de succès ou de type vert.
  static const Color tileOrange = Color(0xFFF59E0B); // Déclaration d'une constante "tileOrange" pour la couleur des tuiles d'avertissement ou orange.
  static const Color tileRed = Color(0xFFEF4444); // Déclaration d'une constante "tileRed" pour la couleur des tuiles d'erreur ou rouge.
  static const Color tilePurple = Color(0xFF8B5CF6); // Déclaration d'une constante "tilePurple" pour des éléments spécifiques de couleur violette.

  static const Color darkBg = Color(0xFF0B1120); // Déclaration d'une constante "darkBg" pour l'arrière-plan principal utilisé en mode sombre.
  static const Color darkSurface = Color(0xFF151D2E); // Déclaration d'une constante "darkSurface" pour la surface des composants en mode sombre.
  static const Color darkCard = Color(0xFF1A2332); // Déclaration d'une constante "darkCard" pour le fond des cartes en mode sombre.
  static const Color darkDivider = Color(0xFF243044); // Déclaration d'une constante "darkDivider" pour la ligne séparatrice en mode sombre.
  static const Color darkTextMain = Color(0xFFE2E8F0); // Déclaration d'une constante "darkTextMain" pour le texte principal en mode sombre.
  static const Color darkTextMuted = Color(0xFF94A3B8); // Déclaration d'une constante "darkTextMuted" pour le texte secondaire en mode sombre.

  static bool _isDark(BuildContext context) => // Définition d'une méthode privée permettant de vérifier si le thème actuel est le mode sombre.
      Theme.of(context).brightness == Brightness.dark; // Retourne vrai si la luminosité du thème dans le contexte correspond au mode sombre.

  static Color cardBg(BuildContext context) => // Définition d'une méthode publique pour obtenir la couleur de fond des cartes.
      _isDark(context) ? darkCard : Colors.white; // Retourne "darkCard" si le mode sombre est actif, sinon retourne la couleur blanche.

  static Color scaffoldBg(BuildContext context) => // Définition d'une méthode publique pour obtenir la couleur de fond de l'échafaudage.
      _isDark(context) ? darkBg : slateBg; // Retourne "darkBg" en mode sombre, sinon retourne la couleur "slateBg" du mode clair.

  static Color surfaceBg(BuildContext context) => // Définition d'une méthode publique pour obtenir la couleur de fond des surfaces.
      _isDark(context) ? darkSurface : Colors.white; // Retourne "darkSurface" en mode sombre, sinon retourne la couleur blanche du mode clair.

  static Color mainText(BuildContext context) => // Définition d'une méthode publique pour obtenir la couleur principale du texte.
      _isDark(context) ? darkTextMain : textMain; // Retourne "darkTextMain" en mode sombre, sinon retourne "textMain" du mode clair.

  static Color mutedText(BuildContext context) => // Définition d'une méthode publique pour obtenir la couleur atténuée (secondaire) du texte.
      _isDark(context) ? darkTextMuted : textMuted; // Retourne "darkTextMuted" en mode sombre, sinon retourne "textMuted" du mode clair.

  static Color headerText(BuildContext context) => // Définition d'une méthode publique pour obtenir la couleur du texte des en-têtes.
      _isDark(context) ? Colors.white : navy; // Retourne le blanc en mode sombre, sinon retourne "navy" pour le mode clair.

  static Color dividerColor(BuildContext context) => // Définition d'une méthode publique pour obtenir la couleur des éléments séparateurs.
      _isDark(context) ? darkDivider : Colors.grey.withValues(alpha: 0.1); // Retourne "darkDivider" en sombre, sinon un gris avec 10% d'opacité.

  static Color navBarBg(BuildContext context) => // Définition d'une méthode publique pour obtenir la couleur de la barre de navigation.
      _isDark(context) ? darkSurface : navy; // Retourne "darkSurface" en mode sombre, sinon retourne "navy" pour le mode clair.

  static Color shadowColor(BuildContext context) => // Définition d'une méthode publique pour obtenir la couleur de l'ombre portée des éléments.
      _isDark(context) ? Colors.black.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.02); // Retourne une ombre noire à 30% en sombre, sinon 2% en clair.

  static Color borderColor(BuildContext context) => // Définition d'une méthode publique pour obtenir la couleur des bordures d'éléments.
      _isDark(context) ? darkDivider : Colors.black.withValues(alpha: 0.04); // Retourne "darkDivider" en sombre, sinon un noir avec 4% d'opacité.
} // Symbole d'accolade de fermeture pour marquer la fin de la classe AppColors.
