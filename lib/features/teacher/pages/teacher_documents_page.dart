import 'package:flutter/material.dart'; // Composants visuels de base de Flutter.
import 'package:google_fonts/google_fonts.dart'; // Typographie personnalisée.
import 'package:file_selector/file_selector.dart'; // Sélection de fichier native.
import 'package:url_launcher/url_launcher.dart'; // Ouverture du fichier.
import '../../../core/theme/app_colors.dart'; // Thème couleur global.

class TeacherDocumentsPage extends StatefulWidget { // Page de gestion et de dépôt des documents pédagogiques.
  const TeacherDocumentsPage({super.key}); // Définition du composant constant parent.

  @override // Prépare l'attachement de l'état asynchrone mutatif.
  State<TeacherDocumentsPage> createState() => _TeacherDocumentsPageState(); // Lie à son homologue Stateful.
} // Fin composant parent.

class _TeacherDocumentsPageState extends State<TeacherDocumentsPage> { // État responsable de l'UI et data des documents.
  final List<Map<String, String>> _uploadedDocs = [ // Registre "mémoire cache" simulant les documents déjà uploadés sur le cloud.
    {'name': 'Cours_Chap1_Mobile.pdf', 'class': 'DSI 2', 'size': '2.4 MB', 'type': 'pdf', 'date': 'Hier'}, // Exemple PDF.
    {'name': 'TD_Securite_Systeme.docx', 'class': 'RSI 2', 'size': '1.1 MB', 'type': 'doc', 'date': '12 Mai'}, // Exemple Word.
  ]; // Fin mock base.

