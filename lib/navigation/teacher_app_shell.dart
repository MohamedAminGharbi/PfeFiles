import 'package:flutter/material.dart'; // Importation de la bibliothèque Flutter.
import 'package:curved_navigation_bar/curved_navigation_bar.dart'; // Barre de navigation incurvée.
import '../core/theme/app_colors.dart'; // Importation du thème de couleur.
import '../features/teacher/teacher_dashboard.dart'; // Importation du tableau de bord prof.
import '../features/schedule/schedule_page.dart'; // Importation de l'emploi du temps.
import '../features/community/community_hub.dart'; // Importation du hub de communauté.
import '../features/profile/identity_hub.dart'; // Importation du profil utilisateur.
import '../features/study_buddy/screens/study_buddy_screen.dart'; // Importation de l'assistant IA.

/// The main navigation shell of the application for Teachers. // Documentation : Coquille de navigation pour l'enseignant.
/// It displays a [CurvedNavigationBar] at the bottom and switches between the core feature pages // Documentation : Affiche la barre de navigation.
/// (TeacherDashboard, Schedule, Community, Profile) using an [IndexedStack] to preserve their states. // Documentation : Gère le changement d'onglet.
class TeacherAppShell extends StatefulWidget { // Déclaration du widget Stateful.
  const TeacherAppShell({super.key}); // Constructeur.

  @override // Surcharge standard.
  State<TeacherAppShell> createState() => _TeacherAppShellState(); // Création de l'état.
} // Fin TeacherAppShell.

class _TeacherAppShellState extends State<TeacherAppShell> { // État du widget.
  int _currentIndex = 0; // Index actif initial.

  final List<Widget> _pages = [ // Liste des pages de l'application.
    const TeacherDashboard(), // Page d'accueil professeur.
    const SchedulePage(), // Page calendrier/emploi du temps.
    const StudyBuddyScreen(), // Page assistant d'étude IA.
    const CommunityHub(), // Page forums et chat.
    const IdentityHub(), // Page profil et paramètres.
  ]; // Fin liste pages.

  @override // Surcharge build.
  Widget build(BuildContext context) { // Fonction d'affichage.
    return Scaffold( // Structure de l'écran.
      extendBody: true, // Étend le corps sous la navigation.
      body: IndexedStack( // Garde les vues en mémoire.
        index: _currentIndex, // Index actuel à afficher.
        children: _pages, // Pages définies plus haut.
      ), // Fin IndexedStack.
      bottomNavigationBar: CurvedNavigationBar( // Barre de navigation en bas.
        index: _currentIndex, // Définition de l'onglet courant.
        height: 75, // Hauteur de la barre.
        backgroundColor: Colors.transparent, // Arrière-plan transparent pour la courbe.
        color: AppColors.navBarBg(context), // Couleur de la barre.
        buttonBackgroundColor: AppColors.navBarBg(context), // Couleur du bouton flottant.
        animationDuration: const Duration(milliseconds: 400), // Durée d'animation.
        animationCurve: Curves.easeInOutCubic, // Type d'animation.
        items: [ // Liste des boutons de navigation.
          _navIcon(Icons.grid_view_rounded, 0), // Icône tableau de bord.
          _navIcon(Icons.calendar_month_rounded, 1), // Icône calendrier.
          _navIcon(Icons.smart_toy_rounded, 2), // Icône IA.
          _navIcon(Icons.forum_rounded, 3), // Icône communauté.
          _navIcon(Icons.person_pin_rounded, 4), // Icône profil.
        ], // Fin liste icônes.
        onTap: (index) { // Lors d'un appui sur un onglet.
          setState(() { // Re-rend le widget.
            _currentIndex = index; // Met à jour l'index sélectionné.
          }); // Fin setState.
        }, // Fin onTap.
      ), // Fin CurvedNavigationBar.
    ); // Fin Scaffold.
  } // Fin build.

  Widget _navIcon(IconData icon, int index) { // Méthode pour générer une icône avec son état (actif/inactif).
    bool isSelected = _currentIndex == index; // Booléen vérifiant la sélection.
    return Icon( // Widget Icône.
      icon, // Icône fournie.
      size: 28, // Taille de l'icône.
      color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.5), // Blanc plein si sélectionné, sinon transparent.
    ); // Fin retour.
  } // Fin _navIcon.
} // Fin de classe d'état.
