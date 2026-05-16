import 'package:flutter/material.dart'; // Importer les bibliothèques d'interface de Flutter.
import 'package:google_fonts/google_fonts.dart'; // Importation pour la typographie personnalisée Plus Jakarta Sans.
import '../../../core/theme/app_colors.dart'; // Importation des variables de couleur de l'application.

class TeacherGradesPage extends StatefulWidget { // Page de bloc-notes personnel (Stateful car dynamique CRUD).
  const TeacherGradesPage({super.key}); // Constructeur standard.

  @override // Annotation de surcharge de fonction.
  State<TeacherGradesPage> createState() => _TeacherGradesPageState(); // Associe l'état mutable au widget.
} // Fin de déclaration de la page de Notes.

class _TeacherGradesPageState extends State<TeacherGradesPage> { // Classe contenant l'état des mémos de l'enseignant.
  final List<Map<String, String>> _notes = [ // Base de données locale de mock pour les notes.
    {'title': 'Rappel de DS', 'content': 'Préparer les copies d\'examen pour la classe DSI 2 ce vendredi.', 'date': '15 Mai 2026'}, // Note pré-existante 1.
    {'title': 'Réunion pédagogique', 'content': 'Discuter du nouveau programme de développement mobile avec le département.', 'date': '12 Mai 2026'}, // Note pré-existante 2.
  ]; // Fin d'initialisation de liste mémoire.

