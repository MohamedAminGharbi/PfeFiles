import 'package:flutter/material.dart'; // Importation des widgets matériels de Flutter.
import 'package:google_fonts/google_fonts.dart'; // Typographies.
import '../../../core/theme/app_colors.dart'; // Couleurs du projet.

class CreateChatRoomPage extends StatefulWidget { // Page de création d'un salon de discussion.
  const CreateChatRoomPage({super.key}); // Constructeur de la page.

  @override // Surcharge méthode framework.
  State<CreateChatRoomPage> createState() => _CreateChatRoomPageState(); // Lie l'état.
} // Fin de la classe.

class _CreateChatRoomPageState extends State<CreateChatRoomPage> { // État responsable de l'interface de création.
  final TextEditingController _nameController = TextEditingController(); // Contrôleur du nom du salon.
  String _selectedTarget = 'Toute la classe'; // Option de cible par défaut.
  String _selectedClass = 'DSI 2'; // Classe par défaut.
  
  final List<String> _classes = ['DSI 2', 'RSI 2', 'MDW 3']; // Fausse base de données de classes.
  final List<String> _students = ['Ahmed M.', 'Sarra B.', 'Youssef T.', 'Amine K.']; // Fausse BDD d'étudiants.
  
  final Set<String> _selectedStudents = {}; // Panier d'étudiants sélectionnés pour un salon privé individuel.

  void _createRoom() { // Action finale de création du salon.
    if (_nameController.text.isEmpty) { // Validation simple.
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Veuillez entrer un nom pour le salon"))); // Message d'erreur.
      return; // Stop.
    } // Fin bloc vérification.

    // Simulation de l'envoi au serveur.
    String participants = _selectedTarget == 'Toute la classe' // Calcul du message final.
        ? 'la classe $_selectedClass' // Toute la classe.
        : '${_selectedStudents.length} étudiant(s) sélectionné(s)'; // Seulement quelques élèves.

    ScaffoldMessenger.of(context).showSnackBar( // Toast de réussite.
      SnackBar(content: Text("Salon '${_nameController.text}' créé pour $participants."), backgroundColor: AppColors.tileGreen), // Message formatté.
    ); // Fin affichage toast.
    
    Navigator.pop(context); // Retourne au hub communautaire après succès.
  } // Fin de l'action de création.

