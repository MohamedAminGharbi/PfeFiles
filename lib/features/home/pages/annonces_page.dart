import 'package:flutter/material.dart'; // Importation du framework UI de base.
import 'package:google_fonts/google_fonts.dart'; // Typographies personnalisées.
import 'package:intl/intl.dart'; // Outils de formatage de dates et d'internationalisation.
import 'package:url_launcher/url_launcher.dart'; // Importation du paquet url_launcher pour ouvrir et télécharger les pièces jointes.
import '../../../core/theme/app_colors.dart'; // Couleurs du projet.
import '../../../core/services/api_service.dart'; // Service d'appels réseau.

// ─── Data Models ───────────────────────────────────────────────────────────── // Modèles de données pour les annonces.

enum AnnouncePriority { urgent, important, info } // Énumération des niveaux de priorité d'une annonce.

extension AnnouncePriorityUI on AnnouncePriority { // Extension pour attribuer des éléments d'UI à chaque niveau de priorité.
  Color get color { // Getter pour la couleur associée.
    switch (this) { // Selon la priorité.
      case AnnouncePriority.urgent: return const Color(0xFFEF4444); // Rouge pour les urgences.
      case AnnouncePriority.important: return const Color(0xFFF59E0B); // Orange/Ambre pour les informations importantes.
      case AnnouncePriority.info: return const Color(0xFF3B82F6); // Bleu pour les informations classiques.
    } // Fin switch.
  } // Fin getter color.

  String get label { // Getter pour le texte affiché.
    switch (this) { // Selon la priorité.
      case AnnouncePriority.urgent: return 'URGENT'; // Label texte urgent.
      case AnnouncePriority.important: return 'IMPORTANT'; // Label texte important.
      case AnnouncePriority.info: return 'INFO'; // Label texte info.
    } // Fin switch.
  } // Fin getter label.

  IconData get icon { // Getter pour l'icône associée.
    switch (this) { // Selon la priorité.
      case AnnouncePriority.urgent: return Icons.warning_rounded; // Icône de danger/alerte.
      case AnnouncePriority.important: return Icons.info_rounded; // Icône d'information standard.
      case AnnouncePriority.info: return Icons.campaign_rounded; // Icône de mégaphone/annonce.
    } // Fin switch.
  } // Fin getter icon.
} // Fin de l'extension de priorité.

enum AnnounceCategory { all, pedagogique, administratif, evenement, examens } // Énumération des types de catégories.

extension AnnounceCategoryUI on AnnounceCategory { // Extension UI pour les catégories d'annonce.
  String get label { // Getter du libellé français de la catégorie.
    switch (this) { // Selon la catégorie.
      case AnnounceCategory.all: return 'Toutes'; // Filtre global.
      case AnnounceCategory.pedagogique: return 'Pédagogique'; // Annonces liées aux cours.
      case AnnounceCategory.administratif: return 'Administratif'; // Annonces de l'administration.
      case AnnounceCategory.evenement: return 'Événements'; // Activités extra-scolaires ou clubs.
      case AnnounceCategory.examens: return 'Examens'; // Informations sur les partiels.
    } // Fin switch.
  } // Fin getter label.
} // Fin extension catégorie.

class Announcement { // Classe de définition de l'objet Annonce.
  final int id; // Identifiant unique en base de données.
  final String title; // Titre de l'annonce.
  final String body; // Contenu textuel complet.
  final String author; // Auteur (enseignant, administration).
  final String date; // Date de publication formatée.
  final AnnouncePriority priority; // Niveau de criticité.
  final AnnounceCategory category; // Classement par tag.
  final bool isNew; // Indicateur de nouveauté (moins de 48h).
  final List<dynamic> attachments; // Fichiers PDF, images associés.

  const Announcement({ // Constructeur complet de l'annonce.
    required this.id, // Id requis.
    required this.title, // Titre requis.
    required this.body, // Corps requis.
    required this.author, // Auteur requis.
    required this.date, // Date requise.
    required this.priority, // Priorité requise.
    required this.category, // Catégorie requise.
    this.isNew = false, // Par défaut, non nouveau.
    this.attachments = const [], // Par défaut, liste de pièces jointes vide.
  }); // Fin constructeur.

