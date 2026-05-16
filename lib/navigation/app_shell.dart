import 'package:flutter/material.dart'; // Importation de la bibliothèque Flutter Material pour utiliser les composants visuels.
import 'package:curved_navigation_bar/curved_navigation_bar.dart'; // Importation du package curved_navigation_bar pour afficher une barre de navigation incurvée.
import '../core/theme/app_colors.dart'; // Importation de la classe AppColors contenant les constantes de couleur de l'application.
import '../features/home/home_horizon.dart'; // Importation de la page d'accueil de l'application (HomeHorizon).
import '../features/schedule/schedule_page.dart'; // Importation de la page d'emploi du temps (SchedulePage).
import '../features/community/community_hub.dart'; // Importation de la page de la communauté (CommunityHub).
import '../features/profile/identity_hub.dart'; // Importation de la page de profil utilisateur (IdentityHub).
import '../features/study_buddy/screens/study_buddy_screen.dart'; // Importation de la page de l'assistant d'étude (StudyBuddyScreen).

class AppShell extends StatefulWidget { // Déclaration de la classe AppShell, qui est un widget avec état servant de coquille principale.
  const AppShell({super.key}); // Constructeur constant de AppShell, passant la clé au constructeur parent.

  @override // Annotation indiquant que la méthode surcharge celle de la classe parente StatefulWidget.
  State<AppShell> createState() => _AppShellState(); // Création et retour de l'état mutable _AppShellState associé à ce widget.
} // Fermeture de la définition de la classe AppShell.

class _AppShellState extends State<AppShell> { // Déclaration de la classe d'état privée pour gérer la navigation dans l'AppShell.
  int _currentIndex = 0; // Déclaration et initialisation de la variable stockant l'index de l'onglet actuellement sélectionné.

  final List<Widget> _pages = [ // Déclaration d'une liste constante de widgets représentant les différentes pages accessibles via la barre de navigation.
    const HomeHorizon(), // Ajout de la page d'accueil à l'index 0.
    const SchedulePage(), // Ajout de la page d'emploi du temps à l'index 1.
    const StudyBuddyScreen(), // Ajout de la page de l'assistant d'étude à l'index 2.
    const CommunityHub(), // Ajout de la page de communauté à l'index 3.
    const IdentityHub(), // Ajout de la page de profil à l'index 4.
  ]; // Fermeture de la liste des pages de navigation.

  @override // Annotation indiquant que la méthode surcharge la méthode build de la classe State.
  Widget build(BuildContext context) { // Définition de la méthode build pour construire l'arborescence des widgets de la coquille.
    return Scaffold( // Retour d'un widget Scaffold fournissant la structure visuelle de base (corps et barre de navigation).
      extendBody: true, // Activation de l'extension du corps sous la barre de navigation pour un effet de transparence.
      body: IndexedStack( // Utilisation d'un IndexedStack pour conserver l'état de toutes les pages tout en n'affichant que la page courante.
        index: _currentIndex, // Liaison de l'index affiché par IndexedStack avec la variable _currentIndex de l'état.
        children: _pages, // Transmission de la liste des pages définies précédemment aux enfants de l'IndexedStack.
      ), // Fermeture du widget IndexedStack.
      bottomNavigationBar: CurvedNavigationBar( // Définition de la barre de navigation inférieure avec le style incurvé.
        index: _currentIndex, // Liaison de l'index de la barre de navigation à la variable d'état _currentIndex.
        height: 75, // Définition de la hauteur de la barre de navigation incurvée à 75 pixels.
        backgroundColor: Colors.transparent, // Rendre le fond de la barre de navigation transparent pour fusionner avec le contenu de l'écran.
        color: AppColors.navBarBg(context), // Définition dynamique de la couleur principale de la barre en fonction du thème actuel.
        buttonBackgroundColor: AppColors.navBarBg(context), // Définition dynamique de la couleur du bouton central flottant selon le thème.
        animationDuration: const Duration(milliseconds: 400), // Configuration de la durée de l'animation de glissement du bouton (400ms).
        animationCurve: Curves.easeInOutCubic, // Application d'une courbe d'animation fluide de type easeInOutCubic.
        items: [ // Ouverture de la liste des éléments (icônes) affichés dans la barre de navigation.
          _navIcon(Icons.grid_view_rounded, 0), // Ajout de l'icône de grille pour l'accueil à l'index 0.
          _navIcon(Icons.calendar_month_rounded, 1), // Ajout de l'icône de calendrier pour l'emploi du temps à l'index 1.
          _navIcon(Icons.smart_toy_rounded, 2), // Ajout de l'icône de robot pour l'assistant d'étude à l'index 2.
          _navIcon(Icons.forum_rounded, 3), // Ajout de l'icône de discussion pour la communauté à l'index 3.
          _navIcon(Icons.person_pin_rounded, 4), // Ajout de l'icône de profil personnel pour l'identité à l'index 4.
        ], // Fermeture de la liste des icônes de la barre de navigation.
        onTap: (index) { // Définition de la fonction de rappel exécutée lorsqu'un onglet est touché.
          setState(() { // Appel à setState pour notifier le framework d'un changement d'état nécessitant un réaffichage.
            _currentIndex = index; // Mise à jour de la variable _currentIndex avec le nouvel index sélectionné.
          }); // Fermeture du bloc setState.
        }, // Fermeture de la fonction onTap.
      ), // Fermeture du widget CurvedNavigationBar.
    ); // Fermeture du widget Scaffold.
  } // Fermeture de la méthode build.

  Widget _navIcon(IconData icon, int index) { // Déclaration d'une méthode d'aide pour générer une icône de navigation avec sa couleur d'état.
    bool isSelected = _currentIndex == index; // Évaluation booléenne pour déterminer si cette icône correspond à l'onglet actif.
    return Icon( // Retourne un widget Icon configuré selon l'état de sélection.
      icon, // Utilisation de la donnée d'icône (IconData) passée en paramètre.
      size: 28, // Définition d'une taille fixe de 28 pixels pour l'icône de navigation.
      color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.5), // Application d'un blanc opaque si sélectionné, sinon d'un blanc semi-transparent (50%).
    ); // Fermeture du retour du widget Icon.
  } // Fermeture de la méthode _navIcon.
} // Fermeture de la classe d'état _AppShellState.
