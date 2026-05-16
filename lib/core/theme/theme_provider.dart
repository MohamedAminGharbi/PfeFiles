import 'package:flutter/material.dart'; // Importation de la bibliothèque Flutter Material pour utiliser les composants d'interface.

class ThemeProvider extends ChangeNotifier { // Déclaration de la classe ThemeProvider qui gère l'état du thème et notifie ses auditeurs.
  ThemeMode _themeMode = ThemeMode.system; // Déclaration d'une variable privée pour stocker le mode de thème actuel, initialisé sur le thème du système.

  ThemeMode get themeMode => _themeMode; // Définition d'un accesseur public (getter) pour lire la valeur du mode de thème actuel.

  bool get isDark { // Définition d'un accesseur public (getter) retournant un booléen pour savoir si le mode sombre est actif.
    if (_themeMode == ThemeMode.system) { // Vérification si le mode de thème actuel est réglé sur celui du système.
      return WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark; // Retourne vrai si la luminosité du système sous-jacent est sombre.
    } // Fermeture du bloc conditionnel de vérification du thème système.
    return _themeMode == ThemeMode.dark; // Retourne vrai si le mode de thème manuel est défini explicitement sur sombre.
  } // Fermeture de l'accesseur isDark.

  void toggleTheme(bool dark) { // Déclaration d'une méthode publique pour basculer manuellement entre le thème clair et sombre.
    _themeMode = dark ? ThemeMode.dark : ThemeMode.light; // Affectation du nouveau mode de thème selon le paramètre booléen fourni.
    notifyListeners(); // Appel de la méthode notifyListeners pour informer tous les widgets abonnés qu'ils doivent se redessiner.
  } // Fermeture de la méthode toggleTheme.
} // Fermeture de la classe ThemeProvider.

final themeProvider = ThemeProvider(); // Instanciation d'un objet singleton global themeProvider utilisé dans toute l'application.
