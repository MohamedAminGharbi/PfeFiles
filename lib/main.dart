import 'package:flutter/material.dart'; // Importation de la bibliothèque Flutter Material pour créer des composants visuels.
import 'package:google_fonts/google_fonts.dart'; // Importation du package Google Fonts pour utiliser des polices personnalisées.
import 'package:easy_localization/easy_localization.dart'; // Importation de Easy Localization pour gérer le multilinguisme.
import 'core/theme/app_colors.dart'; // Importation du fichier définissant les couleurs de l'application.
import 'core/theme/theme_provider.dart'; // Importation du fournisseur de thème pour gérer le basculement clair/sombre.
import 'features/auth/login_page.dart'; // Importation de la page de connexion, point d'entrée de la navigation.
import 'navigation/app_shell.dart'; // Importation de la coquille de l'application gérant la navigation principale.

void main() async { // Déclaration de la fonction principale asynchrone, point d'entrée de l'application Dart.
  WidgetsFlutterBinding.ensureInitialized(); // Initialisation des liaisons Flutter avec le moteur natif avant d'exécuter l'application.
  await EasyLocalization.ensureInitialized(); // Initialisation asynchrone des ressources de localisation avant le rendu de l'interface.

  runApp( // Lancement de l'application Flutter en l'attachant à l'arborescence des widgets.
    EasyLocalization( // Instanciation du widget EasyLocalization pour injecter les traductions dans le contexte.
      supportedLocales: const [Locale('en'), Locale('fr'), Locale('ar')], // Définition des langues supportées (anglais, français, arabe).
      path: 'assets/translations', // Spécification du chemin d'accès aux fichiers de traduction JSON.
      fallbackLocale: const Locale('en'), // Définition de l'anglais comme langue de secours si la langue système n'est pas supportée.
      startLocale: const Locale('en'), // Définition explicite de l'anglais comme langue par défaut au démarrage.
      child: const IsetPortalApp(), // Injection du widget racine de l'application (IsetPortalApp) comme enfant.
    ), // Fermeture de l'instanciation du widget EasyLocalization.
  ); // Fin de l'appel à la fonction runApp.
} // Fermeture du bloc de la fonction principale main.

class IsetPortalApp extends StatefulWidget { // Déclaration de la classe IsetPortalApp qui hérite de StatefulWidget.
  const IsetPortalApp({super.key}); // Constructeur constant de la classe, avec transfert de la clé au parent.

  @override // Annotation indiquant que la méthode surcharge celle de la classe parente StatefulWidget.
  State<IsetPortalApp> createState() => _IsetPortalAppState(); // Création et retour de l'état associé au widget IsetPortalApp.
} // Fermeture de la définition de la classe IsetPortalApp.

class _IsetPortalAppState extends State<IsetPortalApp> { // Déclaration de la classe d'état privée pour gérer le cycle de vie de IsetPortalApp.
  void _onThemeChanged() { // Déclaration de la méthode callback appelée lorsque le thème de l'application change.
    setState(() {}); // Déclenchement d'une reconstruction complète de l'interface utilisateur pour appliquer le nouveau thème.
  } // Fermeture de la méthode _onThemeChanged.

  @override // Annotation indiquant la surcharge de la méthode initState de la classe parente State.
  void initState() { // Surcharge de la méthode initState pour initialiser l'état lors de la première création.
    super.initState(); // Appel obligatoire de l'implémentation initState de la classe parente.
    themeProvider.addListener(_onThemeChanged); // Ajout d'un écouteur sur le themeProvider global pour réagir aux changements de thème.
  } // Fermeture de la méthode initState.

  @override // Annotation indiquant la surcharge de la méthode dispose de la classe parente State.
  void dispose() { // Surcharge de la méthode dispose pour nettoyer les ressources lorsque le widget est définitivement détruit.
    themeProvider.removeListener(_onThemeChanged); // Suppression de l'écouteur sur themeProvider pour éviter les fuites de mémoire.
    super.dispose(); // Appel obligatoire de la méthode dispose de la classe parente.
  } // Fermeture de la méthode dispose.