  factory Announcement.fromJson(Map<String, dynamic> json) { // Constructeur nommé pour fabriquer un objet depuis un JSON serveur.
    AnnouncePriority getPrio(String p) { // Helper de mapping de priorité.
      switch (p) { // Selon la string JSON.
        case 'urgent': return AnnouncePriority.urgent; // Convertit vers Enum.
        case 'important': return AnnouncePriority.important; // Convertit vers Enum.
        default: return AnnouncePriority.info; // Par défaut.
      } // Fin switch.
    } // Fin helper.
    AnnounceCategory getCat(String c) { // Helper de mapping de catégorie.
      switch (c) { // Selon la string JSON.
        case 'pedagogique': return AnnounceCategory.pedagogique; // Enum correspondant.
        case 'administratif': return AnnounceCategory.administratif; // Enum correspondant.
        case 'evenement': return AnnounceCategory.evenement; // Enum correspondant.
        case 'examens': return AnnounceCategory.examens; // Enum correspondant.
        default: return AnnounceCategory.administratif; // Fallback par défaut.
      } // Fin switch.
    } // Fin helper.

    String formattedDate = ''; // Variable locale pour la date.
    if (json['created_at'] != null) { // Si la date de création existe.
      final dt = DateTime.parse(json['created_at']); // Parsing de la date serveur ISO.
      formattedDate = DateFormat('dd MMM yyyy', 'fr_FR').format(dt); // Formatage à la française (ex: 15 Avr 2026).
    } // Fin if date.

    // Check if new (created in last 48 hours) // Calcule si l'annonce est toute fraîche.
    bool isNewItem = false; // Initialisation du booléen.
    if (json['created_at'] != null) { // Vérification d'existence.
      final dt = DateTime.parse(json['created_at']); // Reparsing de la date temporelle.
      isNewItem = DateTime.now().difference(dt).inHours < 48; // Vrai si le délai est inférieur à 48 heures depuis la création.
    } // Fin if checking nouveauté.

    List<dynamic> atts = []; // Liste temporaire des pièces jointes.
    if (json['attachments'] != null) { // Si la propriété JSON n'est pas nulle.
      if (json['attachments'] is String) { // S'il s'agit d'un simple lien texte.
        atts = [json['attachments']]; // Encapsulation dans une liste.
      } else if (json['attachments'] is Iterable) { // S'il s'agit d'un tableau JSON.
        atts = List.from(json['attachments']); // Cast et copie vers une liste dynamique.
      } // Fin if structure attachments.
    } // Fin if existence attachments.

    return Announcement( // Instancie et retourne l'objet avec ses propriétés finales.
      id: json['id'], // Assigne ID.
      title: json['title'] ?? '', // Assigne titre.
      body: json['body'] ?? '', // Assigne corps du message.
      author: json['author'] ?? 'Administration', // Assigne l'auteur ou valeur par défaut.
      date: formattedDate, // Assigne la date lisible par un humain.
      priority: getPrio(json['priority'] ?? 'info'), // Parse de priorité.
      category: getCat(json['category'] ?? 'administratif'), // Parse de catégorie.
      isNew: isNewItem, // Assigne l'état de nouveauté calculé.
      attachments: atts, // Transmet les pièces jointes listées.
    ); // Fin retour constructeur.
  } // Fin méthode factory JSON.
} // Fin de la classe objet Announcement.

// ─── Main Page ──────────────────────────────────────────────────────────────── // Début de l'interface graphique de la page principale.

/// Full Announcements page with pinned urgent banner, category chips and detail sheet. // Page des annonces.
class AnnoncesPage extends StatefulWidget { // Composant dynamique (avec état mutable).
  const AnnoncesPage({super.key}); // Constructeur standard du StateFulWidget.

  @override // Surcharge méthode flutter.
  State<AnnoncesPage> createState() => _AnnoncesPageState(); // Accrochage de la classe de gestion d'état interne.
} // Fin AnnoncesPage.

class _AnnoncesPageState extends State<AnnoncesPage> { // Classe contenant l'état d'écran de la liste d'annonces.
  AnnounceCategory _selectedCategory = AnnounceCategory.all; // Filtre de catégorie (Défaut : toutes).
  final Set<int> _readIds = {}; // Collection (Set) stockant les ID des annonces lues (pour éteindre le point rouge de notification "non lu").
  List<Announcement> _announcements = []; // Liste globale où l'on charge le tableau d'annonces reçues de l'API.
  bool _isLoading = true; // État de chargement bloquant initial (spinner).

  @override // Cycle de vie du widget.
  void initState() { // Avant l'affichage.
    super.initState(); // Base parent.
    _loadData(); // Appelle la récupération asynchrone des données.
  } // Fin init.

  Future<void> _loadData() async { // Fonction communiquant avec le serveur en tâche de fond.
    final data = await ApiService.getAnnouncements(); // Appel API via la classe service.
    setState(() { // Modifie l'état et redessine l'écran.
      _announcements = data.map((j) => Announcement.fromJson(j)).toList(); // Transforme chaque JSON en objet Announcement et les met en liste.
      _isLoading = false; // Retire la roue de chargement.
    }); // Fin du setState de rafraîchissement.
  } // Fin loadData.

  List<Announcement> get _filtered { // Fonction filtrant la liste à la volée.
    if (_selectedCategory == AnnounceCategory.all) return _announcements; // Si le filtre est global, retourne tout.
    return _announcements.where((a) => a.category == _selectedCategory).toList(); // Retourne uniquement les éléments dont la catégorie correspond au filtre actif (ex: examens).
  } // Fin du calcul de filtrage de la vue liste.

  Announcement? get _urgentBanner { // Fonction qui cherche s'il y a une alerte urgente "Non-Lue" à afficher sous forme de bandeau rouge vif au sommet.
    try { // Essaie de trouver.
      return _announcements.firstWhere( // Recherche le tout premier élément correspondant aux trois critères cumulatifs :
        (a) => a.priority == AnnouncePriority.urgent && a.isNew && !_readIds.contains(a.id), // Est de type urgent ET a moins de 48h ET n'a pas encore été lue par le clic de l'utilisateur.
      ); // Fin de condition finder.
    } catch (_) { // Si aucun résultat ne remonte (exception catchée).
      return null; // Retourne null (pas de bannière).
    } // Fin try/catch de l'existence d'urgence.
  } // Fin getter bannière urgence.

