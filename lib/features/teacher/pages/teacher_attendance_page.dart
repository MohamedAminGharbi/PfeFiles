import 'package:flutter/material.dart'; // Importation de la bibliothèque Flutter.
import 'package:google_fonts/google_fonts.dart'; // Typographie personnalisée.
import '../../../core/theme/app_colors.dart'; // Couleurs du projet.

class TeacherAttendancePage extends StatefulWidget { // Page d'appel et de gestion des absences (avec état).
  const TeacherAttendancePage({super.key}); // Constructeur standard.

  @override // Surcharge méthode flutter.
  State<TeacherAttendancePage> createState() => _TeacherAttendancePageState(); // Création de l'état lié à la page.
} // Fin de la classe Stateful.

class _TeacherAttendancePageState extends State<TeacherAttendancePage> { // Classe d'état gérant la logique d'appel.
  String _selectedClass = "DSI 2"; // Classe sélectionnée par défaut.
  final List<String> _classes = ["DSI 2", "RSI 2", "MDW 3"]; // Liste statique des classes disponibles.
  
  // Simulation d'une base de données d'élèves pour l'appel. // Map liant un nom à son état d'absence (true = absent).
  final Map<String, bool> _studentsAttendance = { // Initialisation des données locales.
    "Ahmed M.": false, // Étudiant présent.
    "Sarra B.": false, // Étudiante présente.
    "Youssef T.": false, // Étudiant présent.
    "Amine K.": false, // Étudiant présent.
    "Nour El Houda": false, // Étudiante présente.
  }; // Fin du dictionnaire.

  void _submitAttendance() { // Méthode de validation de la feuille de présence.
    // Logique de soumission : identifier les élèves cochés comme absents.
    final absents = _studentsAttendance.entries.where((e) => e.value).map((e) => e.key).toList(); // Filtre les vrais (absents) et extrait leurs noms.
    
    // Simule l'envoi au serveur et le déclenchement de la notification temps-réel (ex: via Socket.IO ou FCM).
    ScaffoldMessenger.of(context).showSnackBar( // Affichage d'un toast de confirmation.
      SnackBar( // Widget de notification native en bas d'écran.
        content: Text("Appel enregistré. Notification d'absence envoyée en temps réel à : ${absents.isEmpty ? 'Aucun' : absents.join(', ')}"), // Message dynamique selon les absents.
        backgroundColor: AppColors.tileGreen, // Couleur verte de succès.
        duration: const Duration(seconds: 4), // Le message reste visible 4 secondes.
      ), // Fin configuration SnackBar.
    ); // Fin de l'appel ScaffoldMessenger.
  } // Fin méthode de soumission.

  @override // Construction de l'interface graphique.
  Widget build(BuildContext context) { // Rendu principal de la page.
    return Scaffold( // Structure d'écran complète.
      backgroundColor: AppColors.scaffoldBg(context), // Fond.
      appBar: AppBar( // En-tête de page.
        title: Text( // Titre.
          "Appel & Absences", // Libellé en français.
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.headerText(context)), // Style du texte.
        ), // Fin titre.
        backgroundColor: AppColors.cardBg(context), // Couleur de l'AppBar.
        iconTheme: IconThemeData(color: AppColors.headerText(context)), // Thème du bouton retour.
      ), // Fin AppBar.
      body: Column( // Disposition verticale fixe.
        children: [ // Éléments principaux.
          // Zone de sélection de la classe. // En-tête de filtre.
          Container( // Cadre d'options.
            padding: const EdgeInsets.all(16), // Aération.
            color: AppColors.cardBg(context), // Couleur fond identique AppBar.
            child: Row( // Ligne filtre horizontale.
              children: [ // Widgets.
                Text("Classe : ", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.mainText(context))), // Label fixe.
                const SizedBox(width: 16), // Espacement.
                Expanded( // Prend le reste de la largeur.
                  child: Container( // Enveloppe le bouton déroulant.
                    padding: const EdgeInsets.symmetric(horizontal: 12), // Marges internes pour le texte du dropdown.
                    decoration: BoxDecoration( // Décoration du champ.
                      color: AppColors.scaffoldBg(context), // Fond contrastant légèrement.
                      borderRadius: BorderRadius.circular(8), // Bords doux.
                      border: Border.all(color: AppColors.borderColor(context)), // Bordure fine de sélection.
                    ), // Fin décoration de filtre.
                    child: DropdownButtonHideUnderline( // Supprime le trait moche par défaut natif de Flutter.
                      child: DropdownButton<String>( // Liste déroulante interactive.
                        value: _selectedClass, // La valeur actuellement choisie.
                        isExpanded: true, // Le bouton s'étire au max du conteneur.
                        icon: const Icon(Icons.arrow_drop_down_rounded), // Flèche déroulante.
                        items: _classes.map((String c) { // Boucle de création des options.
                          return DropdownMenuItem<String>( // Élément cliquable individuel.
                            value: c, // Valeur technique sous-jacente.
                            child: Text(c, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)), // Affichage visuel.
                          ); // Fin de l'item déroulant.
                        }).toList(), // Fin du mapping transformé en liste.
                        onChanged: (val) { // Action au choix d'une option.
                          if (val != null) setState(() => _selectedClass = val); // Met à jour l'état local ce qui rafraîchit la page entière.
                        }, // Fin de l'événement de changement.
                      ), // Fin DropdownButton.
                    ), // Fin DropdownButtonHideUnderline.
                  ), // Fin Container d'enveloppe.
                ), // Fin Expanded widget.
              ], // Fin enfants Row top.
            ), // Fin Row top.
          ), // Fin conteneur de choix de classe.
          
          // Entête explicatif de la liste. // Explication UX de ce qu'il faut faire.
          Padding( // Aération latérale.
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 10), // Haut 20, côtés 16, bas 10.
            child: Row( // Ligne titre de tableau.
              mainAxisAlignment: MainAxisAlignment.spaceBetween, // Repousse l'étiquette et le mot "Absent".
              children: [ // Éléments textes.
                Text("Étudiants (${_studentsAttendance.length})", style: GoogleFonts.plusJakartaSans(color: AppColors.mutedText(context), fontWeight: FontWeight.bold)), // Titre avec décompte élèves.
                Text("Cocher si Absent", style: GoogleFonts.plusJakartaSans(color: AppColors.tileRed, fontWeight: FontWeight.bold, fontSize: 12)), // Consigne claire avec couleur alerte.
              ], // Fin enfants Row explicative.
            ), // Fin Row.
          ), // Fin Padding titre tableau.

