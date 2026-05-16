import 'package:flutter/material.dart'; // Importation du framework UI de base.
import 'package:google_fonts/google_fonts.dart'; // Importation des typographies Google.
import 'package:url_launcher/url_launcher.dart'; // Paquet permettant d'ouvrir des liens web ou fichiers externes.
import 'package:intl/intl.dart'; // Paquet pour le formatage des dates et la localisation.
import 'package:share_plus/share_plus.dart'; // Paquet de partage natif pour l'option Partager.
import 'package:shared_preferences/shared_preferences.dart'; // Stockage local pour les favoris.
import 'package:easy_localization/easy_localization.dart'; // Importation de Easy Localization
import '../../../core/theme/app_colors.dart'; // Thème centralisé.
import '../../../core/services/api_service.dart'; // Service d'accès aux données.

// ─── Data Models ───────────────────────────────────────────────────────────── // Définition de la structure des données documentaires.

enum DocCategory { all, cours, td, tp, examens, administratif } // Énumération listant toutes les catégories de documents possibles.

extension DocCategoryLabel on DocCategory { // Extension ajoutant des méthodes et attributs visuels à l'énumération.
  String get label { // Renvoie le libellé en clair (Français) correspondant au type énuméré.
    switch (this) { // Switch sur l'instance courante.
      case DocCategory.all: return 'Tous'; // Le filtre global.
      case DocCategory.cours: return 'Cours'; // Les supports de cours magistraux.
      case DocCategory.td: return 'TD'; // Travaux Dirigés.
      case DocCategory.tp: return 'TP'; // Travaux Pratiques.
      case DocCategory.examens: return 'Examens'; // Sujets passés.
      case DocCategory.administratif: return 'Admin'; // Pièces administratives, relevés.
    } // Fin switch.
  } // Fin getter label.

  IconData get icon { // Fournit l'icône correspondante à la catégorie.
    switch (this) { // Détection du type.
      case DocCategory.all: return Icons.grid_view_rounded; // Icône de grille pour la vue globale.
      case DocCategory.cours: return Icons.menu_book_rounded; // Icône de livre.
      case DocCategory.td: return Icons.edit_note_rounded; // Icône de bloc note.
      case DocCategory.tp: return Icons.science_rounded; // Icône d'expérimentation pour les TP.
      case DocCategory.examens: return Icons.quiz_rounded; // Icône interrogative pour l'évaluation.
      case DocCategory.administratif: return Icons.folder_special_rounded; // Dossier pour le secrétariat.
    } // Fin switch icônes.
  } // Fin getter icon.
} // Fin de l'extension d'énumération.

class AppDocument { // Modèle de données d'un document mis à disposition par l'ISET.
  final int id; // Identifiant unique en base.
  final String title; // Titre du fichier (ex: "Chapitre 1 : Introduction").
  final String subject; // Matière rattachée.
  final DocCategory category; // Classement logique (Cours, TD...).
  final String date; // Date d'upload formatée (ex: "12 Oct 2024").
  final String size; // Poids du fichier en clair (ex: "2.4 MB").
  final String type; // Extension du fichier (pdf, docx, etc.).
  final String url; // Lien de téléchargement.
  final Color color; // Code couleur thématique lié au format de fichier.
  final bool isNew; // Drapeau indiquant une publication récente (moins de 48h).

  const AppDocument({ // Constructeur constant.
    required this.id, // ID obligatoire.
    required this.title, // Titre obligatoire.
    required this.subject, // Module obligatoire.
    required this.category, // Catégorie obligatoire.
    required this.date, // Date d'émission obligatoire.
    required this.size, // Volume du fichier obligatoire.
    required this.type, // Format du fichier obligatoire.
    required this.url, // Lien obligatoire.
    required this.color, // Teinte graphique obligatoire.
    this.isNew = false, // Par défaut le document est considéré comme ancien.
  }); // Fin de déclaration constructeur.

  factory AppDocument.fromJson(Map<String, dynamic> json) { // Factory transformant un payload JSON d'API en entité Dart.
    DocCategory getCat(String c) { // Helper interne parsant la chaîne de la base de données.
      switch (c) { // Comparaison de mots-clés.
        case 'cours': return DocCategory.cours; // Mapping.
        case 'td': return DocCategory.td; // Mapping.
        case 'tp': return DocCategory.tp; // Mapping.
        case 'examens': return DocCategory.examens; // Mapping.
        case 'administratif': return DocCategory.administratif; // Mapping.
        default: return DocCategory.cours; // Fallback robuste par défaut.
      } // Fin du mapping type.
    } // Fin de fonction getCat.

    String formattedDate = ''; // Variable de la chaîne de date finale.
    if (json['created_at'] != null) { // Si la date existe bien dans la réponse serveur.
      final dt = DateTime.parse(json['created_at']); // Parsing natif ISO8601 de Dart.
      formattedDate = DateFormat('dd MMM yyyy', 'fr_FR').format(dt); // Formatage textuel français avec Intl.
    } // Fin bloc date.

    bool isNewItem = false; // Initialise le flag de nouveauté.
    if (json['created_at'] != null) { // On re-vérifie.
      final dt = DateTime.parse(json['created_at']); // Parsing de date.
      isNewItem = DateTime.now().difference(dt).inHours < 48; // Calcule si le fichier a été ajouté il y a moins de 2 jours (48h).
    } // Fin bloc flag nouveauté.

    String typeStr = (json['file_type'] ?? 'pdf').toString().toLowerCase(); // Extrait l'extension brute (souvent en minuscules, ex "pptx").

    Color getCol(String t) { // Helper déterminant la couleur de la carte selon l'extension Office.
      switch (t) { // Évaluation.
        case 'pdf': return const Color(0xFFEF4444); // Rouge universel Adobe PDF.
        case 'pptx': // Diapositive.
        case 'ppt': return const Color(0xFFF59E0B); // Orange pour PowerPoint.
        case 'docx': // Document texte moderne.
        case 'doc': return const Color(0xFF3B82F6); // Bleu universel Microsoft Word.
        case 'xlsx': // Tableur moderne.
        case 'xls': return const Color(0xFF10B981); // Vert tableur Microsoft Excel.
        default: return const Color(0xFF6366F1); // Indigo par défaut pour les archives zip/rar ou autres médias.
      } // Fin des assignations de couleur fichier.
    } // Fin getCol.

    // Determine the full URL for downloading. // Création du lien de téléchargement propre.
    // Replace baseUrl hostname but keeping the path if it's stored relatively // Gère la relativité des liens retournés par le Back-end PHP/Node.
    String fileUrl = json['file_url'] ?? ''; // Extraction.
    if (fileUrl.isNotEmpty && !fileUrl.startsWith('http')) { // S'il s'agit d'un lien relatif pur (ex: /storage/files/doc.pdf).
       final baseUri = Uri.parse(ApiService.baseUrl); // On décortique l'URL d'API.
       fileUrl = '${baseUri.scheme}://${baseUri.host}${baseUri.hasPort ? ':${baseUri.port}' : ''}$fileUrl'; // Reconstruction sécurisée du lien absolu vers la ressource.
    } // Fin condition lien.

    return AppDocument( // Renvoie l'objet entièrement construit et validé type-safe.
      id: json['id'], // Injection ID.
      title: json['title'] ?? '', // Injection Titre.
      subject: json['subject'] ?? '', // Injection Matière.
      category: getCat(json['category'] ?? 'cours'), // Évaluation catégorie.
      date: formattedDate, // Date formatée.
      size: json['file_size'] ?? '', // Injection poids.
      type: typeStr, // Extension isolée.
      url: fileUrl, // Lien validé final.
      color: getCol(typeStr), // Teinte calculée.
      isNew: isNewItem, // Badge de nouveauté calculé mathématiquement.
    ); // Fin de la construction via Factory.
  } // Fin du parsing JSON de base de données.

