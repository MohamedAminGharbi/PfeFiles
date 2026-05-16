import 'package:flutter/material.dart'; // Importation des widgets Flutter.
import 'package:google_fonts/google_fonts.dart'; // Importation des typographies.
import '../../../core/theme/app_colors.dart'; // Couleurs du projet.

class TeacherSchedulePage extends StatefulWidget { // Page d'emploi du temps de l'enseignant (modifié en Stateful pour l'état IA).
  const TeacherSchedulePage({super.key}); // Constructeur basique.

  @override
  State<TeacherSchedulePage> createState() => _TeacherSchedulePageState();
}

class _TeacherSchedulePageState extends State<TeacherSchedulePage> { // État pour gérer la fonction d'IA d'emploi du temps.
  bool _isOptimizing = false; // Booléen pour tracer si l'assistant IA travaille sur le calendrier.

  void _requestScheduleChange(BuildContext context, String sessionDetails) { // Méthode pour demander un changement d'horaire.
    showModalBottomSheet( // Ouvre un tiroir depuis le bas de l'écran.
      context: context, // Contexte UI.
      isScrollControlled: true, // Autorise la redimension lors de l'ouverture du clavier.
      backgroundColor: AppColors.cardBg(context), // Fond du tiroir adaptable au mode nuit.
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), // Bords supérieurs arrondis.
      builder: (context) { // Constructeur du contenu du tiroir.
        return Padding( // Marges globales.
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24), // S'adapte dynamiquement au clavier système.
          child: Column( // Empilement vertical.
            mainAxisSize: MainAxisSize.min, // La colonne s'arrête au bout du contenu.
            crossAxisAlignment: CrossAxisAlignment.start, // Aligne à gauche.
            children: [ // Les éléments du formulaire.
              Text("Demande de changement d'horaire", style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.mainText(context))), // Titre du formulaire.
              const SizedBox(height: 8), // Espace.
              Text("Séance: $sessionDetails", style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.mutedText(context))), // Récapitulatif de la séance concernée.
              const SizedBox(height: 20), // Grand espace.
              TextField( // Champ de texte pour le nouvel horaire souhaité.
                decoration: InputDecoration( // Style du champ.
                  labelText: "Nouvel horaire ou jour souhaité", // Indication pour l'utilisateur.
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), // Contour arrondi du champ.
                  prefixIcon: const Icon(Icons.access_time_rounded), // Icône horloge à gauche.
                ), // Fin du style du champ.
              ), // Fin du TextField horaire.
              const SizedBox(height: 16), // Espace entre les champs.
              TextField( // Champ pour le motif (justification).
                maxLines: 3, // Champ multi-lignes étendu.
                decoration: InputDecoration( // Style du champ.
                  labelText: "Motif de la demande", // Instruction de saisie.
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), // Forme rectangulaire arrondie.
                  alignLabelWithHint: true, // Aligne l'étiquette en haut à gauche.
                ), // Fin de la décoration de champ.
              ), // Fin du TextField motif.
              const SizedBox(height: 24), // Espace avant le bouton final.
              SizedBox( // Conteneur pour définir la largeur du bouton.
                width: double.infinity, // Bouton aussi large que possible.
                child: ElevatedButton( // Bouton à forte proéminence.
                  onPressed: () { // Action d'envoi de la requête.
                    Navigator.pop(context); // Ferme la fenêtre modale.
                    ScaffoldMessenger.of(context).showSnackBar( // Affiche la notification de succès temporaire.
                      const SnackBar(content: Text("Votre demande de modification a été soumise à l'administration.")), // Message confirmatif.
                    ); // Fin de notification.
                  }, // Fin de fonction d'envoi.
                  style: ElevatedButton.styleFrom( // Personnalisation visuelle du bouton.
                    backgroundColor: AppColors.accentBlue, // Couleur d'action principale ISET.
                    padding: const EdgeInsets.symmetric(vertical: 16), // Bouton haut et cliquable.
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // Bords du bouton.
                  ), // Fin du style du bouton.
                  child: Text("Envoyer la demande", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.white)), // Texte du bouton.
                ), // Fin ElevatedButton.
              ), // Fin SizedBox.
              const SizedBox(height: 24), // Aération finale inférieure de sécurité.
            ], // Fin enfants Column formulaire.
          ), // Fin Column formulaire.
        ); // Fin Padding du BottomSheet.
      }, // Fin builder modale.
    ); // Fin showModalBottomSheet.
  } // Fin méthode requestChange.

  void _runAIOptimization() async { // Fonction appelant le modèle IA de résolution de conflits backend.
    setState(() => _isOptimizing = true); // Enclenche le loader de l'interface en indiquant que l'IA cherche une solution.
    
    // Simulation du temps de calcul de l'algorithme d'optimisation (Machine Learning).
    await Future.delayed(const Duration(seconds: 3)); // Attend 3 secondes virtuelles pour la démo d'optimisation (Résolution NP-Difficile).

    setState(() => _isOptimizing = false); // L'IA a terminé, on éteint le loader.
    
    if (context.mounted) { // Assure que la vue est toujours active (protection Flutter).
      ScaffoldMessenger.of(context).showSnackBar( // Toast natif du système pour l'utilisateur.
        const SnackBar(content: Text("L'IA a résolu les conflits : Votre emploi du temps est désormais optimisé !"), backgroundColor: AppColors.tileGreen), // Message affichant la victoire de l'optimiseur.
      ); // Fin appel snackbar.
    } // Fin bloc if mounted.
  } // Fin fonction d'optimisation IA calendrier.

  @override // Surcharge méthode standard de build.
  Widget build(BuildContext context) { // Fonction rendant la page entière.
    return Scaffold( // Cadre structurel.
      backgroundColor: AppColors.scaffoldBg(context), // Couleur d'arrière-plan.
      appBar: AppBar( // Barre haute titre.
        title: Text( // Le titre en français de l'écran.
          "Emploi du temps", // Texte explicite.
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.headerText(context)), // Style de titre standardisé.
        ), // Fin Text.
        backgroundColor: AppColors.cardBg(context), // Fond clair.
        iconTheme: IconThemeData(color: AppColors.headerText(context)), // Flèche de navigation adaptée au mode.
      ), // Fin AppBar.
      body: ListView( // Liste de contenu de l'emploi du temps glissante.
        padding: const EdgeInsets.all(16), // Espace des bords.
        children: [ // Emploi du temps jour par jour.
          
          // BOUTON INTELLIGENCE ARTIFICIELLE D'OPTIMISATION //
          SizedBox( // Cadre pour forcer la largeur du bouton magique.
            width: double.infinity, // Largeur maximale.
            child: ElevatedButton.icon( // Bouton avec une icône intégrée, très incitatif visuellement.
              onPressed: _isOptimizing ? null : _runAIOptimization, // Si l'IA tourne déjà on bloque le bouton (null), sinon on lance la fonction.
              icon: _isOptimizing // Condition visuelle d'état (en cours ou repos).
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) // Si actif, affiche un petit spinner blanc tournant.
                  : const Icon(Icons.auto_awesome_rounded, color: Colors.white), // Sinon, affiche les étoiles scintillantes de "Magie / IA".
              label: Text( // Le texte qui explique l'action.
                _isOptimizing ? "Optimisation IA en cours..." : "Optimiser avec l'IA", // Message conditionnel de progrès.
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.white), // Style gras et blanc.
              ), // Fin du paramètre label.
              style: ElevatedButton.styleFrom( // Peinture du composant matériel.
                backgroundColor: AppColors.tilePurple, // Couleur pourpre (souvent associée au "Premium/IA").
                padding: const EdgeInsets.symmetric(vertical: 14), // Espacement haut/bas pour cliquer.
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // Bords doux du bouton.
              ), // Fin des styles du bouton élévé IA.
            ), // Fin bouton action IA.
          ), // Fin cadre dimensionnant du bouton IA.
          
          const SizedBox(height: 20), // Écart avec la première grille de jour.

          _buildDaySchedule(context, "Lundi", [ // Création d'un bloc de jour : Lundi.
            {'time': '08:30 - 10:00', 'course': 'Développement Mobile', 'class': 'DSI 2', 'room': 'Labo 4'}, // Séance 1.
            {'time': '10:15 - 11:45', 'course': 'Sécurité Informatique', 'class': 'RSI 2', 'room': 'Labo 2'}, // Séance 2.
          ]), // Fin du Lundi.
          const SizedBox(height: 20), // Écartement entre les jours.
          _buildDaySchedule(context, "Mardi", [ // Création bloc Mardi.
            {'time': '14:00 - 15:30', 'course': 'Développement Web', 'class': 'MDW 3', 'room': 'Salle 12'}, // Séance 1 (PM).
          ]), // Fin du Mardi.
        ], // Fin enfants ListView.
      ), // Fin ListView.
    ); // Fin Scaffold.
  } // Fin build.

  Widget _buildDaySchedule(BuildContext context, String day, List<Map<String, String>> sessions) { // Sous-widget rendant les horaires d'un jour précis.
    return Column( // Colonne du jour.
      crossAxisAlignment: CrossAxisAlignment.start, // Calage gauche.
      children: [ // Jours et séances.
        Text(day, style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.accentBlue)), // Intitulé du jour.
        const SizedBox(height: 12), // Séparation du premier cours.
        ...sessions.map((s) => _buildSessionCard(context, s)), // Boucle sur toutes les séances du jour pour construire les cartes interactives via l'opérateur spread.
      ], // Fin liste éléments du jour.
    ); // Fin Column jour.
  } // Fin de construction du bloc d'un jour.

  Widget _buildSessionCard(BuildContext context, Map<String, String> session) { // Fonction rendant la carte unitaire d'un cours défini.
    return Card( // Widget carte d'élévation légère.
      margin: const EdgeInsets.only(bottom: 12), // Espacement entre les séances.
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Arrondi doux.
      color: AppColors.cardBg(context), // Adapte au mode clair ou sombre.
      elevation: 2, // Légère ombre pour le détacher du fond.
      child: Padding( // Rembourrage interne de la séance.
        padding: const EdgeInsets.all(16), // Marge 16px.
        child: Column( // Contenu textuel verticalisé de la carte de séance.
          crossAxisAlignment: CrossAxisAlignment.start, // Accroche gauche.
          children: [ // Les détails du cours.
            Row( // Première ligne (Heure + Option).
              mainAxisAlignment: MainAxisAlignment.spaceBetween, // Envoie aux extrémités de la carte.
              children: [ // Éléments gauche droite.
                Row( // Mini-ligne pour l'heure.
                  children: [ // Icône + Heure.
                    const Icon(Icons.schedule_rounded, size: 16, color: AppColors.tileOrange), // Horloge orange indiquant le temps.
                    const SizedBox(width: 6), // Écart.
                    Text(session['time']!, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.tileOrange)), // Ex: "08:30 - 10:00" surligné.
                  ], // Fin row heure.
                ), // Fin mini-ligne heure.
                IconButton( // Le fameux bouton d'action requise par le cahier des charges : Demande de modification.
                  icon: const Icon(Icons.edit_calendar_rounded, color: AppColors.accentBlue, size: 20), // Icône suggestive de calendrier éditable bleu.
                  tooltip: 'Demander un changement', // Info-bulle d'assistance au survol.
                  padding: EdgeInsets.zero, // Retire l'espace de protection natif du bouton.
                  constraints: const BoxConstraints(), // Permet de le tasser visuellement pour un design affiné.
                  onPressed: () => _requestScheduleChange(context, "${session['course']} avec ${session['class']}"), // Appel de la fonction de tiroir formulaire avec les données concernées encapsulées.
                ), // Fin de l'icône éditable.
              ], // Fin enfants Row top.
            ), // Fin ligne heure et action d'édition de la carte séance.
            const SizedBox(height: 8), // Marge textuelle.
            Text(session['course']!, style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.mainText(context))), // Nom de la matière enseignée (Gras fort).
            const SizedBox(height: 8), // Marge avant info salle.
            Row( // Dernière ligne : public et salle physique du cours.
              children: [ // Les badges infos.
                Container( // Étiquette classe visuelle grise.
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), // Espace réduit dense.
                  decoration: BoxDecoration(color: AppColors.mutedText(context).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)), // Couleur fond et arrondi.
                  child: Text(session['class']!, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.mainText(context))), // DSI 2.
                ), // Fin badge d'info groupe.
                const SizedBox(width: 12), // Décolle le badge salle.
                Row( // Info salle sans fond.
                  children: [ // Localisation physique de l'école.
                    Icon(Icons.room_rounded, size: 14, color: AppColors.mutedText(context)), // Balise de carte.
                    const SizedBox(width: 4), // Marge micro.
                    Text(session['room']!, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context))), // "Labo 4".
                  ], // Fin ligne du local.
                ), // Fin conteneur salle de cours.
              ], // Fin row infos secondaires.
            ), // Fin de disposition infos groupe et locale.
          ], // Fin de la cascade de données de séance de cours.
        ), // Fin Column séance.
      ), // Fin padding.
    ); // Fin Card séance.
  } // Fin méthode composant Séance individuelle.
} // Fin complète du fichier d'écran Emploi du Temps enseignant.