  @override // Construction UI.
  Widget build(BuildContext context) { // Fonction de rendu visuel de la page.
    if (_isLoading) { // Tant que loadData travaille.
      return Scaffold( // Cadre basique.
        appBar: AppBar(title: const Text('Annonces')), // Titre.
        body: const Center(child: CircularProgressIndicator()), // Animation de chargement classique au centre.
      ); // Fin UI chargement.
    } // Fin if blocant.

    final isDark = Theme.of(context).brightness == Brightness.dark; // Variable de lecture du thème de l'appareil (nuit=true).
    final surface = isDark ? AppColors.darkCard : Colors.white; // La couleur principale des éléments interactifs (les boites "cartes").
    final bg = isDark ? AppColors.darkBg : AppColors.slateBg; // Le fond mat ou sombre en arrière-plan.
    final accent = AppColors.tileRed; // Une couleur d'accentuation dérivée du rouge de la charte graphique ISET.

    final banner = _urgentBanner; // Prépare l'éventuel objet d'annonce urgente.

    return Scaffold( // Page finale.
      backgroundColor: bg, // Peinture fond.
      appBar: AppBar( // Barre en-tête de page.
        backgroundColor: surface, // Assorti aux autres widgets.
        elevation: 0, // Zéro ombre pour un effet plat (flat design).
        leading: IconButton( // Composant icône de retour.
          icon: const Icon(Icons.arrow_back_ios_new_rounded), // Flèche élégante arrondie vers la gauche.
          onPressed: () => Navigator.pop(context), // Fonction de navigation retour au parent.
        ), // Fin bouton précédent.
        title: Text('Annonces', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 18)), // Titre gras.
        actions: [ // Partie droite de l'en-tête (options).
          IconButton( // Bouton "Tout lire".
            icon: Icon(Icons.mark_email_read_rounded, color: AppColors.mutedText(context)), // Icône enveloppe avec un check, grisée pour ne pas voler la vedette.
            tooltip: 'Tout marquer comme lu', // Aide au survol pour l'accessibilité.
            onPressed: () => setState(() => _readIds.addAll(_announcements.map((a) => a.id))), // Insère TOUTES les ID dans le panier de Set "read" pour éteindre toutes les pastilles rouges.
          ), // Fin bouton tout vu.
        ], // Fin boutons de l'appBar.
      ), // Fin section d'en-tête Scaffold.
      body: _announcements.isEmpty ? Center( // Si l'API répond un tableau vide après l'état de chargement (pas d'annonces).
        child: Text('Aucune annonce disponible', style: GoogleFonts.plusJakartaSans(color: AppColors.mutedText(context))), // Message désolant.
      ) : ListView( // Sinon, le corps est une longue liste glissante.
        padding: EdgeInsets.zero, // Retire l'espacement initial inutile car le bandeau veut coller au plafond de l'Appbar.
        children: [ // La liste des widgets qui défileront sous le pouce.
          // ── Urgent Banner ── // Composant conditionnel pour une annonce ultra importante.
          if (banner != null) // N'ajoute au layout que si l'objet banner n'est pas nul.
            GestureDetector( // Rend cette grande bannière interactive au clic.
              onTap: () => _showAnnounceDetail(context, banner), // Ouvre le détail complet modal quand on appuie dessus.
              child: Container( // Le cadre de la bannière.
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0), // Laisse des aérations sur le côté et le haut.
                padding: const EdgeInsets.all(16), // Protège le texte avec un padding intérieur de 16px.
                decoration: BoxDecoration( // Design du cadre d'alerte.
                  gradient: LinearGradient( // Dégradé de couleur pour marquer le design "Premium".
                    colors: [const Color(0xFFEF4444), const Color(0xFFDC2626)], // Va d'un Rouge clair vif (gauche) à un rouge profond écarlate (droite).
                    begin: Alignment.topLeft, // Démarre en haut à gauche.
                    end: Alignment.bottomRight, // Finit en bas à droite.
                  ), // Fin description dégradé rouge.
                  borderRadius: BorderRadius.circular(18), // Arrondis prononcés propres.
                  boxShadow: [BoxShadow(color: const Color(0xFFEF4444).withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6))], // Produit un magnifique Halo lumineux rouge en dessous de la boîte pour la faire "flotter".
                ), // Fin styles.
                child: Row( // Organisation en ligne "Icône à gauche / Texte à droite".
                  children: [ // Les deux enfants de la ligne bannière.
                    const Icon(Icons.warning_rounded, color: Colors.white, size: 32), // Une grosse icône de triangle de signalisation bien visible en blanc.
                    const SizedBox(width: 14), // Espacement entre l'icône et la zone texte.
                    Expanded( // Le texte prend le reste, empêchant un débordement horizontal "Overflow".
                      child: Column( // Pile verticale (Petit Tag Urgent -> Titre Fort -> Consigne clic).
                        crossAxisAlignment: CrossAxisAlignment.start, // Bloc texte poussé à gauche.
                        children: [ // Lignes texte.
                          Text('URGENT', style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)), // Petit tag clairsemé en lettres capitales très aérées (lettreSpacing).
                          const SizedBox(height: 3), // Micro-espace.
                          Text(banner.title, style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis), // Le titre tronqué à 2 lignes maxi, gras, blanc total.
                          const SizedBox(height: 4), // Micro-espace.
                          Text('Appuyer pour lire →', style: GoogleFonts.plusJakartaSans(color: Colors.white60, fontSize: 11)), // Instruction d'action pour UX.
                        ], // Fin contenus de la bannière urgente.
                      ), // Fin colonne texte.
                    ), // Fin bloc expansion du texte urgence.
                  ], // Fin row bannière.
                ), // Fin layout bannière.
              ), // Fin conteneur décoratif.
            ), // Fin capteur de toucher bannière.