  IconData get typeIcon { // Fournit un picto en fonction de la structure du fichier téléchargé.
    switch (type.toLowerCase()) { // Test d'extension.
      case 'pdf': return Icons.picture_as_pdf_rounded; // Icône PDF native material.
      case 'pptx': // PowerPoint
      case 'ppt': return Icons.slideshow_rounded; // Icône diaporama.
      case 'docx': // Word
      case 'doc': return Icons.description_rounded; // Icône document texte.
      case 'xlsx': // Excel
      case 'xls': return Icons.table_chart_rounded; // Icône grille de données.
      default: return Icons.insert_drive_file_rounded; // Fichier générique inconnu.
    } // Fin d'assignation d'icône.
  } // Fin typeIcon.

  Color get typeColor => color; // Alias public du raccourci color.
} // Fin absolue du mapping de Document.

// ─── Main Page ──────────────────────────────────────────────────────────────── // Début du composant visuel de la page principale.

/// Full-featured Documents page with search, category filter, and document cards.
class DocumentsPage extends StatefulWidget { // Déclaration de la page contenant un état modifiable (champs de recherche, filtres).
  const DocumentsPage({super.key}); // Constructeur avec clé.

  @override // Surcharge création d'état.
  State<DocumentsPage> createState() => _DocumentsPageState(); // Lie l'interface à son état logique associé.
} // Fin de la déclaration du Widget.

class _DocumentsPageState extends State<DocumentsPage> with SingleTickerProviderStateMixin { // Logique d'état incluant un chronomètre d'animation (pour les fondus).
  DocCategory _selectedCategory = DocCategory.all; // Filtre actif, réglé par défaut sur "Tous".
  String _searchQuery = ''; // Chaîne de caractères actuellement tapée dans la barre de recherche.
  final _searchController = TextEditingController(); // Objet Flutter contrôlant le champ de saisie textuelle.
  bool _showSearch = false; // Booléen définissant si la barre de recherche remplace le titre de la page.
  late AnimationController _fadeController; // Pilote l'animation d'apparition des listes.

  List<AppDocument> _allDocuments = []; // La base de données locale complète des documents téléchargés depuis l'API.
  bool _isLoading = true; // État de chargement initial.

