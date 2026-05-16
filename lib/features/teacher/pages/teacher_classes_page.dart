import 'package:flutter/material.dart'; // Importation du framework Flutter.
import 'package:google_fonts/google_fonts.dart'; // Importation des polices Google.
import '../../../core/theme/app_colors.dart'; // Couleurs de l'application.

class TeacherClassesPage extends StatelessWidget { // Classe principale de la page des classes.
  const TeacherClassesPage({super.key}); // Constructeur avec clé constante.

  @override // Surcharge de la méthode build.
  Widget build(BuildContext context) { // Fonction de construction de l'interface.
    // Liste simulée des classes assignées. // Données mockées.
    final List<Map<String, dynamic>> classes = [ // Déclaration de la liste des classes.
      {'name': 'DSI 2', 'students': 32, 'speciality': 'Développement de Systèmes d\'Information', 'icon': Icons.code_rounded, 'color': AppColors.accentBlue}, // Classe 1.
      {'name': 'RSI 2', 'students': 28, 'speciality': 'Réseaux et Systèmes Informatiques', 'icon': Icons.router_rounded, 'color': AppColors.tilePurple}, // Classe 2.
      {'name': 'MDW 3', 'students': 25, 'speciality': 'Multimédia et Développement Web', 'icon': Icons.web_rounded, 'color': AppColors.tileOrange}, // Classe 3.
      {'name': 'DSI 3', 'students': 30, 'speciality': 'Développement de Systèmes d\'Information', 'icon': Icons.code_rounded, 'color': AppColors.accentBlue}, // Classe 4.
    ]; // Fin de la liste de données.

    return Scaffold( // Structure visuelle de base.
      backgroundColor: AppColors.scaffoldBg(context), // Fond adapté au thème.
      appBar: AppBar( // Barre d'en-tête.
        title: Text( // Titre textuel.
          "Mes Classes", // Libellé principal.
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.headerText(context)), // Style de texte.
        ), // Fin du widget de titre.
        backgroundColor: AppColors.cardBg(context), // Couleur de l'en-tête.
        iconTheme: IconThemeData(color: AppColors.headerText(context)), // Thème de l'icône de retour.
      ), // Fin de l'AppBar.
      body: ListView.builder( // Liste dynamique optimisée.
        padding: const EdgeInsets.all(16), // Aération autour de la liste.
        itemCount: classes.length, // Nombre d'éléments à afficher.
        itemBuilder: (context, index) { // Fonction qui construit chaque élément.
          final c = classes[index]; // Récupération des données de la classe.
          return Container( // Enveloppe de l'élément de liste.
            margin: const EdgeInsets.only(bottom: 12), // Espacement entre les tuiles.
            decoration: BoxDecoration( // Décoration de la carte.
              color: AppColors.cardBg(context), // Couleur de fond.
              borderRadius: BorderRadius.circular(16), // Angles arrondis.
              boxShadow: [BoxShadow(color: AppColors.shadowColor(context), blurRadius: 6, offset: const Offset(0, 3))], // Ombrage subtil.
              border: Border.all(color: AppColors.borderColor(context)), // Bordure fine.
            ), // Fin de la décoration.
            child: ListTile( // Layout classique pour une ligne de liste.
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), // Marge interne de la tuile.
              leading: Container( // Zone d'icône.
                padding: const EdgeInsets.all(12), // Aération de l'icône.
                decoration: BoxDecoration( // Mise en forme de l'arrière-plan de l'icône.
                  color: (c['color'] as Color).withValues(alpha: 0.1), // Couleur pastel basée sur le thème.
                  shape: BoxShape.circle, // Forme ronde.
                ), // Fin de la mise en forme.
                child: Icon(c['icon'] as IconData, color: c['color'] as Color), // Icône descriptive.
              ), // Fin du conteneur d'icône.
              title: Text( // Nom de la classe.
                c['name'] as String, // Extraction du nom.
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.mainText(context)), // Style du texte principal.
              ), // Fin du texte principal.
              subtitle: Column( // Empilement d'informations secondaires.
                crossAxisAlignment: CrossAxisAlignment.start, // Alignement à gauche.
                children: [ // Liste des éléments secondaires.
                  const SizedBox(height: 4), // Espace vertical.
                  Text(c['speciality'] as String, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context))), // Nom de la spécialité.
                  const SizedBox(height: 4), // Espace vertical.
                  Row( // Informations chiffrées sur la même ligne.
                    children: [ // Éléments de la ligne.
                      Icon(Icons.people_alt_rounded, size: 14, color: AppColors.mutedText(context)), // Icône groupe.
                      const SizedBox(width: 4), // Espace.
                      Text("${c['students']} étudiants", style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context))), // Nombre d'étudiants.
                    ], // Fin des éléments Row.
                  ), // Fin du bloc chiffré.
                ], // Fin des éléments secondaires.
              ), // Fin de la colonne sous-titre.
              trailing: Icon(Icons.arrow_forward_ios_rounded, color: AppColors.mutedText(context), size: 16), // Flèche indicative.
              onTap: () { // Action lors du tap.
                ScaffoldMessenger.of(context).showSnackBar( // Barre de notification.
                  SnackBar(content: Text("Détails de la classe ${c['name']}")), // Message affiché.
                ); // Fin de la notification.
              }, // Fin de l'action.
            ), // Fin du ListTile.
          ); // Fin du conteneur parent.
        }, // Fin de la fonction de construction de la liste.
      ), // Fin de ListView.
    ); // Fin de Scaffold.
  } // Fin de la méthode build.
} // Fin de la classe.