  @override // Annotation indiquant la surcharge de la méthode build chargée de construire l'interface.
  Widget build(BuildContext context) { // Définition de la méthode build recevant le contexte actuel.
    return MaterialApp( // Renvoie d'un widget MaterialApp configurant les fondations globales de l'application.
      debugShowCheckedModeBanner: false, // Désactivation de l'affichage de la bannière rouge de débogage en haut à droite.
      title: 'ISET Portal', // Définition du titre de l'application, utilisé notamment dans le gestionnaire de tâches du système.
      
      localizationsDelegates: context.localizationDelegates, // Injection des délégués de localisation générés par EasyLocalization.
      supportedLocales: context.supportedLocales, // Transmission de la liste des paramètres régionaux supportés par l'application.
      locale: context.locale, // Liaison de la locale actuelle pour garantir la mise à jour dynamique des textes.

      themeMode: themeProvider.themeMode, // Association du mode de thème (clair, sombre, ou système) à la valeur actuelle du themeProvider.
      themeAnimationDuration: Duration.zero, // Annulation de la durée d'animation du thème pour un basculement instantané sans transition.

      theme: ThemeData( // Création et configuration de l'objet ThemeData représentant le thème clair.
        useMaterial3: true, // Activation expresse des composants et du design Material 3 (Material You).
        brightness: Brightness.light, // Fixation explicite de la luminosité générale du thème à claire.
        scaffoldBackgroundColor: AppColors.slateBg, // Attribution de la couleur de fond slateBg pour les Scaffolds (écrans principaux).
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.navy), // Génération automatique d'un schéma de couleurs complet basé sur la couleur navy.
        textTheme: GoogleFonts.plusJakartaSansTextTheme(), // Application globale de la police Plus Jakarta Sans à toutes les typographies standards.
        appBarTheme: const AppBarTheme( // Définition d'un sous-thème dédié spécifiquement à toutes les barres d'application (AppBar).
          backgroundColor: Colors.white, // Imposition d'un fond blanc pur pour les barres d'application en thème clair.
          foregroundColor: AppColors.textMain, // Affectation de la couleur principale du texte aux titres et icônes des barres d'application.
          elevation: 0, // Suppression totale de l'ombre portée (élévation) des barres d'application pour un aspect plat.
          surfaceTintColor: Colors.transparent, // Neutralisation de la teinte de surface introduite par Material 3 pour garder des couleurs pures.
        ), // Fermeture de la définition de l'AppBarTheme.
        cardColor: Colors.white, // Configuration du blanc comme couleur de base pour tous les widgets Card en mode clair.
        dividerColor: Colors.grey.withValues(alpha: 0.1), // Définition d'un gris très transparent (10%) pour la couleur des séparateurs.
        dialogTheme: const DialogThemeData( // Définition du sous-thème spécifique régissant l'apparence des boîtes de dialogue.
          backgroundColor: Colors.white, // Imposition du blanc comme couleur d'arrière-plan des pop-ups et dialogues.
        ), // Fermeture de la définition du DialogThemeData.
        pageTransitionsTheme: const PageTransitionsTheme( // Configuration du thème définissant les animations de navigation entre les écrans.
          builders: { // Ouverture du dictionnaire mappant chaque plateforme à son constructeur de transition.
            TargetPlatform.android: CupertinoPageTransitionsBuilder(), // Forçage de l'animation de glissement type iOS (Cupertino) sur les appareils Android.
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(), // Confirmation de l'animation de glissement type iOS sur les appareils Apple.
          }, // Fermeture du dictionnaire des constructeurs de transition de page.
        ), // Fermeture du sous-thème PageTransitionsTheme pour le mode clair.
      ), // Fin de la configuration globale du paramètre theme (clair).

      darkTheme: ThemeData( // Création et configuration détaillée de l'objet ThemeData pour le thème sombre.
        useMaterial3: true, // Activation de la charte de design Material 3 pour la cohérence visuelle.
        brightness: Brightness.dark, // Imposition explicite de la luminosité sombre pour adapter les composants standards.
        scaffoldBackgroundColor: AppColors.darkBg, // Utilisation de la constante darkBg pour teinter l'arrière-plan des écrans en mode sombre.
        colorScheme: ColorScheme.fromSeed( // Génération d'une palette de couleurs harmonisée spécifiquement pour le mode sombre.
          seedColor: AppColors.accentBlue, // Utilisation de la couleur accentBlue comme teinte fondatrice de la palette.
          brightness: Brightness.dark, // Indication au générateur que la palette doit être optimisée pour des fonds sombres.
          surface: AppColors.darkSurface, // Spécification d'une couleur personnalisée pour les surfaces (cartes, modals, etc.).
        ), // Fin de l'appel à ColorScheme.fromSeed pour le thème sombre.
        textTheme: GoogleFonts.plusJakartaSansTextTheme( // Instanciation d'un thème typographique Plus Jakarta Sans.
          ThemeData(brightness: Brightness.dark).textTheme, // Fusion avec le thème de texte sombre par défaut pour préserver les contrastes corrects.
        ), // Fin de la définition du textTheme sombre.
        appBarTheme: const AppBarTheme( // Configuration de l'apparence des barres d'application sous le thème sombre.
          backgroundColor: AppColors.darkSurface, // Définition d'un fond de surface sombre pour distinguer les AppBar.
          foregroundColor: AppColors.darkTextMain, // Coloration claire (darkTextMain) pour garantir la lisibilité du texte de l'AppBar.
          elevation: 0, // Maintien d'un design plat sans ombre sous l'AppBar, même en mode sombre.
          surfaceTintColor: Colors.transparent, // Désactivation de l'altération de la couleur de surface par l'élévation (Material 3).
          iconTheme: IconThemeData(color: AppColors.darkTextMain), // Application stricte d'une couleur claire pour les boutons et icônes d'AppBar.
        ), // Fermeture du bloc configurant AppBarTheme.
        cardColor: AppColors.darkCard, // Assignation d'une teinte de carte sombre spécifique (darkCard) aux widgets Card.
        dividerColor: AppColors.darkDivider, // Assignation d'une couleur dédiée aux filets séparateurs pour rester visibles sans éblouir.
        dialogTheme: const DialogThemeData( // Paramétrage de l'apparence des fenêtres modales sous le thème sombre.
          backgroundColor: AppColors.darkCard, // Remplissage du fond des dialogues avec la couleur sombre des cartes.
        ), // Clôture de la définition de DialogThemeData.
        listTileTheme: const ListTileThemeData( // Définition du style commun à toutes les lignes de listes (ListTile).
          textColor: AppColors.darkTextMain, // Coloration claire du texte pour un fort contraste sur le fond sombre.
          iconColor: AppColors.darkTextMuted, // Utilisation d'une couleur plus discrète pour les icônes accompagnant le texte.
        ), // Clôture de la définition de ListTileThemeData.
        switchTheme: SwitchThemeData( // Paramétrage du style visuel des boutons bascules (Switch).
          thumbColor: WidgetStateProperty.resolveWith((states) { // Résolution dynamique de la couleur du curseur mobile du Switch selon son état interactif.
            if (states.contains(WidgetState.selected)) return AppColors.accentBlue; // Retourne le bleu d'accentuation si le commutateur est activé.
            return AppColors.darkTextMuted; // Retourne une couleur neutre assombrie si le commutateur est désactivé.
          }), // Fin de la fonction définissant thumbColor.
          trackColor: WidgetStateProperty.resolveWith((states) { // Résolution dynamique de la couleur de la piste (fond) du Switch selon l'état.
            if (states.contains(WidgetState.selected)) return AppColors.accentBlue.withValues(alpha: 0.4); // Retourne un bleu translucide (40%) si activé.
            return AppColors.darkDivider; // Retourne la couleur des séparateurs pour illustrer l'état inactif.
          }), // Fin de la fonction définissant trackColor.
        ), // Fermeture de la configuration de SwitchThemeData.
        pageTransitionsTheme: const PageTransitionsTheme( // Implémentation du système d'animation de transition de pages pour le mode sombre.
          builders: { // Ouverture de la table associant plateforme et type d'animation de transition.
            TargetPlatform.android: CupertinoPageTransitionsBuilder(), // Paramétrage de la transition glissante (Cupertino) pour Android.
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(), // Paramétrage de la même transition glissante pour iOS afin d'unifier l'UX.
          }, // Clôture du dictionnaire de transitions.
        ), // Clôture du bloc PageTransitionsTheme pour le mode sombre.
      ), // Fin de la configuration totale de la propriété darkTheme.
      home: const LoginPage(), // Définition du composant LoginPage comme l'interface affichée par défaut au démarrage de l'application.
    ); // Fermeture de la construction et du renvoi du MaterialApp.
  } // Fermeture du bloc de la méthode build.
} // Fermeture de l'accolade concluant la classe d'état _IsetPortalAppState.