  @override // Surcharge du démarrage.
  void initState() { // Exécuté à la toute première ouverture de l'écran.
    super.initState(); // Appel parent.
    _fadeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 300)); // L'animation durera un tiers de seconde.
    _fadeController.forward(); // Lance l'animation d'entrée en scène.
    _loadData(); // Demande les fichiers au serveur asynchrone.
  } // Fin du initState.

  Future<void> _loadData() async { // Fonction de récupération réseau.
    final data = await ApiService.getDocuments(); // Appel HTTP qui attend le retour du JSON complet.
    setState(() { // Modifie l'état de l'application et ordonne un rafraîchissement UI.
      _allDocuments = data.map((j) => AppDocument.fromJson(j)).toList(); // Convertit la liste JSON brut en liste d'objets fortement typés `AppDocument`.
      _isLoading = false; // Désactive le spinner de chargement.
    }); // Fin setState.
  } // Fin de chargement réseau.

  List<AppDocument> get _filteredDocs { // Getter calculant intelligemment la liste des documents affichables selon 2 critères : Filtre "Boutons" & Filtre "Texte".
    var docs = _allDocuments; // Copie de travail de la base complète.
    if (_selectedCategory != DocCategory.all) { // Si un bouton de tag spécifique est cliqué (ex: "TD").
      docs = docs.where((d) => d.category == _selectedCategory).toList(); // Ne garde que les documents correspondant à ce tag.
    } // Fin filtre tag.
    if (_searchQuery.isNotEmpty) { // Si l'utilisateur a tapé au moins une lettre dans la recherche.
      final q = _searchQuery.toLowerCase(); // Normalise la recherche en minuscules pour ignorer la casse.
      docs = docs.where((d) => // Ne conserve que les documents où...
        d.title.toLowerCase().contains(q) || // Le titre contient la recherche...
        d.subject.toLowerCase().contains(q) // ...ou la matière contient la recherche.
      ).toList(); // Ré-assigne cette sous-liste filtrée.
    } // Fin filtre textuel combiné.
    return docs; // Renvoie la liste finale qui servira au constructeur de cartes (ListView).
  } // Fin du getter de filtrage intelligent.

  @override // Surcharge destruction.
  void dispose() { // S'assure que la mémoire vive est nettoyée quand on quitte la page.
    _fadeController.dispose(); // Détruit le moteur d'animation en cours.
    _searchController.dispose(); // Détruit le capteur clavier.
    super.dispose(); // Appel parent de destruction.
  } // Fin dispose.

  Future<void> _launchUrl(String url) async { // Méthode universelle permettant d'ouvrir le fichier PDF ou Word sur le téléphone.
    String finalUrl = url; // Prépare l'URL finale.
    if (finalUrl.isEmpty || finalUrl.contains('localhost') || finalUrl.contains('10.0.2.2')) { // Si l'API renvoie un document vide ou un localhost injoignable (Mock/Test).
      finalUrl = 'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf'; // Fallback PDF officiel du W3C pour la démonstration.
    } // Fin condition fallback.
    
    try { // Tentative d'ouverture via le paquet natif OS.
      final uri = Uri.parse(finalUrl); // Transformation du texte en objet lien validé.
      if (await canLaunchUrl(uri)) { // Vérifie auprès de l'OS s'il a un navigateur ou une app associée capable d'ouvrir ça.
        await launchUrl(uri, mode: LaunchMode.externalApplication); // Expulse l'utilisateur vers son lecteur de PDF, son navigateur web, etc.
      } else { // Si l'OS ne sait pas comment ouvrir.
        final fallbackUri = Uri.parse('https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf'); // Fallback sûr !
        await launchUrl(fallbackUri, mode: LaunchMode.externalApplication); // Lance.
      } // Fin condition canLaunchUrl.
    } catch (e) { // En cas d'échec d'ouverture fichier système.
      debugPrint('Could not launch URL: $e'); // Log l'erreur en mode dev.
      if (context.mounted) { // Sécurité.
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lien corrompu ou inaccessible."))); // Message d'erreur utilisateur.
      } // Fin sécurité.
    } // Fin capture d'exception.
  } // Fin utilitaire de lancement de lien.

  @override // Construction de la vue.
  Widget build(BuildContext context) { // Exécution du canevas complet à chaque frame.
    if (_isLoading) { // État bloquant : Chargement en cours.
      return Scaffold( // Structure d'attente basique.
        appBar: AppBar(title: const Text('Documents')), // Titre fixe.
        body: const Center(child: CircularProgressIndicator()), // Spinner tournoyant infini.
      ); // Fin écran d'attente.
    } // Fin condition blocage initial.

    final isDark = Theme.of(context).brightness == Brightness.dark; // Variable d'état de Nuit de l'OS.
    final surface = isDark ? AppColors.darkCard : Colors.white; // Fond localisé des encarts (Gris foncé ou Blanc pur).
    final bg = isDark ? AppColors.darkBg : AppColors.slateBg; // Fond étendu du corps de la page.
    final accent = AppColors.tilePurple; // Couleur d'accentuation des documents : Le "Violet ISET" (pour différencier de la page Délibération qui est Orange).

    return Scaffold( // Construction de la page fonctionnelle "Documents".
      backgroundColor: bg, // Peint le mur du fond.
      appBar: AppBar( // En-tête supérieur.
        backgroundColor: surface, // Teinte l'en-tête comme le fond.
        elevation: 0, // Design sans ombre.
        leading: IconButton( // Bouton gauche principal.
          icon: const Icon(Icons.arrow_back_ios_new_rounded), // Flèche.
          onPressed: () => Navigator.pop(context), // Fonction retour au tableau de bord.
        ), // Fin widget retour.
        title: _showSearch // Expression conditionnelle d'UI pour le Titre : Est-ce qu'on est en train de chercher ?
          ? TextField( // SI OUI : Affiche la zone d'édition de texte (TextField).
              controller: _searchController, // Relie le champ de texte à la variable globale.
              autofocus: true, // Ouvre le clavier tactile immédiatement sans attendre un second clic !
              onChanged: (v) => setState(() => _searchQuery = v), // À chaque nouvelle lettre tapée, on met à jour la variable de filtre, provoquant le redraw de la liste en direct !
              style: GoogleFonts.plusJakartaSans(fontSize: 15), // Typo d'écriture.
              decoration: InputDecoration( // Effets visuels du champ.
                hintText: 'Rechercher un document...', // "Placeholder" textuel grisé.
                hintStyle: GoogleFonts.plusJakartaSans(color: AppColors.mutedText(context)), // Style du placeholder.
                border: InputBorder.none, // Retrait du vilain trait soulignant par défaut de Material.
              ), // Fin de déco du champ texte.
            ) // Fin de la saisie au clavier.
          : Text('Documents', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 18)), // SI NON (recherche inactive) : Affiche juste le mot en grand.
        actions: [ // Icônes de fonctionnalités à droite de l'en-tête.
          IconButton( // Bouton "Loupe" ou "Croix".
            icon: Icon(_showSearch ? Icons.close_rounded : Icons.search_rounded, color: accent), // Si on cherche, la loupe devient une croix d'annulation, colorée en violet.
            onPressed: () { // Action au clic du bouton.
              setState(() { // Modifie l'état.
                _showSearch = !_showSearch; // Bascule le flag d'affichage de la barre.
                if (!_showSearch) { // Si on vient de FERMER la recherche.
                  _searchQuery = ''; // On remet le filtre à zéro.
                  _searchController.clear(); // On vide les lettres du TextField.
                } // Fin reset recherche.
              }); // Fin du refresh conditionnel de recherche.
            }, // Fin bloc fonction loupe.
          ), // Fin bouton Recherche.
          IconButton( // Bouton "Filtre/Trieur" à 3 lignes.
            icon: Icon(Icons.filter_list_rounded, color: AppColors.mutedText(context)), // Icône native.
            onPressed: () => _showFilterSheet(context), // Clic appelle un BottomSheet défini plus bas permettant de filtrer par extension.
          ), // Fin bouton filtre avancé.
        ], // Fin ligne icônes d'actions supérieures.
      ), // Fin configuration AppBar complétée.
      body: Column( // Colonne verticale comprenant l'onglet horizontal des "Chips" (tags) ET la liste des résultats.
        children: [ // Contenu de la colonne mère.
          // ── Category Chips ── // Panneau défilable horizontal contenant "Tous, Cours, TD, TP...".
          Container( // Boîte englobante des tags.
            color: surface, // Bande de même couleur que l'app bar pour se fondre dedans sans coupure visuelle.
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14), // Espacement interne.
            height: 60, // Hauteur très précise pour éviter des sauts visuels.
            child: ListView.separated( // Liste native Flutter, `separated` est magique car elle injecte automatiquement des petits trous d'espacement (Divider ou SizedBox) entre les composants enfants !
              scrollDirection: Axis.horizontal, // Fait défiler de gauche à droite avec le pouce (et non de haut en bas).
              itemCount: DocCategory.values.length, // S'aligne parfaitement sur le nombre d'éléments disponibles dans notre énumération DocCategory.
              separatorBuilder: (_, __) => const SizedBox(width: 8), // Le générateur d'espacement de 8 pixels entre chaque bouton.
              itemBuilder: (context, i) { // Le constructeur dessinant individuellement un bouton à l'index `i`.
                final cat = DocCategory.values[i]; // On pioche l'objet Catégorie correspondant.
                final isSelected = cat == _selectedCategory; // On teste si ce bouton est le Tag activement cliqué.
                return GestureDetector( // Rendu cliquable.
                  onTap: () => setState(() => _selectedCategory = cat), // Clic redéfinit le nouveau filtre principal !
                  child: AnimatedContainer( // Conteneur générant une transition de lissage de couleurs.
                    duration: const Duration(milliseconds: 250), // S'illumine en un quart de seconde.
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), // Épaisseur du bouton "pillule".
                    decoration: BoxDecoration( // Encadrement de la Pillule (Chip).
                      color: isSelected ? accent : accent.withValues(alpha: 0.08), // Soit un beau Violet intense, soit un fond transparent grisé.
                      borderRadius: BorderRadius.circular(20), // Arrondi complet façon "Tag" UI moderne.
                    ), // Fin déco.
                    child: Row( // Aligne l'icône et le mot clé dans la pillule.
                      mainAxisSize: MainAxisSize.min, // Compresse la ligne à son contenu strict, sans déborder sur les autres.
                      children: [ // Les éléments :
                        Icon(cat.icon, size: 14, color: isSelected ? Colors.white : accent), // Petite icône de l'enum, blanche si sélectionné, violette sinon.
                        const SizedBox(width: 5), // Liseré blanc.
                        Text( // Libellé français de l'enum.
                          cat.label, // "Cours", "TD"...
                          style: GoogleFonts.plusJakartaSans( // Typo.
                            fontSize: 12, // Très petite taille.
                            fontWeight: FontWeight.w700, // Demi gras.
                            color: isSelected ? Colors.white : accent, // Couleur de texte suivant le thème du tag actif.
                          ), // Fin configuration écriture de la pillule tag.
                        ), // Fin écriture.
                      ], // Fin ligne du bouton Pillule de filtrage.
                    ), // Fin Row.
                  ), // Fin objet transitionnel.
                ); // Fin capteur de tap tactile.
              }, // Fin de la fonction de création des tags (chips).
            ), // Fin de la ScrollView horizontale des Catégories.
          ), // Fin du grand conteneur d'entête des listes.

          // ── Document Count ── // Petite barre textuelle descriptive intercalée.
          Padding( // Aération latérale.
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4), // Marges.
            child: Row( // Les met en bout à bout (gauche - droite).
              children: [ // Lignes.
                Text( // Compteur d'éléments trouvés.
                  '${_filteredDocs.length} document${_filteredDocs.length != 1 ? 's' : ''}', // Gère le "s" de conjugaison plurielle automatiquement selon la taille du tableau dynamique filtré !
                  style: GoogleFonts.plusJakartaSans( // Style.
                    fontSize: 13, // Medium.
                    color: AppColors.mutedText(context), // Gris modéré.
                    fontWeight: FontWeight.w600, // Semi gras.
                  ), // Fin style.
                ), // Fin du texte décompte.
                const Spacer(), // Widget repoussant implacablement les autres éléments vers l'autre bord opposé.
                Text( // Explication de tri de l'API.
                  'Récents en premier', // Phrase d'explication.
                  style: GoogleFonts.plusJakartaSans( // Style.
                    fontSize: 11, // Très petit.
                    color: AppColors.mutedText(context), // Transparent.
                  ), // Fin style.
                ), // Fin texte de tri automatique.
              ], // Fin enfants compteur.
            ), // Fin de row descriptive.
          ), // Fin marge bloc indicateurs.

          // ── Document List ── // Le corps charnu de la page : Les résultats filtrés sous forme de cartes téléchargeables.
          Expanded( // Force la liste à s'étendre et consommer tout l'espace d'écran physique verticalement restant jusqu'au SafeArea (sinon ListView crash le Layout Flutter en ne sachant pas sa hauteur !).
            child: _filteredDocs.isEmpty // Si le tableau des données passées à travers la moulinette de filtres est vide (0 résultats).
              ? _buildEmptyState(context, accent) // Affiche un énorme logo de dossier vide (Composant déporté plus bas).
              : ListView.builder( // Sinon ! Demande au moteur de rendu d'instancier intelligemment (lazily) les éléments trouvés un par un lorsqu'ils apparaissent au scroll.
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 80), // Espace sous le dernier élément pour que la dernière carte du PDF ne soit pas cachée par le bord du téléphone ou du Swipe système.
                  itemCount: _filteredDocs.length, // Indique au builder combien de tours de boucle il doit faire.
                  itemBuilder: (context, i) => _DocCard( // Pour chaque item `i`, renvoie une composante visuelle `_DocCard`.
                    doc: _filteredDocs[i], // Passe la donnée brute de l'itération.
                    surface: surface, // Passe la couleur de fond locale.
                    onTap: () => _showDocOptions(context, _filteredDocs[i]), // Associe l'interaction : Si on clique sur cette carte, lance la méthode d'options `_showDocOptions` avec LE document concerné !
                  ), // Fin création d'une carte document.
                ), // Fin de la liste d'interface défilante LMD (Scolarité !).
          ), // Fin Extension maximale et finale de la Colonne Mère "Body".
        ], // Fin enfants colonne globale UI !
      ), // Fin configuration globale du Corps Page Documents.
    ); // Retour absolu de l'écran échafaudé de recherche !
  } // Fin du processus Build.

  Widget _buildEmptyState(BuildContext context, Color accent) { // Helper construisant la vue graphique quand la liste est vide (Erreur, Filtre trop restrictif).
    return Center( // Centre l'erreur.
      child: Column( // Empilement vertical de l'icône puis du texte d'erreur.
        mainAxisAlignment: MainAxisAlignment.center, // Alignement exact au centre.
        children: [ // Contenu.
          Icon(Icons.folder_open_rounded, size: 72, color: accent.withValues(alpha: 0.3)), // Gros dossier transparent.
          const SizedBox(height: 16), // Aération.
          Text( // Grand titre d'erreur.
            'Aucun document trouvé', // Texte.
            style: GoogleFonts.plusJakartaSans( // Style d'erreur principal.
              fontWeight: FontWeight.w700, fontSize: 16, // Gras et assez grand.
              color: AppColors.mainText(context), // Sensible au thème (noir ou blanc).
            ), // Fin typo.
          ), // Fin du widget texte primaire.
          const SizedBox(height: 6), // Écart.
          Text( // Conseil de résolution de l'erreur LMD.
            'Essayez une autre catégorie ou recherche', // Texte solution.
            style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.mutedText(context)), // Style descriptif doux.
          ), // Fin texte de solution.
        ], // Fin enfants EmptyState.
      ), // Fin colonne d'erreur.
    ); // Retour complet.
  } // Fin méthode d'erreur "Vide".

  void _showFilterSheet(BuildContext context) { // Fonction ouvrant un tiroir semi-modal (Bottom Sheet) pour un tri granulaire par extension.
    showModalBottomSheet( // Outil natif iOS/Android de Material Design sortant par le bas.
      context: context, // Passe le contexte UI.
      backgroundColor: Colors.transparent, // Fond principal invisible pour forcer notre arrondi custom juste après !
      builder: (_) => Container( // Feuille blanche/noire dessinée à la main.
        decoration: BoxDecoration( // Mise en forme de la feuille.
          color: AppColors.cardBg(context), // S'adapte au Mode Nuit ou Jour pour le fond.
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), // Arrondit QUE les coins supérieurs gauche/droite.
        ), // Fin décoration sheet.
        padding: const EdgeInsets.all(24), // Marge large de sécurité pour éviter de taper les bords.
        child: Column( // Empile le titre et la liste de tags.
          mainAxisSize: MainAxisSize.min, // La feuille prend la taille de son contenu, elle ne force pas tout l'écran !
          crossAxisAlignment: CrossAxisAlignment.start, // Alignement du titre en haut à gauche de la Bottom Sheet.
          children: [ // Les éléments :
            Text('Filtrer par type', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 16)), // Titre du tiroir.
            const SizedBox(height: 16), // Espace sous titre.
            Wrap( // Composant magique `Wrap` : Comme une Row, mais si ça dépasse l'écran, ça saute automatiquement à la ligne suivante (retour chariot) ! Très utilisé pour des tags asymétriques.
              spacing: 10, // Espace horizontal entre 2 boutons.
              runSpacing: 10, // Espace vertical entre la ligne 1 et la ligne 2 de tags (quand Wrap intervient).
              children: ['PDF', 'PPTX', 'DOCX', 'XLSX'].map((t) => GestureDetector( // Boucle rapide sur 4 strings d'extension. Transforme les string en boutons.
                onTap: () => Navigator.pop(context), // Fonction stub : Actuellement, ça ferme juste le tiroir (A relier à la logique).
                child: Container( // Le bouton de tag.
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), // Épaisseur cliquable du tag.
                  decoration: BoxDecoration( // Décoration tag.
                    color: AppColors.tilePurple.withValues(alpha: 0.08), // Fond pastel.
                    borderRadius: BorderRadius.circular(12), // Coins arrondis.
                    border: Border.all(color: AppColors.tilePurple.withValues(alpha: 0.2)), // Légère bordure.
                  ), // Fin du style bouton.
                  child: Text(t, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, color: AppColors.tilePurple)), // Injection de l'extension texte brute (PDF...).
                ), // Fin container tag.
              )).toList(), // Convertit l'Iterable de widgets en List pure pour le Wrap.
            ), // Fin du composant Wrap magique.
            const SizedBox(height: 20), // Padding blanc de fin de feuille avant la zone dangereuse iOS.
          ], // Fin enfants bottom sheet list.
        ), // Fin Column sheet.
      ), // Fin Container modal brut.
    ); // Fin fonction showModalBottomSheet.
  } // Fin méthode `_showFilterSheet`.

  void _showDocOptions(BuildContext context, AppDocument doc) { // Affiche un énorme tiroir avec les actions possibles spécifiques au fichier cliqué ! (Ouvrir, dl, etc.)
    showModalBottomSheet( // Bottom Sheet système de sélection des actions.
      context: context, // Contexte actuel du Build.
      backgroundColor: Colors.transparent, // Transparent pour le Custom Container.
      builder: (_) => Container( // Feuille du tiroir.
        decoration: BoxDecoration( // Décoration de la feuille.
          color: AppColors.cardBg(context), // Adaptatif sombre/clair.
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), // Arrondi en haut ("Pill").
        ), // Fin décoration.
        padding: const EdgeInsets.all(24), // Marges pour décoller les textes des côtés de l'écran.
        child: Column( // Colonne organisant les actions possibles avec le PDF.
          mainAxisSize: MainAxisSize.min, // S'arrête dès que les boutons sont finis !
          children: [ // Les éléments : "Tiret visuel glissant", Header, et les boutons d'Action.
            Container( // La "Pillule" grise au sommet du tiroir (Indicateur visuel pour Swiper vers le bas pour fermer - UX classique iOS).
              width: 36, height: 4, // Petites dimensions (un tiret court au centre).
              decoration: BoxDecoration( // Styling.
                color: AppColors.mutedText(context).withValues(alpha: 0.3), // Gris transparent discret.
                borderRadius: BorderRadius.circular(2), // Bordure sphérique de la pillule.
              ), // Fin style indicateur.
            ), // Fin composant tiret "Drag Handle".
            const SizedBox(height: 16), // Espacement sous la pillule.
            Row( // En-tête informatif du fichier (Rappel sur quoi on est en train d'agir).
              children: [ // Logo + Noms.
                Container( // Zone du logo coloré.
                  padding: const EdgeInsets.all(12), // Protège l'icône.
                  decoration: BoxDecoration( // Style.
                    color: doc.typeColor.withValues(alpha: 0.1), // Assorti au type (ex: Rouge transparent pour PDF).
                    borderRadius: BorderRadius.circular(12), // Coins ronds.
                  ), // Fin style logo fond.
                  child: Icon(doc.typeIcon, color: doc.typeColor, size: 24), // Icône PDF/Word... et couleur (rouge vif pour pdf).
                ), // Fin bloc icône typefichier.
                const SizedBox(width: 12), // Marge textuelle.
                Expanded( // Extension bloc titre fichier.
                  child: Column( // Pile Nom fichier + Info fichier.
                    crossAxisAlignment: CrossAxisAlignment.start, // Bloc typographique aligné gauche.
                    children: [ // Lignes de texte.
                      Text(doc.title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14)), // Nom officiel saisi par le prof.
                      Text('${doc.subject} • ${doc.size}', style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context))), // Combinatoire "Mathématiques • 2.5 MB"
                    ], // Fin du bloc méta texte fichier.
                  ), // Fin colonne texte en-tête.
                ), // Fin de l'expansion du bloc nom fichier.
              ], // Fin rangée d'en-tête du BottomSheet.
            ), // Fin layout Row header modal.
            const SizedBox(height: 20), // Écart avec la liste des boutons massifs !
            _actionTile( // Bouton Action 1 : Ouvrir in-app ou navigateur.
              context, // Contexte UI.
              Icons.visibility_rounded, // Icône Oeil.
              "doc.open".tr(), // Label bouton traduit.
              const Color(0xFF3B82F6), // Bleu universel d'action "Lien/Ouverture".
              () { // Closure asynchrone.
                Navigator.pop(context); // D'abord on ferme le menu.
                _launchUrl(doc.url); // Puis on ouvre le fichier.
              }, // Fin de l'action.
            ), // Fin Bouton 1.
            const SizedBox(height: 10), // Écart léger.
            _actionTile( // Bouton Action 2 : Forcer le téléchargement pur physique du fichier OS.
              context, // Contexte UI.
              Icons.download_rounded, // Icône flèche vers le bas.
              "doc.download".tr(), // Label bouton traduit.
              const Color(0xFF10B981), // Vert universel d'action positive "Succès/Download".
              () { // Closure asynchrone.
                Navigator.pop(context); // Fermeture propre.
                _launchUrl(doc.url); // Téléchargement (géré par navigateur).
              }, // Fin de l'action.
            ), // Fin Bouton 2.
            const SizedBox(height: 10), // Écart léger.
            _actionTile( // Bouton Action 3 : Partage à un ami étudiant via AirDrop / WhatsApp.
              context, // Contexte UI.
              Icons.share_rounded, // Icône native Android/iOS de Share Sheet !
              "doc.share".tr(), // Label bouton traduit.
              const Color(0xFF8B5CF6), // Violet "Réseau/Lien/Spécial".
              () { // Closure anonyme de gestion asynchrone du Share Sheet.
                Navigator.pop(context); // D'abord on rabat le menu.
                Share.share(doc.url, subject: doc.title); // Partage natif via share_plus.
              }, // Fin fonction de partage.
            ), // Fin Bouton 3.
            const SizedBox(height: 10), // Écart léger.
            _actionTile( // Bouton Action 4 : Marque page (Stockage local).
              context, // Contexte UI.
              Icons.bookmark_add_rounded, // Icône de petit signet avec +.
              "doc.addToFavorites".tr(), // Label du bouton traduit.
              const Color(0xFFF59E0B), // Orange/Jaune chaud, standard pour les "Favoris/Étoiles".
              () async { // Closure asynchrone.
                Navigator.pop(context); // Ferme modal.
                final prefs = await SharedPreferences.getInstance(); // Accès base locale.
                List<String> favs = prefs.getStringList('fav_docs') ?? []; // Récupération favoris existants.
                if (!favs.contains(doc.id.toString())) { // S'il n'y est pas encore.
                  favs.add(doc.id.toString()); // On ajoute l'ID à la liste.
                  await prefs.setStringList('fav_docs', favs); // Sauvegarde permanente.
                } // Fin bloc conditionnel favoris.
                if (context.mounted) { // Sécurité asynchrone.
                  ScaffoldMessenger.of(context).showSnackBar( // Ouvre Toast OS Android.
                    SnackBar(content: Text("doc.addedToFavorites".tr())), // Confirmation traduite.
                  ); // Fin de la popup.
                } // Fin vérification context.
              }, // Fin fonction marque-page fonctionnel.
            ), // Fin Bouton 4.
            const SizedBox(height: 20), // Protection de marge en bas (Pour pas taper sur le "Home indicator" rond plat des iPhones récents).
          ], // Fin de la liste d'enfants d'actions.
        ), // Fin Colonne Mère des actions du ModalBottomSheet.
      ), // Fin Container Parent Drawer.
    ); // Fin de l'appel système d'affichage Modal.
  } // Fin méthode d'Action Sheets.

  Widget _actionTile(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) { // Méthode privée Factory générant de manière abstraite un "Gros Bouton Horizontal".
    return GestureDetector( // Le bloc intercepte les clics ("Tap").
      onTap: onTap, // Relie le Tap intercepté à la fonction cible passée en variable.
      child: Container( // Englobe visuellement un bouton plein !
        width: double.infinity, // Bouton aussi large que l'écran ! (Très important pour un accès avec le pouce gauche ET droit).
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // Un bouton bien épais.
        decoration: BoxDecoration( // Styling de l'encart bouton.
          color: color.withValues(alpha: 0.08), // Fond teinté de la couleur primaire du bouton, très dilué.
          borderRadius: BorderRadius.circular(12), // Bordure douce.
        ), // Fin styling conteneur bouton d'action.
        child: Row( // Aligne icône et texte de gauche à droite sur l'encart horizontal massif.
          children: [ // Les éléments :
            Icon(icon, color: color, size: 20), // Icône reçue teinte "solid".
            const SizedBox(width: 12), // Marge séparatrice standard Apple-like.
            Text(label, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.mainText(context))), // Texte du bouton (Dark / Light aware).
          ], // Fin layout Row Bouton.
        ), // Fin structure interne de la touche clavier d'action.
      ), // Fin boîte à déco Bouton.
    ); // Fin zone d'enregistrement de clics de ce composant réutilisable.
  } // Fin du Widget helper UI Button.
} // Clôture absolue de la sous-classe State contrôlant la Page IsetSisi "Documents Scolaires" !