  void _showUploadDialog() { // Modale activée par le bouton pour lancer le processus de soumission de cours.
    showDialog( // Affiche une pop-up centrale standard du système plutôt qu'un tiroir bas pour cet usage.
      context: context, // Navigation courante.
      builder: (context) { // Le dessinateur de la modale.
        String selectedClass = 'DSI 2'; // Variable locale temporaire initialisée à la première classe.
        return StatefulBuilder( // Utilitaire puissant qui permet de créer un sous-état indépendant just pour rafraîchir dynamiquement l'intérieur d'une modale !
          builder: (context, setDialogState) { // Outil setDialogState (qui remplace setState dans ce contexte précis).
            return AlertDialog( // Cadre de dialogue système "Alerte".
              backgroundColor: AppColors.cardBg(context), // Toujours se conformer au thème courant clair/sombre.
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Angles constants.
              title: Text("Partager un document", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.mainText(context))), // En-tête.
              content: Column( // Corps de la pop-up vertical.
                mainAxisSize: MainAxisSize.min, // Restreint la taille à l'indispensable strict.
                crossAxisAlignment: CrossAxisAlignment.start, // Accroche gauche standard texte.
                children: [ // Inputs du formulaire.
                  Text("Sélectionnez la classe destinataire :", style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.mutedText(context))), // Instruction descriptive de l'étape.
                  const SizedBox(height: 10), // Écart.
                  Container( // Sélecteur déroulant encapsulé (Dropdown Menu).
                    padding: const EdgeInsets.symmetric(horizontal: 12), // Protège les bordures.
                    decoration: BoxDecoration( // Encadré de sélection.
                      border: Border.all(color: AppColors.borderColor(context)), // Ligne de pourtour.
                      borderRadius: BorderRadius.circular(8), // Bords doux.
                    ), // Fin decoration.
                    child: DropdownButtonHideUnderline( // Supprime la ligne grise disgracieuse de base.
                      child: DropdownButton<String>( // Outil de sélection interactif natif.
                        isExpanded: true, // Prend toute la largeur de sa boîte Container.
                        value: selectedClass, // La sélection en cours (DSI 2).
                        items: ['DSI 2', 'RSI 2', 'MDW 3'].map((String val) { // Construit la liste à la volée.
                          return DropdownMenuItem<String>( // Une ligne de choix.
                            value: val, // Sa vraie valeur.
                            child: Text(val, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600)), // Le texte affiché.
                          ); // Fin item.
                        }).toList(), // Transforme le tout en liste widget compatible.
                        onChanged: (newVal) { // S'il clique un autre choix.
                          if (newVal != null) { // Si c'est valide.
                            setDialogState(() => selectedClass = newVal); // ALORS : On utilise bien le setDialogState du composant parent "StatefulBuilder" pour forcer le Dropdown à se redessiner avec la nouvelle sélection !
                          } // Fin sécurité null.
                        }, // Fin event Change.
                      ), // Fin Dropdown natif.
                    ), // Fin Hide Underline Widget.
                  ), // Fin Sélecteur classe.
                  const SizedBox(height: 24), // Écartement vers l'action de téléchargement (Upload).
                  Center( // Met le gros bouton au milieu.
                    child: GestureDetector( // Capture les clics tactiles de la boîte.
                      onTap: () { // Action d'ouverture d'un explorateur de fichier local téléphone OS.
                        Navigator.pop(context); // Cache immédiatement le dialogue pour lancer l'action !
                        _simulateFileUpload(selectedClass); // Transmet l'intention asynchrone en lui donnant la classe cible choisie à cet instant T.
                      }, // Fin action clic.
                      child: Container( // Zone graphique de dépôt ("Drag & Drop / Pick").
                        width: double.infinity, // Largeur 100%.
                        padding: const EdgeInsets.symmetric(vertical: 30), // Grosse aération (gros rectangle).
                        decoration: BoxDecoration( // Design de zone d'importation.
                          color: AppColors.accentBlue.withValues(alpha: 0.05), // Teinte ISET bleue subtilement en filigrane pour le fond de la boîte pointillée de upload.
                          borderRadius: BorderRadius.circular(12), // Arrondis box.
                          border: Border.all(color: AppColors.accentBlue.withValues(alpha: 0.5), style: BorderStyle.solid), // Faux "Dashed" border en dur (souvent implémenté avec package DashedRect mais on utilise solid simple ici).
                        ), // Fin config zone de glisser déposer.
                        child: Column( // Pile centrée avec icône et incitation.
                          children: [ // Éléments d'invite upload.
                            const Icon(Icons.cloud_upload_rounded, size: 40, color: AppColors.accentBlue), // Énorme nuage ISET upload incitatif.
                            const SizedBox(height: 12), // Vide.
                            Text("Sélectionner un fichier\n(PDF, Word, PPT...)", textAlign: TextAlign.center, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.accentBlue, fontWeight: FontWeight.w600)), // Double ligne explicative d'import.
                          ], // Fin contenu boîte de chargement.
                        ), // Fin disposition colonne upload.
                      ), // Fin cadre d'upload complet interactif.
                    ), // Fin du capteur de touché.
                  ), // Fin du centrage composant action import.
                ], // Fin liste enfants du corps central dialogue AlertDialog.
              ), // Fin colonne des inputs dialogue partagé.
              actions: [ // Boutons de sortie en bas (fermeture de l'alerte).
                TextButton( // Bouton simple texte Annuler discret.
                  onPressed: () => Navigator.pop(context), // Annule tout le processus modal sans rien enregistrer localement.
                  child: Text("Annuler", style: GoogleFonts.plusJakartaSans(color: AppColors.mutedText(context))), // Label grisé clair peu attractif.
                ), // Fin du boutton escape.
              ], // Fin actions dialogue.
            ); // Fin AlertDialog composant OS natif central Flutter.
          }, // Fin bloc dessinateur de sous-état StatefulBuilder.
        ); // Fin StatefulBuilder (Astuce pour animer des modales indépendamment).
      }, // Fin builder de showDialog d'origine.
    ); // Appel natif ouverture de flux d'alert dialogue.
  } // Fin méthode d'ouverture flux Upload (Dialogue -> FilePicker).

  void _simulateFileUpload(String targetClass) async { // Processus asynchrone de chargement de fichier (fake FilePicker+Upload Cloud Firebase).
    const XTypeGroup typeGroup = XTypeGroup( // Définition des formats autorisés.
      label: 'documents', // Libellé OS.
      extensions: <String>['pdf', 'doc', 'docx', 'ppt', 'pptx'], // Extensions.
    ); // Fin du filtre.

    final XFile? file = await openFile(acceptedTypeGroups: <XTypeGroup>[typeGroup]); // Ouvre l'explorateur natif de l'OS.
    if (file == null) return; // Si l'utilisateur annule, on arrête.

    if (!context.mounted) return; // Sécurité contextuelle.
    ScaffoldMessenger.of(context).showSnackBar( // Immédiate confirmation visuelle bas d'écran qu'il se passe un truc technique au système.
      const SnackBar(content: Text("Téléversement du fichier en cours..."), duration: Duration(seconds: 1)), // L'étape 1 virtuelle est rapide.
    ); // Fin toast information pick.
    
    await Future.delayed(const Duration(seconds: 2)); // SIMULATION réseau ou d'ouverture OS natif : attend 2000 ms.
    
    setState(() { // Modifie dynamiquement les données pour afficher le nouveau résultat instantanément dans le layout rafraîchi de Flutter.
      _uploadedDocs.insert(0, { // Fonction qui pousse en toute première place au SOMMET de la liste List<Map>.
        'name': file.name, // Vrai nom.
        'class': targetClass, // La donnée transmise dynamiquement par l'utilisateur lors du "setDialogState" (Cible DSI 2 par exemple).
        'size': '4.2 MB', // Taille bidon.
        'type': file.name.split('.').last.toLowerCase(), // Type simulé strict.
        'date': 'À l\'instant', // Marqueur temporel UX.
        'path': file.path, // Chemin local du vrai fichier sélectionné !
      }); // Fin de l'insertion de tableau.
    }); // Fin ordre de rafraîchissement set state global page !

    if (context.mounted) { // Assure qu'entre les 2 secondes d'attente l'utilisateur n'a pas fermé la fenêtre (Crash protection standard de Flutter v3.x Async).
      ScaffoldMessenger.of(context).showSnackBar( // Toast final positif !
        const SnackBar( // Widget Toast.
          content: Text("Le document a été envoyé avec succès à la classe !"), // Réussite.
          backgroundColor: AppColors.tileGreen, // Un fond couleur pomme de succès positif affirmé.
        ), // Config SnackBar validation.
      ); // Fin toast final de soumission.
    } // Fin booléen de sécurité de frame mounted.
  } // Fin de processus simulé d'envoi document serveur.

  IconData _getFileIcon(String type) { // Fonction utilitaire matchant un type en string ("pdf") en son équivalent Icône.
    switch (type.toLowerCase()) { // Analyse chaîne de caractère (assure en minuscule case-insensitive).
      case 'pdf': return Icons.picture_as_pdf_rounded; // Si PDF, icône standard pdf.
      case 'doc': // Ou.
      case 'docx': return Icons.description_rounded; // Si traitement de texte word, document neutre écrit.
      default: return Icons.insert_drive_file_rounded; // Option par défaut si extension alien.
    } // Sortie branchement conditionnel.
  } // Fin utilitaire convertisseur en icônes visuelles matérielles.

  Color _getFileColor(String type) { // Helper d'UX pour extraire et lier des codes couleurs précis par extension de doc.
    if (type.toLowerCase() == 'pdf') return const Color(0xFFEF4444); // Rouge Acrobat classique pour le PDF.
    if (type.toLowerCase().startsWith('doc')) return const Color(0xFF3B82F6); // Bleu royal Microsoft basique pour le DOCX.
    if (type.toLowerCase().startsWith('ppt')) return const Color(0xFFF59E0B); // Orange pour PowerPoint.
    return Colors.grey; // Couleur générique non-reconnue.
  } // Fin fonction de peinture typographique de types de doc.

  void _showDocOptions(BuildContext context, Map<String, String> doc) { // Menu contextuel du fichier.
    showModalBottomSheet( // Ouvre un panneau bas interactif.
      context: context, // Contexte actuel.
      backgroundColor: Colors.transparent, // Fond invisible pour notre encart arrondi.
      builder: (_) => Container( // Corps du Bottom Sheet.
        decoration: BoxDecoration( // Mise en forme.
          color: AppColors.cardBg(context), // S'adapte au mode nuit.
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), // Arrondis en haut.
        ), // Fin décoration.
        padding: const EdgeInsets.all(24), // Marges.
        child: Column( // Liste verticale des actions.
          mainAxisSize: MainAxisSize.min, // Se compresse.
          children: [ // Éléments :
            Container(width: 36, height: 4, decoration: BoxDecoration(color: AppColors.mutedText(context).withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2))), // Pillule de drag.
            const SizedBox(height: 16), // Aération.
            Text(doc['name']!, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 16), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis), // Titre du doc.
            const SizedBox(height: 20), // Écart Actions.
            _actionTile(context, Icons.visibility_rounded, "Aperçu / Télécharger", const Color(0xFF3B82F6), () => _launchDoc(doc)), // Action 1 : Ouvrir.
            const SizedBox(height: 10), // Écart bouton.
            _actionTile(context, Icons.delete_rounded, "Supprimer", AppColors.tileRed, () { // Action 2 : Supprimer.
              Navigator.pop(context); // Ferme modal.
              setState(() => _uploadedDocs.remove(doc)); // Retire du tableau.
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Document supprimé avec succès."), backgroundColor: AppColors.tileRed)); // Alerte.
            }), // Fin Bouton Suppression.
            const SizedBox(height: 20), // Vide en bas.
          ], // Fin enfants.
        ), // Fin colonne.
      ), // Fin container modal.
    ); // Fin bottom sheet appel.
  } // Fin menu options.

  Future<void> _launchDoc(Map<String, String> doc) async { // Lancement natif du fichier.
    Navigator.pop(context); // Ferme le modal menu.
    String path = doc['path'] ?? 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf'; // Cherche le vrai chemin local OU un Fallback W3C si mock de base de données.
    final uri = Uri.parse(path.startsWith('http') ? path : 'file:///$path'); // Adapte le protocole du lien.
    
    try { // Tente.
      if (await canLaunchUrl(uri)) { // Vérifie possibilité système.
        await launchUrl(uri, mode: LaunchMode.externalApplication); // Expulse et ouvre.
      } else { // Si OS ne reconnaît pas file:// (souvent le cas des mocks Android non parsés).
        final fallbackUri = Uri.parse('https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf'); // Fallback sûr !
        await launchUrl(fallbackUri, mode: LaunchMode.externalApplication); // Lance.
      } // Fin Condition.
    } catch (e) { // Crash OS.
      if (mounted) { // Sécurité.
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Impossible de prévisualiser ce fichier sur votre téléphone."))); // Message.
      } // Fin secu.
    } // Fin try.
  } // Fin _launchDoc.

  Widget _actionTile(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) { // Dessin d'un gros bouton de modal.
    return GestureDetector( // Capteur.
      onTap: onTap, // Relai de fonction.
      child: Container( // Touche pleine.
        width: double.infinity, // Large.
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // Epais.
        decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)), // Pastel Iset.
        child: Row( // Aligne icône et texte.
          children: [ // Lignes.
            Icon(icon, color: color, size: 20), // Icône.
            const SizedBox(width: 12), // Marges.
            Text(label, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.mainText(context))), // Texte lourd.
          ], // Fin ligne interne.
        ), // Fin Row.
      ), // Fin Touche.
    ); // Fin Gestures.
  } // Fin constructeur de bouton action.

  @override // Injection et lancement du flux de création du Widget au sein du context App parent central.
  Widget build(BuildContext context) { // Surcharge de la construction de base pour renvoyer le UI.
    return Scaffold( // Tissu UI maître Scaffold.
      backgroundColor: AppColors.scaffoldBg(context), // Adaptable fond mode Nuit / Jour de ISET Sisi platform.
      appBar: AppBar( // En-tête.
        title: Text( // Nom.
          "Mes Documents", // Libellé en clair demandé au menu.
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.headerText(context)), // Bold classique ISET.
        ), // Objet texte titre.
        backgroundColor: AppColors.cardBg(context), // Harmonisation avec design système carte.
        iconTheme: IconThemeData(color: AppColors.headerText(context)), // Teinte cohérente flèche retour.
      ), // Fin config AppBar documents page header layout.
      
      body: _uploadedDocs.isEmpty // Test état : le tableau mocké peut-il être nul/vide ?
          ? Center( // Au cas où le prof viendrait d'arriver au semestre, zéro cours en bdd locale ! On affiche l'écran de bienvenue vide au milieu du vide.
              child: Column( // Empile une icône grisée et un texte de soutien en cas de liste vierge !
                mainAxisAlignment: MainAxisAlignment.center, // Centrage hauteur.
                children: [ // Icône + texte.
                  Icon(Icons.folder_off_outlined, size: 60, color: AppColors.mutedText(context).withValues(alpha: 0.3)), // Folder barré gris perle fantomatique.
                  const SizedBox(height: 16), // Espacement message vide.
                  Text("Aucun document partagé", style: GoogleFonts.plusJakartaSans(fontSize: 16, color: AppColors.mutedText(context))), // Message "State Zero" vide.
                ], // Enfants column centrage de State 0.
              ), // Fin Layout vide centre.
            ) // Fin UI condition nulle.
          : ListView.builder( // Sinon, (et on a mis des "mocks" donc il n'est jamais vide en test), alors affiche notre liste de données scrollables à l'infini (Performances fluides avec builder) !
              padding: const EdgeInsets.all(16), // Protège l'écran global.
              itemCount: _uploadedDocs.length, // Se base sur le nombre d'entrées du registre array des documents publiés.
              itemBuilder: (context, index) { // Construira dynamiquement CHAQUE élément.
                final doc = _uploadedDocs[index]; // Extraie l'instance JSON simple du document pointé N°.
                final iconColor = _getFileColor(doc['type']!); // Applique le helper utilitaire colorimétrique (Bleu/Rouge...).
                
                return Card( // Englobe de manière élégante et matérielle chaque ligne de fichier publié du professeur.
                  margin: const EdgeInsets.only(bottom: 12), // Saute un bloc vers le bas entre les tuiles documents listées.
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Arrondis standard.
                  color: AppColors.cardBg(context), // Fond adaptable clair ou sombre.
                  elevation: 1, // Une très faible ombre de présence à l'écran natif.
                  child: ListTile( // Structure complexe intégrée gérant la ligne type "Listes de paramètre Apple".
                    contentPadding: const EdgeInsets.all(12), // Marges aérées.
                    leading: Container( // Le petit bloc de gauche visuel.
                      padding: const EdgeInsets.all(10), // Coussin d'icône.
                      decoration: BoxDecoration( // Mise en forme colorée ISET logo base type.
                        color: iconColor.withValues(alpha: 0.1), // Transparence 10% pour l'arrière fond d'icône ("Soft Design").
                        borderRadius: BorderRadius.circular(12), // Arrondis doux du sous-bloc.
                      ), // Fin décoration.
                      child: Icon(_getFileIcon(doc['type']!), color: iconColor, size: 28), // Génère l'icône de base "Word / Pdf" avec sa bonne teinte forte.
                    ), // Fin enveloppe Leading Icône Fichier du composant natif.
                    title: Text( // Le titre dominant au centre-haut.
                      doc['name']!, // Affiche 'Cours_Mobile.pdf' etc.
                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.mainText(context)), // Contraste lourd.
                      maxLines: 1, // Empêche de déborder un texte interminable et casser l'UI.
                      overflow: TextOverflow.ellipsis, // Si ça dépasse la largeur, on ajoute des points de suspensions "..." automatiques !
                    ), // Titre géré propre.
                    subtitle: Column( // Pile sous le titre gérant les descriptions secondaires de fichiers (poids, destination...).
                      crossAxisAlignment: CrossAxisAlignment.start, // Bloc texte à gauche standard.
                      children: [ // Textes.
                        const SizedBox(height: 6), // Écart avec le titre.
                        Row( // Ligne horizontale pour infos parallèles ("Destinataire | Poids").
                          children: [ // Widgets métadonnées documents secondaires bas.
                            Container( // Tag petite info "DSI 2".
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), // Dense.
                              decoration: BoxDecoration(color: AppColors.accentBlue.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)), // Tag bleu clair très petit.
                              child: Text(doc['class']!, style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.accentBlue)), // L'information de la classe reliée en bleu pur.
                            ), // Fin de l'encart tag classe receveuse.
                            const SizedBox(width: 8), // Aération latérale pointillée.
                            Text("${doc['size']} • ${doc['date']}", style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.mutedText(context))), // Combinatoire de la chaîne info (2MB • 12 Mai) en gris classique et petit.
                          ], // Fin composition information secondaire bas de tuile doc list view.
                        ), // Fin Row Meta données infos détails doc enseignant uploader.
                      ], // Fin column sous-titres tuile doc.
                    ), // Fin Subtitle Widget de ListTile Flutter natif complet !
                    trailing: IconButton( // L'action tout au fond à droite ("Options actions sur doc").
                      icon: Icon(Icons.more_vert_rounded, color: AppColors.mutedText(context)), // L'icône du menu de contexte "Kebab menu / Les 3 petits points".
                      onPressed: () => _showDocOptions(context, doc), // Ouvre le vrai sous-menu développé avec Aperçu et Supprimer !
                    ), // Fin du Trailing composant de fermeture de liste Tuile Flutter List layout.
                  ), // Fin du ListTile complexe gérant le composant total natif de liste des fichiers enseignant de classe !
                ); // Fin Card tuile liste.
              }, // Fin fonction créatrice d'items listes.
            ), // Fin condition body liste réelle chargée de l'écran enseignant upload manager UI UX ISET !

      floatingActionButton: FloatingActionButton.extended( // Le bouton principal d'action, allongé et étendu (Pilule géante), tout en bas !!
        onPressed: _showUploadDialog, // L'action maître qui lance et ouvre la modale (pop-up) demandant de Choisir une Classe et déclencher la sélection !
        backgroundColor: AppColors.accentBlue, // Utilisant l'ISET Charte graphique pure.
        icon: const Icon(Icons.add_rounded, color: Colors.white), // Flanquée de sa petite croix standard de création native pour UX positive user-friendly claire.
        label: Text("Nouveau", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.white)), // Le Label clair disant de Partager / Nouveau / Upload fichier.
      ), // Fin bouton Flottant d'action principale d'ajout Document File.
    ); // Fin et Clôture finale de l'instance Scaffold fondatrice du screen Document Upload Enseignant ISET SISI.
  } // Fin méthode Build du State widget complet de page document manager.
} // Fin stricte du fichier.