  void _showNoteEditor({Map<String, String>? note, int? index}) { // Fonction ouvrant le formulaire de Création/Édition.
    final titleController = TextEditingController(text: note?['title'] ?? ''); // Contrôleur du champ titre, prérempli si édition.
    final contentController = TextEditingController(text: note?['content'] ?? ''); // Contrôleur du texte long, prérempli si modification.

    showModalBottomSheet( // Ouverture d'une fenêtre coulissante modale depuis le bas.
      context: context, // Contexte UI parent.
      isScrollControlled: true, // Laisse la feuille s'étendre tout en haut de l'écran (pour gérer le clavier ouvert).
      backgroundColor: Colors.transparent, // Efface le fond natif pour appliquer nos propres bordures.
      builder: (context) { // Construit l'intérieur du Bottom Sheet.
        return Container( // Enveloppe du contenu d'édition.
          padding: EdgeInsets.only( // Paddings dynamiques.
            bottom: MediaQuery.of(context).viewInsets.bottom + 20, // Empêche le clavier virtuel d'écraser le champ de texte ! Très important.
            left: 20, // Marge gauche.
            right: 20, // Marge droite.
            top: 20, // Marge haute interne.
          ), // Fin configuration padding.
          decoration: BoxDecoration( // Design de la feuille.
            color: AppColors.cardBg(context), // Fond adaptable selon le mode nuit/jour de l'ISET.
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)), // Seulement les coins supérieurs sont arrondis.
          ), // Fin décoration.
          child: Column( // Alignement vertical des champs.
            mainAxisSize: MainAxisSize.min, // La feuille s'adapte à la hauteur minimale de son contenu interne.
            crossAxisAlignment: CrossAxisAlignment.start, // Tout est aligné à gauche.
            children: [ // Liste des éléments du formulaire.
              Text( // Titre dynamique de l'action.
                note == null ? "Nouvelle note personnelle" : "Modifier la note", // Si 'note' est null, on crée, sinon on édite.
                style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.mainText(context)), // Style du texte grand.
              ), // Fin du widget titre modal.
              const SizedBox(height: 16), // Espacement avec le premier champ.
              TextField( // Zone de saisie du titre court.
                controller: titleController, // Branche le contrôleur mémoire de Flutter.
                decoration: InputDecoration( // Mise en forme de l'entrée.
                  labelText: "Titre du mémo", // Texte d'indication.
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), // Cadre du champ.
                ), // Fin de la décoration de champ.
              ), // Fin du TextField Titre.
              const SizedBox(height: 12), // Espacement entre champs.
              TextField( // Zone de saisie du gros contenu du rappel.
                controller: contentController, // Branche le second contrôleur texte.
                maxLines: 5, // Ce champ permet d'écrire un paragraphe entier.
                decoration: InputDecoration( // Mise en forme visuelle.
                  labelText: "Contenu ou rappel", // Étiquette du champ texte long.
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), // Bordures identiques.
                  alignLabelWithHint: true, // Indispensable avec 'maxLines', colle le label tout en haut au lieu du centre.
                ), // Fin décoration contenu long.
              ), // Fin TextField principal.
              const SizedBox(height: 20), // Écart avant le bouton valider.
              SizedBox( // Wrapper pour contrôler la taille du bouton.
                width: double.infinity, // Oblige le bouton à prendre 100% de la largeur.
                child: ElevatedButton( // Bouton coloré de sauvegarde en base (locale ici).
                  onPressed: () { // Action de sauvegarde asynchrone lors du clic.
                    if (titleController.text.isNotEmpty && contentController.text.isNotEmpty) { // Validation simple du formulaire, empêche la création vide.
                      setState(() { // Indique à Flutter qu'il doit rafraîchir la liste affichée en arrière-plan !
                        if (note == null) { // Mode "Création d'une toute nouvelle Note".
                          _notes.insert(0, { // Insère au tout début du tableau l'objet.
                            'title': titleController.text, // Sauve le texte saisi au clavier comme Titre.
                            'content': contentController.text, // Sauve le corps saisi.
                            'date': "Aujourd'hui", // Date statique ou simulée de la création immédiate.
                          }); // Fin de l'instruction d'ajout.
                        } else { // Mode "Mise à jour / Édition (Update) d'une Note".
                          _notes[index!] = { // Cible l'index précis de la liste à écraser.
                            'title': titleController.text, // Modifie Titre.
                            'content': contentController.text, // Modifie Contenu.
                            'date': "Modifié à l'instant", // Date de mise à jour.
                          }; // Fin instruction d'écrasement mémoire.
                        } // Fin conditionnalité CRUD.
                      }); // Fin du processus SetState.
                      Navigator.pop(context); // Rabat la feuille modale pour retourner à la vue liste propre.
                    } // Fin vérification de validité.
                  }, // Fin de la fonction de validation.
                  style: ElevatedButton.styleFrom( // Peinture du bouton action.
                    backgroundColor: AppColors.accentBlue, // Utilise la couleur primaire ISET bleue.
                    padding: const EdgeInsets.symmetric(vertical: 16), // Hauteur confortable.
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // Coins arrondis sympathiques.
                  ), // Fin description bouton.
                  child: Text("Sauvegarder", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.white)), // Le texte du bouton lui-même.
                ), // Fin de l'instance du bouton.
              ), // Fin de la boîte du bouton limitant.
            ], // Fin liste enfants formulaire création/update.
          ), // Fin Column layout du tiroir modal.
        ); // Fin Container modal intérieur.
      }, // Fin fonction de construction interne de la modale.
    ); // Fin de la commande d'ouverture système.
  } // Fin globale méthode éditeur textuel.

  void _deleteNote(int index) { // Méthode de destruction (Delete) du CRUD.
    setState(() { // Ordonne le rafraîchissement d'UI de suppression.
      _notes.removeAt(index); // Efface physiquement la note de la liste mémoire au rang spécifique.
    }); // Fin ordre de peinture.
    ScaffoldMessenger.of(context).showSnackBar( // Notification courte de réalisation en bas (Toast).
      const SnackBar(content: Text("Note supprimée."), duration: Duration(seconds: 2)), // Le contenu texte informatif.
    ); // Fin affichage toast.
  } // Fin méthode destruction.

  @override // Construction native.
  Widget build(BuildContext context) { // Rend la page des mémos à l'écran.
    return Scaffold( // Tissu de base avec Appbar.
      backgroundColor: AppColors.scaffoldBg(context), // Fond gris ou noir.
      appBar: AppBar( // Barre classique du sommet.
        title: Text( // Nom.
          "Notes Personnelles", // Renommage implicite demandé par le cahier des charges "Mémos".
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.headerText(context)), // Typo gras.
        ), // Fin libellé titre.
        backgroundColor: AppColors.cardBg(context), // Couleur header standard.
        iconTheme: IconThemeData(color: AppColors.headerText(context)), // Thème du chevron back.
      ), // Fin de la définition top.
      body: _notes.isEmpty // Condition d'affichage : si le tableau _notes est 100% vide (length == 0).
          ? Center( // Auquel cas, affiche un placeholder parfaitement centré vertical et horizontal.
              child: Text("Aucune note. Appuyez sur + pour en créer une.", style: GoogleFonts.plusJakartaSans(color: AppColors.mutedText(context))), // Le texte indiquant qu'il faut agir.
            ) // Fin de la vue Vide.
          : ListView.builder( // S'il y a de la donnée, rend une liste optimisée paresseuse.
              padding: const EdgeInsets.all(16), // Espacement global du body.
              itemCount: _notes.length, // Nombres d'objets cartes mémos.
              itemBuilder: (context, index) { // Fonction bouclant pour créer "n" éléments de vues.
                final note = _notes[index]; // Récupère le mémo pointé par la boucle itérative.
                return Card( // Englobeur de mémo (la fiche elle-même).
                  margin: const EdgeInsets.only(bottom: 12), // Décolle les cartes d'un bloc.
                  elevation: 1, // Très légère ombre.
                  color: AppColors.cardBg(context), // Peint la fiche avec surface standard dynamique.
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Les fameux arrondis ISET constants.
                  child: Padding( // Cale le texte vers l'intérieur pour le protéger des bords.
                    padding: const EdgeInsets.all(16), // Aération uniforme carte.
                    child: Column( // Pile de texte (Title -> Date -> Content).
                      crossAxisAlignment: CrossAxisAlignment.start, // Bloc typographique calé côté opposé de lecture (gauche).
                      children: [ // Les noeuds textes.
                        Row( // Ligne supérieure, contient le titre ET le menu de gestion (Éditer/Supprimer).
                          mainAxisAlignment: MainAxisAlignment.spaceBetween, // Repousse le titre et le menu aux angles opposés.
                          children: [ // Enfant titre / menu.
                            Expanded( // Le texte du titre doit pouvoir s'enrouler s'il est un peu long pour éviter une cassure de layout Flutter.
                              child: Text( // Titre.
                                note['title']!, // Force unwrap.
                                style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.mainText(context)), // Titre fort.
                              ), // Fin objet texte gras titre note.
                            ), // Fin de l'expansion du titre.
                            PopupMenuButton<String>( // Bouton générant un menu contextuel "3 petits points" natif matériel d'OS.
                              icon: Icon(Icons.more_horiz_rounded, color: AppColors.mutedText(context)), // Icône points de suspension discrets gris.
                              onSelected: (value) { // Action exécutée à la sélection d'un item du mini menu.
                                if (value == 'edit') { // Si le prof clique "Modifier".
                                  _showNoteEditor(note: note, index: index); // Rappelle l'éditeur en y injectant les données existantes.
                                } else if (value == 'delete') { // S'il clique "Supprimer".
                                  _deleteNote(index); // Invoque le Destructeur d'index pointé.
                                } // Fin branchement logique d'action CRUD.
                              }, // Fin logique action.
                              itemBuilder: (BuildContext context) => [ // Liste des éléments cliquables à l'intérieur de la "bulle popup".
                                const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Modifier')])), // Item d'édition contenant icône+texte français.
                                PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: Colors.red, size: 18), const SizedBox(width: 8), const Text('Supprimer', style: TextStyle(color: Colors.red))])), // Item fatal rouge de destruction.
                              ], // Fin tableau d'éléments sous-menu "More".
                            ), // Fin PopupMenu bouton option de gestion de note.
                          ], // Fin éléments ligne de tête.
                        ), // Fin Row haut.
                        Text( // Petit sous-titre indiquant le timestamp ou le jour du mémo !
                          note['date']!, // La clé 'date'.
                          style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.accentBlue, fontWeight: FontWeight.w600), // En bleu clair affirmé ISET SISI.
                        ), // Fin de l'affichage date.
                        const SizedBox(height: 12), // Sépare le header texte long.
                        Text( // Corps entier du mémo ("La viande du burger").
                          note['content']!, // Contenu forcé.
                          style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.mainText(context).withValues(alpha: 0.8), height: 1.4), // Typo avec hauteur de ligne confortable de lecture aérée et opacité 80%.
                        ), // Fin du contenu textuel complet.
                      ], // Fin arborescence de la carte Postit.
                    ), // Fin Column organisatrice verticale de carte.
                  ), // Fin Padding encapsulant les données.
                ); // Fin production itérative Card.
              }, // Fin builder pattern de liste.
            ), // Fin condition de bloc body.
      floatingActionButton: FloatingActionButton( // Le très classique et efficace bouton (+) flottant des applications mobiles standards !
        onPressed: () => _showNoteEditor(), // Un clic "Create" envoie une demande vide à la fonction formulaire pour une création totale !
        backgroundColor: AppColors.accentBlue, // Rond bleu vif ISET.
        child: const Icon(Icons.add, color: Colors.white), // Symbole signe croix mathématique plus en blanc (Ajouter).
      ), // Fin bouton création flotteur en bas droit d'interface.
    ); // Fin de configuration globale de la page Widget.
  } // Fin fonction exécution render.
} // Fin complète de la page Mémos Enseignants !