// ─── Document Card ──────────────────────────────────────────────────────────── // Partie Déportée : Classe pure sans état représentant "La" fameuse carte grise unitaire cliquable dans la liste.

class _DocCard extends StatelessWidget { // Un composant figé, optimisé au rendu, qui ne stocke aucune variable muable (pas de 'setState' possible dedans).
  final AppDocument doc; // Modèle de données LMD rattaché à cet élément de liste.
  final Color surface; // Fond (Nuit / Jour).
  final VoidCallback onTap; // La consigne d'interaction passée par le constructeur global (ici : Ouvrir le Menu Options du fichier).

  const _DocCard({required this.doc, required this.surface, required this.onTap}); // Constructeur très strict et optimisé `const` (Cache GPU au besoin).

  @override // Substitution méthode obligatoire native flutter 'build'.
  Widget build(BuildContext context) { // Exécutée à chaque demande d'affichage ou redessin (scroll de la vue).
    return GestureDetector( // Surface d'interception d'un clic sur la carte PDF !
      onTap: onTap, // Exécute l'ouverture du Modal "Partager, Ouvrir, etc".
      child: Container( // Forme visuelle charnue d'une "Carte".
        margin: const EdgeInsets.only(bottom: 10), // Écart avec la carte document suivante !
        padding: const EdgeInsets.all(14), // Repousse l'intérieur de la carte.
        decoration: BoxDecoration( // Mise en forme de la carte fichier classique.
          color: surface, // Blanche ou gris foncé selon mode Dark.
          borderRadius: BorderRadius.circular(16), // Arrondi global de la tuile.
          border: Border.all(color: AppColors.borderColor(context)), // Ligne de pourtour fine encadrant la forme.
          boxShadow: [BoxShadow(color: AppColors.shadowColor(context), blurRadius: 8, offset: const Offset(0, 3))], // Ombrage projeté en bas (offset 3) et légèrement flouté (8) donnant la sensation "flottante/physique" typique du Material Design Google !!
        ), // Fin de déco tuile.
        child: Row( // Aligne le logo type de fichier PDF/DOCX à gauche, et le texte explicatif de détails à droite.
          children: [ // Les colonnes.
            // File type icon container // Le carré de l'icône à gauche (Le "Carré Type Fichier" par ex ROUGE-PDF).
            Container( // Bloc géométrique contenant le type de fichier.
              width: 52, // Largeur carrée stricte.
              height: 52, // Hauteur carrée stricte.
              decoration: BoxDecoration( // Styling fond carré.
                color: doc.typeColor.withValues(alpha: 0.1), // Translucide (ex Rouge 10%).
                borderRadius: BorderRadius.circular(14), // Coins lisses.
              ), // Fin déco.
              child: Column( // Empile l'icône et l'extension.
                mainAxisAlignment: MainAxisAlignment.center, // Centré dans le petit bloc carré !
                children: [ // Icône en haut, Text en bas.
                  Icon(doc.typeIcon, color: doc.typeColor, size: 22), // Le PDF, le XLS... en pleine couleur (Alpha 1.0).
                  Text( // Le mot clé 3-4 lettres "PDF".
                    doc.type.toUpperCase(), // Forçage majuscule (Ex: "doc" devient "DOC").
                    style: GoogleFonts.plusJakartaSans( // Typographie du bloc.
                      fontSize: 8, // Très très petit, façon badge.
                      fontWeight: FontWeight.w800, // Black (très gros épaisseur).
                      color: doc.typeColor, // S'intègre en respectant la charte (ex Rouge).
                    ), // Fin configuration police.
                  ), // Fin du lettrage d'extension.
                ], // Fin des blocs du petit composant d'icône type d'extension LMD !
              ), // Fin layout petit carré.
            ), // Fin Widget Bloc Ext.
            const SizedBox(width: 12), // Séparation verticale avec la partie textuelle à droite.
            Expanded( // Composant magique permettant à la colonne droite d'occuper absolument 100% de la largeur libre restante !
              child: Column( // Colonne d'infos sur le fichier ISET !!
                crossAxisAlignment: CrossAxisAlignment.start, // Alignement normal à gauche du texte.
                children: [ // Titre, Date, Poids.
                  Row( // Ligne du haut, avec potentiellement un badge exclusif (NEW!).
                    children: [ // Enfant row.
                      Expanded( // Laisse respirer le titre sans déborder hors de l'écran (Coupure native "Ellipsis" 3 petits points ... de Flutter gérée en dessous !).
                        child: Text( // Le titre saisi du support de cours.
                          doc.title, // "Introduction au Flutter par l'ISET SISI... etc."
                          style: GoogleFonts.plusJakartaSans( // Typographie.
                            fontWeight: FontWeight.w700, // Important et gras.
                            fontSize: 13, // Normal, ni grand ni petit.
                            color: AppColors.mainText(context), // Toujours lisible Nuit/Jour.
                          ), // Fin de déco lettrage Titre.
                          maxLines: 2, // Interdiction pure que le titre prenne plus de 2 retours à la ligne !
                          overflow: TextOverflow.ellipsis, // Si ça dépasse 2 lignes (phrase kilométrique du prof), tronque et affiche un "..." élégant en bord de carte au lieu d'un écran cassé !
                        ), // Fin texte Titre.
                      ), // Fin gestion de l'espace du titre.
                      if (doc.isNew) ...[ // Déclaration Conditionnelle de widget : Ajoute le tableau de la liste d'enfants SUIVANTS uniquement si le document de cours est "Nouveau" (< 48h API) !! Utilise l'opérateur '...' Spread List Operator de Dart puissant !
                        const SizedBox(width: 6), // Écarte le badge du titre.
                        Container( // "Pillule verte fluorescente" d'alerte nouveauté.
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), // Mini marges du badge vert.
                          decoration: BoxDecoration( // Mise en forme badge.
                            color: const Color(0xFF10B981).withValues(alpha: 0.1), // Vert Succès "Emerald" pastel de notification très positive de l'OS.
                            borderRadius: BorderRadius.circular(6), // Bouton très arrondi.
                          ), // Fin de l'application de peinture vert translucide.
                          child: Text( // L'alerte nouveauté.
                            'NEW', // Tag marketing de publication LMD Fraîche !
                            style: GoogleFonts.plusJakartaSans( // Typo agressive.
                              fontSize: 8, // Minuscule.
                              fontWeight: FontWeight.w800, // Mais très gras.
                              color: const Color(0xFF10B981), // Coloré vert saturé sans alpha.
                            ), // Fin de lettrage nouveauté étudiant.
                          ), // Fin de widget libellé Nouveauté.
                        ), // Fin composant Bloc Vert NEW.
                      ], // Fin de l'injection conditionnelle des tableaux '...[' de la carte document Iset !
                    ], // Fin enfants Row Principale du Haut contenant le titre du cours et le Badge si existant !!
                  ), // Fin du widget de la Ligne Supérieure Titulaire + Méta Badge.
                  const SizedBox(height: 4), // Très léger intervalle interligne avec la sous-section.
                  Text( // Affichage du sous-titre Méta : La catégorie !
                    doc.subject, // La matière officielle LMD liée à ce fichier de cours (Ex: "Atelier Programmation Mobile DSI").
                    style: GoogleFonts.plusJakartaSans( // Typographie classique.
                      fontSize: 11, // Taille inférieure au titre pour hiérarchie visuelle.
                      color: AppColors.mutedText(context), // Grisé transparent fondu avec l'OS UI.
                    ), // Fin bloc typo sous titre de matiere.
                  ), // Fin widget texte de la matière du fichier.
                  const SizedBox(height: 6), // Saut de ligne léger.
                  Row( // Informations secondaires (Bottom Row MetaData LMD API).
                    children: [ // Picto Date + Valeur Date, Marge, Picto Taille, Valeur Taille.
                      Icon(Icons.access_time_rounded, size: 11, color: AppColors.mutedText(context)), // Horloge grise.
                      const SizedBox(width: 3), // Écart mini.
                      Text( // Date d'ajout.
                        doc.date, // Chaine calculée via format "12 Nov 2026".
                        style: GoogleFonts.plusJakartaSans( // Choix Typo.
                          fontSize: 10, // Minuscule.
                          color: AppColors.mutedText(context), // Gris sombre / clair theme.
                        ), // Fin typo de date Méta.
                      ), // Fin composant Date string.
                      const SizedBox(width: 10), // Écart large avec le 2e groupe d'informations !
                      Icon(Icons.data_usage_rounded, size: 11, color: AppColors.mutedText(context)), // Disque gris indiquant la mémoire fichier de stockage d'appareil.
                      const SizedBox(width: 3), // Écart mini.
                      Text( // Poids du fichier informatique étudiant à uploader/dl.
                        doc.size, // Résultat brut de l'API stringifié en base de données.
                        style: GoogleFonts.plusJakartaSans( // Déco typo identique à la date (symétrie !).
                          fontSize: 10, // Petit de fin de carte.
                          color: AppColors.mutedText(context), // Gris modéré.
                        ), // Fin configuration graphique du texte taille mégaoctets de fichier pdf/docx.
                      ), // Fin composant string taille informatique méta Mégabytes.
                    ], // Fin de la rangée des icônes de méta informations de poids et date.
                  ), // Fin layout Row inférieure LMD.
                ], // Fin liste totale des éléments textes de la colonne droite carte LMD Fichier.
              ), // Fin objet global Colonne Droite Infos "DocCard" Custom Stateless Class.
            ), // Fin composant d'expansion forcée de largeur à 100%.
            const SizedBox(width: 8), // Repousse l'icône menu (les "trois petits points").
            Icon(Icons.more_vert_rounded, color: AppColors.mutedText(context), size: 20), // Indicateur visuel universel de bouton Kebab (Sous-menu) pour inciter au clic sur la ligne entière de carte Iset Sisi Flutter !!
          ], // Fin de tous les enfants de la ligne (Row) principale de design de composant de la Carte d'Archive Fichier de l'app mobile native.
        ), // Fin structure de la carte étudiante.
      ), // Fin boite colorée Tuile.
    ); // Fin de configuration système tactile de tap complet !
  } // Fin méthode rendu Tuile Fichier.
} // Clôture absolue du fichier Dart entier de la section UI/UX Application de Documents/Cours du système de scolarité universitaire !