  @override // Build de l'interface.
  Widget build(BuildContext context) { // Rend la page à l'écran.
    return Scaffold( // Tissu de base de la page.
      backgroundColor: AppColors.scaffoldBg(context), // Fond ISET.
      appBar: AppBar( // En-tête.
        title: Text( // Titre de page.
          "Nouveau Salon de Chat", // Libellé clair en français.
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.headerText(context)), // Style de texte fort.
        ), // Fin libellé titre.
        backgroundColor: AppColors.cardBg(context), // Fond header.
        iconTheme: IconThemeData(color: AppColors.headerText(context)), // Icône retour de même couleur.
      ), // Fin configuration AppBar.
      body: SingleChildScrollView( // Défilement vertical pour les petits écrans ou claviers.
        padding: const EdgeInsets.all(20), // Aération totale.
        child: Column( // Alignement en pile.
          crossAxisAlignment: CrossAxisAlignment.start, // Tout est à gauche.
          children: [ // Inputs.
            Text("Nom du salon", style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.mainText(context))), // Label nom.
            const SizedBox(height: 8), // Aération.
            TextField( // Champ de texte du nom.
              controller: _nameController, // Lié au contrôleur d'état.
              decoration: InputDecoration( // Mise en page du champ.
                hintText: "Ex: Projet PFE, Soutien Algo...", // Placeholder informatif.
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), // Cadre du champ.
                filled: true, // Fond coloré.
                fillColor: AppColors.cardBg(context), // Même fond que les cartes.
              ), // Fin décoration nom.
            ), // Fin TextField nom.
            const SizedBox(height: 24), // Aération avec cible.
            
            Text("Participants", style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.mainText(context))), // Label cible.
            const SizedBox(height: 12), // Aération.
            
            // Sélecteur de méthode : Toute la classe OU Élèves spécifiques.
            Row( // Affichage horizontal des choix.
              children: [ // Boutons de type radio/chips.
                Expanded( // Étale le choix 1.
                  child: GestureDetector( // Capteur interaction.
                    onTap: () => setState(() => _selectedTarget = 'Toute la classe'), // Modifie l'état.
                    child: Container( // Boîte visuelle du choix 1.
                      padding: const EdgeInsets.symmetric(vertical: 12), // Aération interne.
                      decoration: BoxDecoration( // Design du bouton 1.
                        color: _selectedTarget == 'Toute la classe' ? AppColors.accentBlue : AppColors.cardBg(context), // Bleu si actif.
                        borderRadius: BorderRadius.circular(12), // Angles.
                        border: Border.all(color: _selectedTarget == 'Toute la classe' ? AppColors.accentBlue : AppColors.borderColor(context)), // Bordure active.
                      ), // Fin décoration bouton 1.
                      child: Center(child: Text("Toute la classe", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: _selectedTarget == 'Toute la classe' ? Colors.white : AppColors.mainText(context)))), // Texte bouton 1.
                    ), // Fin conteneur bouton 1.
                  ), // Fin GestureDetector bouton 1.
                ), // Fin Expansion bouton 1.
                const SizedBox(width: 12), // Séparateur boutons.
                Expanded( // Étale le choix 2.
                  child: GestureDetector( // Capteur interaction.
                    onTap: () => setState(() => _selectedTarget = 'Individuel'), // Modifie l'état cible individuelle.
                    child: Container( // Boîte visuelle du choix 2.
                      padding: const EdgeInsets.symmetric(vertical: 12), // Aération interne.
                      decoration: BoxDecoration( // Design du bouton 2.
                        color: _selectedTarget == 'Individuel' ? AppColors.accentBlue : AppColors.cardBg(context), // Bleu si sélectionné.
                        borderRadius: BorderRadius.circular(12), // Angles.
                        border: Border.all(color: _selectedTarget == 'Individuel' ? AppColors.accentBlue : AppColors.borderColor(context)), // Bordure active/inactive.
                      ), // Fin décoration bouton 2.
                      child: Center(child: Text("Individuel", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: _selectedTarget == 'Individuel' ? Colors.white : AppColors.mainText(context)))), // Texte bouton 2.
                    ), // Fin conteneur bouton 2.
                  ), // Fin GestureDetector bouton 2.
                ), // Fin Expansion bouton 2.
              ], // Fin enfants Row sélecteur Target.
            ), // Fin layout horizontal de target.
            
            const SizedBox(height: 24), // Sépare de l'étape suivante.

            // Affichage conditionnel de la suite de l'UI selon le choix.
            if (_selectedTarget == 'Toute la classe') ...[ // Si le prof a choisi d'ajouter une classe entière.
              Text("Sélectionner la classe", style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.mutedText(context))), // Instruction sous-titre.
              const SizedBox(height: 8), // Aération.
              Container( // Boîte déroulante des classes.
                padding: const EdgeInsets.symmetric(horizontal: 16), // Protège le texte des bords.
                decoration: BoxDecoration(color: AppColors.cardBg(context), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.borderColor(context))), // Style de l'encart déroulant.
                child: DropdownButtonHideUnderline( // Supprime trait moche.
                  child: DropdownButton<String>( // Composant de choix Flutter.
                    isExpanded: true, // Largeur totale.
                    value: _selectedClass, // Valeur courante.
                    items: _classes.map((String c) => DropdownMenuItem(value: c, child: Text(c, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)))).toList(), // Liste des classes.
                    onChanged: (val) => setState(() => _selectedClass = val!), // Rafraîchit l'état local.
                  ), // Fin constructeur Dropdown.
                ), // Fin cache bordure.
              ), // Fin conteneur dropdown classe.
            ] else ...[ // SINON : S'il a choisi l'ajout individuel d'étudiants.
              Text("Sélectionner les étudiants", style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.mutedText(context))), // Instruction choix élèves.
              const SizedBox(height: 8), // Espace.
              Container( // Conteneur liste des élèves.
                decoration: BoxDecoration(color: AppColors.cardBg(context), borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.borderColor(context))), // Contour de la zone élèves.
                child: ListView.builder( // Liste construite en boucle.
                  shrinkWrap: true, // S'adapte au contenu, ne prend pas l'infini de l'écran.
                  physics: const NeverScrollableScrollPhysics(), // Désactive scroll car dans un SingleChildScrollView principal.
                  itemCount: _students.length, // Taille des faux élèves.
                  itemBuilder: (context, index) { // Dessine ligne par ligne.
                    final student = _students[index]; // L'étudiant courant.
                    final isChecked = _selectedStudents.contains(student); // Vérifie s'il est dans le "Set" local des gens sélectionnés.
                    return CheckboxListTile( // Ligne native de case à cocher.
                      title: Text(student, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, color: AppColors.mainText(context))), // Nom de l'élève.
                      value: isChecked, // État de la coche.
                      activeColor: AppColors.accentBlue, // Bleu quand cliqué.
                      onChanged: (bool? value) { // Lors de l'appui sur la case.
                        setState(() { // Re-rend l'écran.
                          if (value == true) { // Si coché.
                            _selectedStudents.add(student); // On le met dans le panier virtuel.
                          } else { // Si décoché.
                            _selectedStudents.remove(student); // On le retire du panier virtuel.
                          } // Fin condition coche.
                        }); // Fin de modification d'état.
                      }, // Fin de l'action onChanged.
                    ); // Fin ligne élève avec coche.
                  }, // Fin item Builder élèves individuels.
                ), // Fin construction liste élèves.
              ), // Fin conteneur encadré élèves.
            ], // Fin bloc conditionnel (if-else spread operator).
            
            const SizedBox(height: 40), // Écartement bas pour le gros bouton final.
            
            SizedBox( // Wrapper pour régler la largeur du CTA.
              width: double.infinity, // Bouton 100% largeur.
              child: ElevatedButton( // Bouton proéminent de validation.
                onPressed: _createRoom, // Appel de la fonction asynchrone finale.
                style: ElevatedButton.styleFrom( // Peinture du bouton de soumission.
                  backgroundColor: AppColors.accentBlue, // Charte ISET Sisi.
                  padding: const EdgeInsets.symmetric(vertical: 16), // Haut et facilement cliquable.
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // Bords ronds amicaux.
                ), // Fin paramètres de bouton.
                child: Text("Créer le salon de Chat", style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)), // Message d'incitation final.
              ), // Fin instance bouton validation UI.
            ), // Fin Wrapper width CTA bouton !
            
            const SizedBox(height: 20), // Protection de fond d'écran.
          ], // Fin layout principal enfants colonne Formulaire ChatRoom.
        ), // Fin structure colonne.
      ), // Fin ascenseur page globale.
    ); // Fin de la déclaration du Scaffold.
  } // Fin méthode exécutive de build UI Widget.
} // Clôture absolue du fichier de création du salon Chat Enseignant.