          // ── Category Chips ── // Ligne horizontale déroulante contenant les "pilules" pour filtrer la page.
          Container( // Cadre pour bloquer la hauteur du ruban glissant.
            height: 56, // Hauteur très précise pour tenir les pilules avec leur design "bubble".
            margin: const EdgeInsets.only(top: 12), // Décale sous la bannière urgente ou sous le header s'il n'y en a pas.
            child: ListView.separated( // Liste optimisée pour afficher des éléments avec un séparateur standard (espacement constant).
              scrollDirection: Axis.horizontal, // Fait défiler ce ruban uniquement horizontalement de gauche à droite.
              padding: const EdgeInsets.symmetric(horizontal: 16), // Décolle le début et la fin de liste des bords d'écran.
              itemCount: AnnounceCategory.values.length, // S'aligne sur le nombre d'éléments dans notre Enum, soit 5 pastilles.
              separatorBuilder: (_, __) => const SizedBox(width: 8), // Entre chaque pilule de filtre, insère automatiquement 8 pixels de vide.
              itemBuilder: (context, i) { // Fonction de construction pour fabriquer la pastille d'index "i".
                final cat = AnnounceCategory.values[i]; // Attrape la catégorie courante.
                final isSelected = cat == _selectedCategory; // Si l'état de la page montre que cette pastille est l'actuelle filtrée, variable est vraie.
                final count = cat == AnnounceCategory.all // Calcul asynchrone du badge indiquant le volume d'annonces de cette catégorie.
                  ? _announcements.length // Pour le filtre "Toutes", c'est la totalité complète des annonces.
                  : _announcements.where((a) => a.category == cat).length; // Sinon, filtre la grande liste temporairement pour compter le volume de la catégorie spécifique.
                return GestureDetector( // Rends l'onglet de catégorie interactif.
                  onTap: () => setState(() => _selectedCategory = cat), // Rafraîchit l'interface pour n'afficher que cette catégorie de filtrage.
                  child: AnimatedContainer( // Widget transitionnant sa propre couleur fluidement quand il est sélectionné/désélectionné.
                    duration: const Duration(milliseconds: 250), // Réagit en un quart de seconde.
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), // Aération interne qui définit la silhouette de la pilule filtrante.
                    decoration: BoxDecoration( // Encapsulage décoratif de la forme.
                      color: isSelected ? accent : accent.withValues(alpha: 0.08), // Le fond devient Rouge ISET si sélectionné, sinon très très légèrement coloré sur fond blanc.
                      borderRadius: BorderRadius.circular(20), // Bouts arrondis, pilule parfaite.
                    ), // Fin décoration pastille.
                    child: Row( // Aligne texte de la catégorie et le mini-badge numéraire de compteur.
                      mainAxisSize: MainAxisSize.min, // La ligne se compresse autant que possible, pour épouser le texte au plus près (largeur dynamique).
                      children: [ // Texte et Compteur.
                        Text( // Nom de la catégorie filtrante.
                          cat.label, // Ex: "Examens" depuis le Helper d'Enumération.
                          style: GoogleFonts.plusJakartaSans( // Typo.
                            fontSize: 12, fontWeight: FontWeight.w700, // Petit et mi-gras.
                            color: isSelected ? Colors.white : accent, // Écriture blanche sur fond coloré OU rouge sur fond clair (accessibilité contraste WCAG).
                          ), // Fin typographie.
                        ), // Fin texte catégorie.
                        const SizedBox(width: 5), // Léger décalage du badge.
                        Container( // Création manuelle d'un mini badge numéraire rectangulaire encadré.
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1), // Très dense, pas de marge en hauteur.
                          decoration: BoxDecoration( // Dessin badge.
                            color: isSelected ? Colors.white.withValues(alpha: 0.25) : accent.withValues(alpha: 0.15), // Si sélectionné un fond blanc semi-transparent, sinon un peu plus rouge que l'onglet.
                            borderRadius: BorderRadius.circular(10), // Minuscule arrondi interne de badge.
                          ), // Fin déco badge.
                          child: Text('$count', style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w800, color: isSelected ? Colors.white : accent)), // Le chiffre affiché en extra fort (ex: "4").
                        ), // Fin badge compte.
                      ], // Fin éléments de la pastille catégorie.
                    ), // Fin Row intérieure pastille.
                  ), // Fin animation container pour la pastille filtre.
                ); // Fin widget interaction filtre.
              }, // Fin builder de listes horizontales.
            ), // Fin du ListView de catégories.
          ), // Fin englobeur des filtres limitant la hauteur.

          const SizedBox(height: 8), // Décalage avec les premières annonces du fil d'actualité central.

          // ── Announce List ── // C'est ici que les objets cartes complètes sont ajoutés à l'écran.
          if (_filtered.isEmpty) // Si jamais la catégorie demandée est vide...
             Padding( // Bloc de compensation avec espace au-dessus.
                padding: const EdgeInsets.only(top: 30), // Pousse le texte au milieu visuel.
                child: Center(child: Text('Aucune annonce dans cette catégorie', style: GoogleFonts.plusJakartaSans(color: AppColors.mutedText(context)))), // Affiche un texte neutre d'absence avec couleur grisée douce.
             ) // Fin message de liste vide.
          else // Autrement, il y a des choses à afficher.
            ..._filtered.map((a) => _AnnounceCard( // Extrait chaque élément filtré dans l'ordre, et injecte un widget complet "_AnnounceCard" dans la page principale grâce au "..." Spread Operator Dart.
              announcement: a, // Passe les données JSON d'annonce.
              surface: surface, // Assure que la couleur thématique actuelle se propage.
              isRead: _readIds.contains(a.id), // Transmet le booléen calculé vérifiant si l'ID a déjà été lue dans ce Set d'état par l'utilisateur courant.
              onTap: () { // Construit la fonction d'action au clic sur chaque carte spécifique.
                setState(() => _readIds.add(a.id)); // Au moment du clic, force le rafraîchissement d'état en rajoutant ce chiffre ID à la base "lu", ce qui repeindra le widget (éteignant son point rouge isUnread).
                _showAnnounceDetail(context, a); // Ouvre le Modal Bottom Sheet de la fiche technique détaillée (Pleine lecture).
              }, // Fin bloc d'exécution de fonction de callback de tap de carte.
            )), // Fin exécution du Mapping de cartes vers l'arbre de rendu.

          const SizedBox(height: 80), // Crée de l'espace vide sous la dernière annonce, pour être certain que le footer de système d'exploitation ne cache pas une annonce de liste.
        ], // Fin enfants principaux de ListView global.
      ), // Fin body page.
    ); // Fin Scaffold écran annonce globale.
  } // Fin méthode Build.

  void _showAnnounceDetail(BuildContext context, Announcement a) { // Affiche un tiroir de lecture (modal) par le bas couvrant l'écran avec le texte détaillé de l'annonce.
    showModalBottomSheet( // Outil de tiroir Flutter.
      context: context, // Navigation parent.
      isScrollControlled: true, // Autorise le panneau à remonter très haut sur l'écran (jusqu'à 95% avec les propriétés en dessous).
      backgroundColor: Colors.transparent, // Coupe le fond du tiroir natif pour dessiner nos propres coins arrondis personnalisés.
      builder: (_) => DraggableScrollableSheet( // Le panneau qui peut glisser et se redimensionner sous le doigt de l'utilisateur.
        initialChildSize: 0.8, // S'ouvre à 80% de hauteur d'écran.
        maxChildSize: 0.95, // Ne dépasse jamais la barre d'heure du système (95%).
        minChildSize: 0.4, // Peut se réduire jusqu'à 40% avant de se fermer.
        builder: (_, controller) => Container( // Conteneur du visuel du tiroir.
          decoration: BoxDecoration( // Encapsule avec couleur de thème local.
            color: AppColors.cardBg(context), // Fond dynamique de carte, gère la lueur mode nuit.
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), // Arrondis énormes en haut uniquement, classique du design iOS "BottomSheet".
          ), // Fin du design cadre modal.
          child: ListView( // Organise le texte sans fin.
            controller: controller, // Connecte la liste déroulante au DraggableScrollableSheet, permettant de glisser toute la page quand on arrive en haut.
            padding: const EdgeInsets.all(24), // Marges aérées tout autour de la zone de lecture.
            children: [ // Textes et contenus de l'annonce détaillée.
              Center( // Pour positionner l'icône indicatrice.
                child: Container( // Petit trait gris tout en haut incitant le glissement (Grip handle).
                  width: 36, height: 4, // Rectangle plat.
                  decoration: BoxDecoration( // Stylise le handle.
                    color: AppColors.mutedText(context).withValues(alpha: 0.3), // Teinte gris neutre adoucie.
                    borderRadius: BorderRadius.circular(2), // Extrémités arrondies.
                  ), // Fin handle styling.
                ), // Fin grip handle.
              ), // Fin centrage du grip.
              const SizedBox(height: 20), // Saute du handle jusqu'au contenu.
              // Priority badge // Alignement de l'indicateur de priorité de l'annonce avec d'autres tags.
              Row( // Range horizontalement.
                children: [ // Les éléments pillules du tag.
                  Container( // Pillule "Urgent/Info".
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), // Rembourrage pilule.
                    decoration: BoxDecoration( // Contour et fond.
                      color: a.priority.color.withValues(alpha: 0.1), // Translucide (ex: rouge très clair pour urgent).
                      borderRadius: BorderRadius.circular(10), // Coins arrondis.
                    ), // Fin décoration pilule d'urgence.
                    child: Row( // Aligne icône et texte de la pilule.
                      mainAxisSize: MainAxisSize.min, // Occupe juste l'espace du texte pour s'ajuster.
                      children: [ // Composants d'indicateur.
                        Icon(a.priority.icon, size: 14, color: a.priority.color), // L'icône du niveau de danger (Ex: warning jaune, ou mégaphone bleu).
                        const SizedBox(width: 5), // Aération.
                        Text(a.priority.label, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w800, color: a.priority.color)), // Le nom brut "URGENT", "IMPORTANT".
                      ], // Fin des composants internes.
                    ), // Fin agencement indicateur urgence.
                  ), // Fin de la zone pilule urgence.
                  const SizedBox(width: 8), // Écart avec la pilule de la catégorie associée.
                  Container( // Pillule de "Sujet/Catégorie".
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), // Dimensions de texte.
                    decoration: BoxDecoration( // Mise en valeur de catégorie.
                      color: AppColors.accentBlue.withValues(alpha: 0.08), // Le fond de catégorie est toujours un bleu clair pastel.
                      borderRadius: BorderRadius.circular(10), // Rayon de courbure.
                    ), // Fin de style de tag catégorie.
                    child: Text(a.category.label, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.accentBlue)), // Texte du type (Ex: "Administratif") en bleu gras.
                  ), // Fin de la deuxième pilule.
                ], // Fin des enfants des tags informatifs hauts.
              ), // Fin row tags annonce.
              const SizedBox(height: 14), // Espacement après les badges.
              Text(a.title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900, fontSize: 18, height: 1.3)), // Titre immense de l'annonce, avec une bonne hauteur de ligne pour aérer sur plusieurs paragraphes.
              const SizedBox(height: 8), // Aération avec les métadonnées.
              Row( // Ligne contenant l'auteur de l'annonce et sa date sous format horizontal.
                children: [ // Auteur, Icône date, Date.
                  Icon(Icons.person_rounded, size: 13, color: AppColors.mutedText(context)), // Tête humaine neutre.
                  const SizedBox(width: 4), // Espace.
                  Text(a.author, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context))), // L'auteur (Ex: "Scolarité", ou Nom de prof).
                  const SizedBox(width: 12), // Séparateur large avant la date.
                  Icon(Icons.calendar_today_rounded, size: 13, color: AppColors.mutedText(context)), // Agenda calendaire natif.
                  const SizedBox(width: 4), // Espace.
                  Text(a.date, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context))), // Heure lisible par l'utilisateur.
                ], // Fin méta auteur date.
              ), // Fin organisation row métas.
              const Divider(height: 28), // Une séparation franche avec l'entête et le texte principal avec des marges intégrées (28).
              Text(a.body, style: GoogleFonts.plusJakartaSans(fontSize: 14, height: 1.7, color: AppColors.mainText(context))), // Le bloc de texte essentiel : Le contenu complet avec un bon interlignage de 1.7 pour lecture agréable (comme Medium).
              if (a.attachments.isNotEmpty) ...[ // Section optionnelle pour afficher des documents associés (PDF). N'apparaît que si le tableau d'attachements de l'objet est rempli.
                const SizedBox(height: 20), // Écarte le texte des fichiers.
                Text('Pièces jointes', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14)), // Titre de sous-section gras.
                const SizedBox(height: 10), // Écart avec la liste des fichiers attachés.
                ...a.attachments.map((att) { // Transforme dynamiquement chaque attachement en une carte téléchargeable interactive.
                  final attName = att is Map ? att['name'] ?? 'Fichier' : att.toString(); // Parse potentiellement le nom de fichier ou force 'Fichier' si inconnu pour l'affichage.
                  final attUrl = att is Map ? att['url'] : att.toString(); // Extrait l'URL du fichier pour le téléchargement.
                  return GestureDetector( // Rend la tuile de fichier interactive.
                    onTap: () async { // Fonction de callback asynchrone lors du clic.
                      if (attUrl != null && attUrl.isNotEmpty) { // Vérifie que l'URL est valide.
                        final Uri url = Uri.parse(attUrl); // Convertit la chaîne en objet Uri.
                        if (await canLaunchUrl(url)) { // Vérifie si le système peut ouvrir ce type de lien.
                          await launchUrl(url, mode: LaunchMode.externalApplication); // Lance l'URL dans le navigateur ou l'application externe pour forcer le téléchargement.
                        } // Fin condition canLaunchUrl.
                      } // Fin vérification URL.
                    }, // Fin gestion onTap.
                    child: Container( // Encapsuleur pour la "tuile fichier".
                      margin: const EdgeInsets.only(bottom: 8), // Écarte les fichiers listés.
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), // Rembourrage du bouton de fichier.
                      decoration: BoxDecoration( // Design du bouton téléchargement.
                        color: const Color(0xFFEF4444).withValues(alpha: 0.08), // Rouge transparent ISET par défaut.
                        borderRadius: BorderRadius.circular(12), // Boutons de fichier softs.
                      ), // Fin decoration widget fichier.
                      child: Row( // Liste icône PDF / Nom / Icône download.
                        children: [ // Layout de tuile fichier.
                          const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFFEF4444), size: 20), // L'icône de base simulant toujours un PDF rouge.
                          const SizedBox(width: 10), // Espace fichier.
                          Expanded(child: Text(attName, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 13))), // Prend la place disponible et nomme le document au milieu.
                          const Icon(Icons.download_rounded, color: Color(0xFFEF4444), size: 18), // Icône interactive suggérant l'action de sauvegarde.
                        ], // Fin ligne fichier.
                      ), // Fin disposition fichier.
                    ), // Fin encart fichier unique.
                  ); // Fin widget interactif fichier.
                }), // Fin du parse itératif des fichiers (Map).
              ], // Fin section optionnelle (Opérateur spread).
              const SizedBox(height: 20), // Vide sous les potentiels fichiers pour ne pas caler l'écran tout en bas.
            ], // Fin liste de widgets à l'intérieur du modal de lecture.
          ), // Fin d'arborescence Modal listView.
        ), // Fin bloc contenant la page coulissante Draggable.
      ), // Fin fondement du DraggableScroll.
    ); // Appel final du ShowModal native.
  } // Fin méthode appel ouverture pop-up de lecture annonce.
} // Fin gestion de la state-page des annonces.