          // Liste défilante des élèves de la classe sélectionnée. // Coeur de l'interface.
          Expanded( // Remplit l'écran jusqu'au bouton en bas.
            child: ListView.builder( // Outil performant pour générer la liste.
              padding: const EdgeInsets.symmetric(horizontal: 16), // Aère à gauche et à droite.
              itemCount: _studentsAttendance.length, // Taille basée sur la Map.
              itemBuilder: (context, index) { // Construction pour chaque élève.
                String studentName = _studentsAttendance.keys.elementAt(index); // Récupère le nom depuis la Map à l'index donné.
                bool isAbsent = _studentsAttendance[studentName]!; // Récupère l'état d'absence booléen.
                
                return Card( // Carte individuelle de ligne d'appel.
                  margin: const EdgeInsets.only(bottom: 8), // Distance entre cartes.
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // Bords ronds.
                  color: isAbsent ? const Color(0xFFEF4444).withValues(alpha: 0.1) : AppColors.cardBg(context), // Changement de couleur de fond (Rouge très pâle si absent, sinon normal).
                  elevation: 0, // Plat sans ombre.
                  borderOnForeground: true, // Dessine une bordure de couleur si nécessaire.
                  child: ListTile( // Ligne structurée de base de données.
                    leading: CircleAvatar( // Photo avatar de l'étudiant.
                      backgroundColor: isAbsent ? AppColors.tileRed : AppColors.accentBlue.withValues(alpha: 0.2), // Rouge si absent, bleu léger si présent.
                      child: Text(studentName[0], style: TextStyle(color: isAbsent ? Colors.white : AppColors.accentBlue, fontWeight: FontWeight.bold)), // Lettre capitale du nom.
                    ), // Fin CircleAvatar profil.
                    title: Text(studentName, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, color: AppColors.mainText(context))), // Nom complet bien lisible.
                    trailing: Checkbox( // La fameuse case à cocher pour l'appel.
                      value: isAbsent, // L'état coché ou non dépend de la Map.
                      activeColor: AppColors.tileRed, // Case rouge quand on la coche.
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), // Jolie case un peu arrondie.
                      onChanged: (val) { // Action utilisateur cliquable.
                        if (val != null) { // Si retour valide.
                          setState(() { // Modifie l'état de la page.
                            _studentsAttendance[studentName] = val; // Met à jour la Map avec la nouvelle valeur.
                          }); // Fin de rafraîchissement.
                        } // Fin du test booléen.
                      }, // Fin de l'événement onChange.
                    ), // Fin du widget de coche (Checkbox).
                    onTap: () { // Action alternative au cas où le prof tape sur la ligne entière et non juste la case (confort UX).
                      setState(() { // Change l'état de l'écran.
                        _studentsAttendance[studentName] = !isAbsent; // Inverse la valeur d'absence actuelle du dictionnaire local.
                      }); // Fini le SetState.
                    }, // Fin action de tap de ligne.
                  ), // Fin ListTile données étudiant.
                ); // Fin de la carte individuelle élève.
              }, // Fin du constructeur de ligne d'appel.
            ), // Fin de la vue en liste (ListView).
          ), // Fin widget Expanded.
        ], // Fin enfants colonne principale.
      ), // Fin colonne layout de l'écran.
      
      // Bouton massif flottant en bas pour valider l'appel entier de la classe. // Call to Action.
      bottomNavigationBar: SafeArea( // Garantit que ça ne tape pas le bas de l'écran du tel.
        child: Padding( // Englobe le bouton pour l'aérer des bords de l'appareil mobile.
          padding: const EdgeInsets.all(16.0), // 16 pixels tout autour.
          child: ElevatedButton( // Le gros bouton proéminent de validation.
            onPressed: _submitAttendance, // Lie le clic à la méthode métier qui valide l'appel et envoie les notifs ciblées.
            style: ElevatedButton.styleFrom( // Décoration spécifique du bouton d'action.
              backgroundColor: AppColors.accentBlue, // Charte bleue ISET prédominante.
              padding: const EdgeInsets.symmetric(vertical: 16), // Hauteur confortable au gros doigt (Fat finger UX).
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // Bords ronds amicaux.
            ), // Fin décoration style.
            child: Text( // Le label texte.
              "Valider la feuille de présence", // Intitulé limpide français de l'action.
              style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white), // Blanc gras pour contraster le fond coloré.
            ), // Fin texte de soumission.
          ), // Fin ElevatedButton.
        ), // Fin Padding de base bouton bottom.
      ), // Fin barre navigation/action inférieure.
    ); // Fin de la composition Scaffold entière.
  } // Fin méthode Build de la classe d'état.
} // Fin de fermeture du fichier source complet.