// ─── Announce Card ──────────────────────────────────────────────────────────── // Zone des classes UI de petits composants réutilisables (Les tuiles isolées).

class _AnnounceCard extends StatelessWidget { // Objet abstrait visuel affichant l'aperçu résumé d'une annonce spécifique au sein de la grande liste.
  final Announcement announcement; // Les données requises complètes passées à la carte.
  final Color surface; // Fond coloré contextuel.
  final bool isRead; // Indique si la carte a déjà été pressée.
  final VoidCallback onTap; // La fonction à déclencher lors du toucher (ouvre souvent le modal).

  const _AnnounceCard({ // Initialise.
    required this.announcement, // Passage obligatoire de l'objet de données annonce.
    required this.surface, // Background requis parent.
    required this.isRead, // Variable vérifiant état lecture.
    required this.onTap, // Transfert du déclencheur callback.
  }); // Constructeur structuré avec attributs nommés.

  @override // Rend le visuel d'aperçu d'annonce "Tuile" (feed post).
  Widget build(BuildContext context) { // Constitution carte.
    final a = announcement; // Pseudo abrégé local pour alléger le code d'appel des champs de la carte (Ex: au lieu de announcement.title on fait a.title).
    final isUnread = a.isNew && !isRead; // Combine la condition de l'âge inférieur à 48h ET le fait que l'utilisateur local (via SharedPreferences virtuelles) n'a jamais cliqué.

    return GestureDetector( // Englobe la tuile pour rendre chaque surface cliquable avec doigt (pas seulement le texte).
      onTap: onTap, // Relaie le clic vers la fonction du widget state principal parent.
      child: AnimatedContainer( // Conteneur qui transite ses styles avec une micro animation lors du clic lu/nonlu.
        duration: const Duration(milliseconds: 250), // Rapidité de changement du style de l'état vu.
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10), // Évite de s'étaler sur la largeur de la page avec 16 de paddings et décolle le voisin d'en bas (10).
        padding: const EdgeInsets.all(14), // Protège le texte qui tapisse l'intérieur de la carte.
        decoration: BoxDecoration( // Aspect d'une tuile dans la liste infinie.
          color: surface, // Assorti (White ou Dark grey selon thème de la plateforme).
          borderRadius: BorderRadius.circular(16), // Rondeur constante des composants "Cards" ISET Sisi.
          border: Border.all( // La bordure va s'activer pour clignoter ou indiquer une urgence non lue de manière prégnante à l'étudiant.
            color: isUnread ? a.priority.color.withValues(alpha: 0.3) : AppColors.borderColor(context), // Une annonce de moins de 48h jamais cliquée aura une bordure colorée transparente de la couleur de son degré d'urgence. Sinon bordure grise basique.
            width: isUnread ? 1.5 : 1, // Épaissit ce contour si c'est nouveau pour le ressortir légèrement de la liste.
          ), // Fin logique contour actif de message frais.
          boxShadow: [BoxShadow(color: AppColors.shadowColor(context), blurRadius: 8, offset: const Offset(0, 3))], // Ajoute une fine ombre générique pour découper la surface du fond.
        ), // Fin customisation encadré tuile annonce.
        child: Row( // Dispose deux éléments vitaux : une grande barre colorée verticale fine à gauche (pour la priorité Liseret), et les infos textes au centre et à droite de la tuile.
          crossAxisAlignment: CrossAxisAlignment.start, // Accroche les contenus en haut de la carte (pour contrer un alignement vertical centré inopportun de Row).
          children: [ // Les deux piles gauche (bande) et droite (Infos).
            // Left priority stripe // Élément purement design de balise d'index visuelle de filigrane.
            Container( // Un bloc neutre.
              width: 4, // 4 Pixels de large. Une toute petite lame/rayure.
              height: 60, // S'étale sur la hauteur approximative de la tuile.
              decoration: BoxDecoration( // Paint de la raie latérale gauche d'urgence.
                color: a.priority.color, // Teinte franche correspondant (Vert, bleu, rouge...).
                borderRadius: BorderRadius.circular(4), // Pointes douces de lame.
              ), // Fin raie couleur.
            ), // Fin colonne indicateur visuel de stripe d'urgence latérale de la "feed card".
            const SizedBox(width: 12), // Protège la raie et recule le texte plus loin de la bande.
            Expanded( // Ce composant de texte principal doit être autorisé à monopoliser tout l'espace restant pour y placer plusieurs lignes superposées d'informations compressées sans créer d'erreur de débordement graphique d'écran ("RenderFlex overflowed...").
              child: Column( // Pile du centre-droit textuelle de prévisualisation.
                crossAxisAlignment: CrossAxisAlignment.start, // Bloc typographique aligné strictement à gauche.
                children: [ // La stratification interne des textes de l'aperçu.
                  Row( // Sommet de l'aperçu avec les étiquettes mini.
                    children: [ // Tags minuscules au dessus du gros titre.
                      Container( // Le petit Badge de niveau d'Alerte au-dessus.
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), // Tout petit.
                        decoration: BoxDecoration( // Mise en forme de tag.
                          color: a.priority.color.withValues(alpha: 0.1), // Assorti au stripe.
                          borderRadius: BorderRadius.circular(6), // Petits arrondis de tag.
                        ), // Fin tag priorité.
                        child: Text(a.priority.label, style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w800, color: a.priority.color)), // Étiquette texte super grasse.
                      ), // Fin tag d'Alerte haut.
                      const SizedBox(width: 6), // Écart.
                      Text(a.category.label, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.mutedText(context))), // Le texte de catégorie très fondu en gris à côté du niveau d'urgence.
                      const Spacer(), // Repousse l'élément suivant "Point de nouveauté" tout au fond à droite dans le coin de la carte !
                      if (isUnread) // Logique : Est-ce un nouveau message (unread point notif bleu) ?
                        Container( // Rond bleu ou rouge de message non consulté.
                          width: 8, height: 8, // Rond point de notification de 8 pixels.
                          decoration: BoxDecoration(color: a.priority.color, shape: BoxShape.circle), // Dessine un point parfait reprenant la couleur de la carte.
                        ), // Fin point non-lu.
                    ], // Fin enfants Row d'entête d'une tuile (Tags & Point).
                  ), // Fin bandeau supérieur de l'aperçu card.
                  const SizedBox(height: 6), // Marge du bas.
                  Text( // Élément le plus important du résumé : le titre.
                    a.title, // La donnée ("Le contrôle est annulé etc").
                    style: GoogleFonts.plusJakartaSans( // Typo modern.
                      fontWeight: isUnread ? FontWeight.w800 : FontWeight.w700, // Encore un niveau d'interaction : Si c'est tout neuf, c'est extra gras !
                      fontSize: 13, // Standard lecture de feed UI app mobile.
                      color: AppColors.mainText(context), // Adapté clair/sombre en direct.
                    ), // Fin configuration graphique du grand titre aperçu.
                    maxLines: 2, // Limite son affichage pour ne pas écraser la feed-list globale de l'interface en cas de roman en objet.
                    overflow: TextOverflow.ellipsis, // Coupe avec "..." la fin si c'est démesuré.
                  ), // Fin objet Titre condensé.
                  const SizedBox(height: 5), // Espacement du paragraphe du corps.
                  Text( // Aperçu du texte complet qui sera détaillé dans le tiroir bottom-sheet (Sub-text intro).
                    a.body, // La vraie grosse chaîne JSON (les 500 mots, etc).
                    style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.mutedText(context)), // Affiché en tout petit, estompé "muted" pour montrer que ce n'est qu'un résumé.
                    maxLines: 1, // On n'autorise expressément qu'une seule et unique ligne de contexte. Tout se passe dans le tiroir de l'UX !
                    overflow: TextOverflow.ellipsis, // Tronqué immédiatement à l'horizontale.
                  ), // Fin Sub-texte ou extrait texte corps.
                  const SizedBox(height: 6), // Dernier écart de fondation pour le "Footer" de la tuile de preview.
                  Row( // Barre finale d'info miniature (Auteur | Date | Fichiers associés).
                    children: [ // Méta infos alignées en bas.
                      Icon(Icons.person_outline_rounded, size: 11, color: AppColors.mutedText(context)), // Micro icône bonhomme creux.
                      const SizedBox(width: 3), // Écart mini.
                      Text(a.author, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.mutedText(context))), // Le nom de la personne en texte ultra petit.
                      const SizedBox(width: 8), // Espace significatif avant la date.
                      Icon(Icons.access_time_rounded, size: 11, color: AppColors.mutedText(context)), // Micro icône horloge / temps.
                      const SizedBox(width: 3), // Espace mini.
                      Text(a.date, style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.mutedText(context))), // "14 avr", textuel discret.
                      if (a.attachments.isNotEmpty) ...[ // Optionnel : Signale depuis la feed-list s'il va y avoir un PDF ou une image à récupérer dedans !
                        const SizedBox(width: 8), // Aère.
                        Icon(Icons.attach_file_rounded, size: 11, color: AppColors.mutedText(context)), // Icône de trombone classique email universelle.
                        Text('${a.attachments.length}', style: GoogleFonts.plusJakartaSans(fontSize: 10, color: AppColors.mutedText(context))), // Calcule vite la taille du tableau (Ex: "2" indique deux PDF inclus).
                      ], // Fin condition pièce jointe sur aperçu.
                    ], // Fin enfants Row du footer carte preview.
                  ), // Fin disposition de dernière ligne.
                ], // Fin des lignes s'empilant de l'aperçu général central étendu.
              ), // Fin colonne d'information de droite, composante texte centralisée.
            ), // Fin expansion qui repousse le reste d'UI.
          ], // Fin architecture générale gauche-droite de cette tuile post carte.
        ), // Fin disposition de base ligne carte.
      ), // Fin enveloppe AnimatedContainer et fin conteneur tuile de fond d'écran liste.
    ); // Fin de l'activation du retour interactif.
  } // Fin méthode rendu card miniature spécifique "Annonce ISET".
} // Clôture absolue du fichier d'Annonces globales.
