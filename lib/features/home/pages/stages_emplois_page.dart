import 'package:flutter/material.dart'; // Importation du composant visuel de base de Flutter.
import 'package:google_fonts/google_fonts.dart'; // Outil pour utiliser des polices de caractères Google personnalisées.
import 'package:intl/intl.dart'; // Paquet pour le formatage (dates).
import '../../../core/theme/app_colors.dart'; // Définitions centralisées des couleurs.
import '../../../core/services/api_service.dart'; // Accès aux requêtes back-end.

// ─── Data Models ───────────────────────────────────────────────────────────── // Structures de données.

enum OfferType { stage, emploi } // Choix possibles pour le type d'offre.
enum OfferLevel { tous, l1, l2, l3, m1, m2 } // Niveaux d'étude.

extension OfferTypeLabel on OfferType { // Helper visuel pour le type d'offre.
  String get label => this == OfferType.stage ? 'Stage' : 'Emploi'; // Texte français.
  Color get color => this == OfferType.stage ? const Color(0xFF10B981) : const Color(0xFF3B82F6); // Vert (Stage) / Bleu (Emploi).
  IconData get icon => this == OfferType.stage ? Icons.school_rounded : Icons.business_center_rounded; // Icônes.
} // Fin de l'extension.

class JobOffer { // Modèle d'offre de stage ou d'emploi.
  final int id; // Identifiant de l'offre.
  final String title; // Titre du poste (ex: Développeur Flutter).
  final String company; // Nom de l'entreprise.
  final String location; // Lieu ou ville.
  final OfferType type; // Type (stage/emploi).
  final String duration; // Durée du contrat ou stage.
  final String posted; // Date de publication.
  final List<String> skills; // Liste des compétences requises.
  final String description; // Description détaillée.
  final bool isNew; // Drapeau indiquant une nouveauté (<48h).
  final bool isSaved; // Drapeau favori.
  final String salary; // Rémunération proposée.

  const JobOffer({ // Constructeur constant.
    required this.id, // Requis.
    required this.title, // Requis.
    required this.company, // Requis.
    required this.location, // Requis.
    required this.type, // Requis.
    required this.duration, // Requis.
    required this.posted, // Requis.
    required this.skills, // Requis.
    required this.description, // Requis.
    this.isNew = false, // Par défaut non nouveau.
    this.isSaved = false, // Par défaut non sauvegardé.
    this.salary = '', // Par défaut vide.
  }); // Fin de déclaration.

  factory JobOffer.fromJson(Map<String, dynamic> json) { // Constructeur depuis un JSON.
    OfferType t = (json['type'] == 'emploi') ? OfferType.emploi : OfferType.stage; // Mapping du type.

    String timeAgo = ''; // Chaîne affichant l'âge de l'offre.
    bool isNewItem = false; // Par défaut non nouvelle.
    if (json['created_at'] != null) { // Vérification de la date de création.
      final dt = DateTime.parse(json['created_at']); // Parsing de la date.
      final diff = DateTime.now().difference(dt); // Différence avec aujourd'hui.
      isNewItem = diff.inHours < 48; // Si moins de 48h, c'est nouveau.
      
      if (diff.inDays > 1) { // Formatage "Il y a X jours".
        timeAgo = 'Il y a ${diff.inDays} jours'; // Texte jours.
      } else if (diff.inHours > 1) { // Formatage "Il y a X heures".
         timeAgo = 'Il y a ${diff.inHours} heures'; // Texte heures.
      } else { // Formatage très récent.
         timeAgo = 'Récemment'; // Texte récent.
      } // Fin conditions date.
    } // Fin bloc date.

    List<String> parsedSkills = []; // Liste vide pour les compétences.
    if (json['requirements'] != null) { // S'il y a des pré-requis.
      parsedSkills = json['requirements'].toString().split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(); // Séparation par virgule et nettoyage.
    } // Fin parsing skills.

    return JobOffer( // Renvoi de l'objet formatté.
      id: json['id'], // Injection ID.
      title: json['title'] ?? '', // Injection Titre.
      company: json['company'] ?? '', // Injection Entreprise.
      location: json['location'] ?? '', // Injection Lieu.
      type: t, // Injection Type calculé.
      duration: json['duration'] ?? '', // Injection Durée.
      posted: timeAgo, // Injection temps relatif.
      skills: parsedSkills, // Injection compétences en liste.
      description: json['description'] ?? '', // Injection description complète.
      isNew: isNewItem, // Injection booléen de nouveauté.
    ); // Fin de la construction via Factory.
  } // Fin du parsing JSON.
} // Fin de la classe Modèle.

// ─── Main Page ──────────────────────────────────────────────────────────────── // Début de l'UI principale de la page.

/// Full Internships & Jobs page with tabs, search, offer cards and detail sheet.
class StageEmploisPage extends StatefulWidget { // Déclaration de la page avec un état modifiable.
  const StageEmploisPage({super.key}); // Constructeur.

  @override // Surcharge création d'état.
  State<StageEmploisPage> createState() => _StageEmploisPageState(); // Lie l'interface à son état logique.
} // Fin du Widget.

class _StageEmploisPageState extends State<StageEmploisPage> with SingleTickerProviderStateMixin { // Logique d'état incluant un Ticker pour la barre d'onglets (TabBar).
  late TabController _tabController; // Contrôleur gérant les onglets "Tout", "Stages", "Emplois".
  String _searchQuery = ''; // Texte de recherche courant.
  final _searchController = TextEditingController(); // Objet Flutter captant le texte saisi.
  final Set<int> _savedIds = {}; // Collection (Set) stockant temporairement les ID des offres "sauvegardées/favorites".

  List<JobOffer> _allOffers = []; // La liste globale des offres téléchargées.
  bool _isLoading = true; // État de chargement initial du réseau.

  @override // Surcharge démarrage.
  void initState() { // Exécuté à la première ouverture.
    super.initState(); // Appel parent obligatoire.
    _tabController = TabController(length: 3, vsync: this); // Initialise 3 onglets.
    _loadData(); // Charge les données API.
  } // Fin init.

  Future<void> _loadData() async { // Fonction de chargement réseau.
    final data = await ApiService.getJobOffers(); // Récupère le payload.
    setState(() { // Indique à Flutter de reconstruire l'UI.
      _allOffers = data.map((j) => JobOffer.fromJson(j)).toList(); // Construit la liste typée.
      _isLoading = false; // Stoppe le spinner d'attente.
    }); // Fin refresh.
  } // Fin loadData.

  List<JobOffer> _offersForTab(int tabIdx) { // Fonction de filtrage de la liste pour un onglet spécifique.
    if (_allOffers.isEmpty) return []; // Retourne vide si aucune donnée.
    final type = tabIdx == 0 ? null : (tabIdx == 1 ? OfferType.stage : OfferType.emploi); // Null = Tout, sinon on cible Stage ou Emploi selon l'index d'onglet.
    return _allOffers.where((o) { // Filtre global sur la liste.
      if (type != null && o.type != type) return false; // Exclut ce qui n'est pas du bon type.
      if (_searchQuery.isNotEmpty) { // Si on a tapé un texte.
        final q = _searchQuery.toLowerCase(); // Texte normalisé en minuscules.
        return o.title.toLowerCase().contains(q) || // Correspond au titre ?
               o.company.toLowerCase().contains(q) || // Ou à l'entreprise ?
               o.skills.any((s) => s.toLowerCase().contains(q)); // Ou à l'une des compétences ?
      } // Fin condition de recherche.
      return true; // Si on arrive là, on garde l'élément.
    }).toList(); // Renvoie la liste finale pour cet onglet.
  } // Fin fonction de tri par onglet.

  @override // Surcharge de nettoyage.
  void dispose() { // A la fermeture de la page.
    _tabController.dispose(); // Libère le contrôleur d'onglets de la mémoire.
    _searchController.dispose(); // Libère le capteur texte de la mémoire.
    super.dispose(); // Appel parent.
  } // Fin dispose.

  @override // Construction UI de l'écran global.
  Widget build(BuildContext context) { // S'exécute à chaque changement d'état.
    if (_isLoading) { // État de chargement actif.
      return Scaffold( // Page d'attente.
        appBar: AppBar(title: const Text('Stages & Emplois')), // Titre statique.
        body: const Center(child: CircularProgressIndicator()), // Roue de chargement infinie.
      ); // Fin retour d'attente.
    } // Fin if.

    final isDark = Theme.of(context).brightness == Brightness.dark; // Variable d'état de Nuit.
    final surface = isDark ? AppColors.darkCard : Colors.white; // Fond clair/sombre.
    final bg = isDark ? AppColors.darkBg : AppColors.slateBg; // Fond étendu du corps de page.
    final accent = AppColors.tileGreen; // Couleur dominante : "Vert ISET".

    return Scaffold( // Page finale.
      backgroundColor: bg, // Peinture fond global.
      body: NestedScrollView( // Liste défilante spéciale permettant un en-tête rétractable.
        headerSliverBuilder: (ctx, _) => [ // Zone d'en-tête (Slivers).
          SliverAppBar( // Barre d'application extensible/rétractable au scroll.
            backgroundColor: surface, // Teinte surface de l'Appbar.
            elevation: 0, // Plat, pas d'ombre.
            pinned: true, // Fixe la barre en haut même quand on scroll loin.
            leading: IconButton( // Bouton "Retour".
              icon: const Icon(Icons.arrow_back_ios_new_rounded), // Flèche IOS.
              onPressed: () => Navigator.pop(context), // Clic retour.
            ), // Fin flèche.
            title: Text( // Titre centré.
              'Stages & Emplois', // Libellé.
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 18), // Typographie en gras.
            ), // Fin titre.
            actions: [ // Icônes de droite.
              IconButton( // Icône cloche.
                icon: Icon(Icons.notifications_none_rounded, color: accent), // Dessin notification verte.
                onPressed: () => _showAlertDialog(context), // Clic pour gérer l'alerte des jobs.
              ), // Fin IconButton notification.
            ], // Fin liste actions.
            bottom: PreferredSize( // Espace additionnel en dessous du titre dans la barre du haut.
              preferredSize: const Size.fromHeight(108), // Taille réservée pour inclure Champ Recherche + Onglets.
              child: Column( // Empilement des éléments en bas de SliverAppBar.
                children: [ // Zone recherche et zone onglets.
                  // Search bar // Champ de texte customisé.
                  Padding( // Aération latérale.
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10), // Écart avec les bords du téléphone.
                    child: Container( // Englobe physiquement le champ.
                      height: 44, // Barre pas trop haute.
                      decoration: BoxDecoration( // Look de la barre.
                        color: isDark ? AppColors.darkBg : AppColors.slateBg, // Contraste interne au bloc surface.
                        borderRadius: BorderRadius.circular(14), // Bords ronds lisses.
                        border: Border.all(color: AppColors.borderColor(context)), // Léger trait entourant.
                      ), // Fin décoration box recherche.
                      child: TextField( // Entrée utilisateur classique textuelle.
                        controller: _searchController, // Relie ce champ à notre var d'état.
                        onChanged: (v) => setState(() => _searchQuery = v), // Modifie le texte en live et refiltre tout !
                        style: GoogleFonts.plusJakartaSans(fontSize: 13), // Typo de saisie interne.
                        decoration: InputDecoration( // Finitions internes.
                          prefixIcon: Icon(Icons.search_rounded, color: AppColors.mutedText(context), size: 20), // Loupe grise à gauche.
                          hintText: 'Chercher un poste, compétence, entreprise...', // Placeholder explicatif.
                          hintStyle: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context)), // Style du placeholder.
                          border: InputBorder.none, // Enlève la ligne moche native.
                          contentPadding: const EdgeInsets.symmetric(vertical: 12), // Assure le centrage vertical du texte saisi avec la loupe.
                        ), // Fin config déco interne.
                      ), // Fin du TextField complet.
                    ), // Fin Conteneur TextField.
                  ), // Fin Marge TextField.
                  // Tabs // Boutons interactifs "Tout, Stages, Emplois".
                  TabBar( // Le composant de navigation par onglets !
                    controller: _tabController, // Relié à _tabController instancié au départ.
                    labelColor: accent, // Texte coloré "Vert" si sélectionné.
                    unselectedLabelColor: AppColors.mutedText(context), // Texte "Gris" si non sélectionné.
                    indicatorColor: accent, // Trait de soulignement "Vert".
                    indicatorWeight: 3, // Épaisseur du trait de soulignement.
                    labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13), // Écriture sélectionnée (Gras).
                    unselectedLabelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 13), // Écriture normale (Moins gras).
                    tabs: const [ // Les titres de ces fameux onglets :
                      Tab(text: 'Tout'), // Premier index (0).
                      Tab(text: 'Stages'), // Second index (1).
                      Tab(text: 'Emplois'), // Troisième index (2).
                    ], // Fin liste titres tabs.
                    onTap: (_) => setState(() {}), // Rafraichissement forcé quand l'utilisateur change d'onglet, pour recalculer le builder (surtout utile pour des effets UI annexes).
                  ), // Fin du TabBar !!
                ], // Fin des blocs du header inférieur (Sliver Bottom).
              ), // Fin Colonne Mère des contrôles.
            ), // Fin bloc PreferredSize (Réservation hauteur Appbar).
          ), // Fin SliverAppBar (En-tête intelligent).
        ], // Fin builder de header.
        body: TabBarView( // Le composant Mère affichant les Pages relatives à l'onglet sélectionné !!
          controller: _tabController, // Suit le TabBar ci-dessus.
          children: [0, 1, 2].map((tabIdx) { // Boucle itérative qui va générer 3 Vues (Une par onglet) !
            final offers = _offersForTab(tabIdx); // Demande à l'helper les offres spécifiques de la vue (0=Tout, 1=Stage...).
            if (offers.isEmpty) return _buildEmpty(context, accent); // Si le tableau renvoyé est vide, affiche une vue Empty State personnalisée !
            return ListView.builder( // Sinon, monte une liste défilante paresseuse !
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 80), // Marge évitant d'être collé aux bords ou de taper le bas d'écran.
              itemCount: offers.length, // Nombre total d'offres à rendre !
              itemBuilder: (context, i) { // Factory de rendu pour la ligne 'i'.
                final offer = offers[i]; // Élément spécifique à cette ligne.
                return _OfferCard( // Construit un Widget pure d'Offre "Carte".
                  offer: offer, // Passe le modèle JSON.
                  surface: surface, // Passe la couleur locale UI Nuit/Jour.
                  isSaved: _savedIds.contains(offer.id), // Passe "vrai" si cet ID d'offre est dans le Set mémoire temporaire des sauvegardes (Favoris).
                  onSave: () => setState(() { // Fonction Clic sur le "Signet/Favori".
                    if (_savedIds.contains(offer.id)) { // Logique Toggle "Toggle":
                      _savedIds.remove(offer.id); // L'enlever s'il y était.
                    } else { // Ou :
                      _savedIds.add(offer.id); // L'ajouter s'il n'y était pas.
                    } // Fin test de présence signet.
                  }), // Fin de la closure asynchrone State de Sauvegarde !
                  onTap: () => _showOfferDetail(context, offer), // Clic sur toute la carte : Déclenche le Sheet descriptif complet !!
                ); // Fin rendu Card Offre.
              }, // Fin builder de ListView Fichier.
            ); // Fin rendu liste Fichier.
          }).toList(), // Transforme le tout en liste enfant pour le TabBarView.
        ), // Fin TabBarView.
      ), // Fin NestedScrollView complet de Page Emplois !
    ); // Retour absolu de l'échafaudage.
  } // Fin Build principal.

  Widget _buildEmpty(BuildContext context, Color accent) { // Helper de rendu d'erreur quand une liste est vide.
    return Center( // Centre l'alerte sur l'écran.
      child: Column( // Empilement vertical de l'erreur.
        mainAxisAlignment: MainAxisAlignment.center, // Centrage strict.
        children: [ // Les éléments :
          Icon(Icons.work_off_rounded, size: 72, color: accent.withValues(alpha: 0.3)), // Icône de valise barrée géante et translucide.
          const SizedBox(height: 16), // Aération.
          Text('Aucune offre trouvée', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.mainText(context))), // Gros titre.
          const SizedBox(height: 6), // Écart.
          Text('Modifiez votre recherche', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.mutedText(context))), // Suggestion de résolution.
        ], // Fin enfants EmptyState.
      ), // Fin Colonne.
    ); // Fin vue vide.
  } // Fin EmptyState UI.

  void _showAlertDialog(BuildContext context) { // Ouvre une popup native OS (Boite de dialogue modale au centre de l'écran).
    showDialog( // Commande Material Design Flutter.
      context: context, // Contexte UI actuel.
      builder: (_) => AlertDialog( // Dessine l'alerte !
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), // Arrondis lisses très modernes.
        title: Text('Alertes Emploi', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800)), // Titre de la Popup.
        content: Text('Recevoir des notifications pour les nouvelles offres correspondant à votre profil ?', // Phrase explicative.
          style: GoogleFonts.plusJakartaSans(fontSize: 13)), // Typo classique.
        actions: [ // Les boutons en bas à droite de la boite de dialogue !
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')), // Bouton transparent d'annulation.
          ElevatedButton( // Bouton coloré "Action positive".
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.tileGreen, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), // Peint en vert ISET !
            onPressed: () => Navigator.pop(context), // Clic simule l'activation et ferme la modale.
            child: Text('Activer', style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w700)), // Texte blanc gras sur fond vert.
          ), // Fin bouton activer.
        ], // Fin actions Dialog.
      ), // Fin création Dialog.
    ); // Fin showDialog.
  } // Fin méthode d'alerte.

  void _showOfferDetail(BuildContext context, JobOffer offer) { // Affiche un ENORME "BottomSheet" (tiroir sortant du bas) couvrant presque tout l'écran avec les détails LMD/Emploi !
    showModalBottomSheet( // Outil de Bottom Sheet asynchrone natif.
      context: context, // Contexte.
      isScrollControlled: true, // IMPORTANT : Autorise la feuille à monter au delà de la moitié de l'écran (jusqu'à 95% de la hauteur !).
      backgroundColor: Colors.transparent, // Fond invisible pour gérer nous-même l'arrondi (Pill shape) en haut.
      builder: (_) => DraggableScrollableSheet( // Composant magique permettant de "tirer" la feuille vers le haut ou vers le bas avec le pouce !!
        initialChildSize: 0.85, // S'ouvre en couvrant 85% de l'écran par défaut.
        minChildSize: 0.5, // Ne peut pas être descendue plus bas que 50% sans se fermer complètement.
        maxChildSize: 0.95, // Ne peut pas recouvrir entièrement l'écran (laisse un bord noir en haut).
        builder: (_, controller) => Container( // Conteneur du DraggableSheet.
          decoration: BoxDecoration( // Look de la feuille.
            color: AppColors.cardBg(context), // S'adapte au mode nuit de l'étudiant.
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), // Arrondit les "épaules" de la Bottom Sheet.
          ), // Fin du style.
          child: ListView( // Liste déroulante INTÉRIEURE à la Bottom Sheet (Permet de scroller le très long texte de la description).
            controller: controller, // RELIE le scroll de cette ListView au moteur physique du DraggableSheet ! (Si on scroll en haut de la liste, ça ferme le tiroir ! Magique).
            padding: const EdgeInsets.all(24), // Grosses marges intérieures du document de présentation du Job.
            children: [ // Les éléments textuels et graphiques de la présentation.
              Center( // Centre l'indicateur.
                child: Container( // Le petit "tiret" gris ("Pill Handle") incitant l'utilisateur à glisser la fenêtre vers le bas !
                  width: 36, height: 4, // Court et très fin.
                  decoration: BoxDecoration( // Look de la pillule.
                    color: AppColors.mutedText(context).withValues(alpha: 0.3), // Gris foncé transparent.
                    borderRadius: BorderRadius.circular(2), // Bords parfaitement ronds.
                  ), // Fin look drag handle.
                ), // Fin Container handle.
              ), // Fin du centreur de l'indicateur tactile.
              const SizedBox(height: 20), // Écart supérieur.
              Row( // Zone d'en-tête de la fiche : Logo de la boite + Titre de l'offre !
                children: [ // En-tête.
                  Container( // Carré coloré du Logo "Stage ou Emploi".
                    padding: const EdgeInsets.all(14), // Marge protégeant l'icône interne.
                    decoration: BoxDecoration( // Style.
                      color: offer.type.color.withValues(alpha: 0.1), // Assorti au type (Vert pour Stage, Bleu Emploi).
                      borderRadius: BorderRadius.circular(16), // Arrondi de carte.
                    ), // Fin bloc couleur d'en-tête.
                    child: Icon(offer.type.icon, color: offer.type.color, size: 28), // Grosse Icône cartable ou école.
                  ), // Fin widget type visuel de job.
                  const SizedBox(width: 14), // Marge.
                  Expanded( // Autorise le texte de droite à remplir tout le reste de la ligne !
                    child: Column( // Titre et sous-titre de l'annonce d'emploi.
                      crossAxisAlignment: CrossAxisAlignment.start, // Alignement gauche pour la typo.
                      children: [ // Textes.
                        Text(offer.title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 17)), // Nom du job précis "Ingénieur Fullstack".
                        Text(offer.company, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: offer.type.color, fontWeight: FontWeight.w700)), // Entreprise de Recrutement "Microsoft".
                      ], // Fin textes.
                    ), // Fin colonne Titres.
                  ), // Fin expansion.
                ], // Fin ligne d'en-tête du tiroir LMD.
              ), // Fin Header Row !
              const SizedBox(height: 20), // Aération avec les "Pillules d'Information" !
              // Info chips // Mini mots clés de contexte rapide sur le Job/Stage.
              Wrap( // Encore le composant magique Wrap pour un saut de ligne propre si ça dépasse sur petit écran.
                spacing: 8, // Écart G/D.
                runSpacing: 8, // Écart H/B.
                children: [ // Les éléments badges.
                  _infoChip(context, Icons.location_on_rounded, offer.location, const Color(0xFF3B82F6)), // Localisation (Bleu).
                  _infoChip(context, Icons.schedule_rounded, offer.duration, const Color(0xFFF59E0B)), // Durée temporelle (Orange).
                  _infoChip(context, Icons.payments_rounded, offer.salary, const Color(0xFF10B981)), // Rémunération / TND (Vert).
                  _infoChip(context, Icons.label_rounded, offer.type.label, offer.type.color), // Catégorie contrat (Dynamique).
                ], // Fin des 4 tuiles générées.
              ), // Fin du bloc métadonnées.
              const SizedBox(height: 20), // Écart.
              Text('Description du poste', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14)), // Sous-Titre "Description".
              const SizedBox(height: 8), // Aération.
              Text(offer.description, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.mutedText(context), height: 1.6)), // Paragraphe massif "Body" contenant l'explication complète des missions de stage, très long texte, justifié avec une interligne (height) aérée de 1.6 !
              const SizedBox(height: 20), // Écart avec les Skills.
              Text('Compétences requises', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14)), // Sous-Titre "Compétences".
              const SizedBox(height: 10), // Écart.
              Wrap( // Panneau de Tag des langages ou technos demandées (Flutter, React, Java...).
                spacing: 8, runSpacing: 8, // Marges de listes Wrap.
                children: offer.skills.map((s) => Container( // Boucle transformant la liste de strings ["Java", "C#"] en Pillules graphiques (Widgets) !
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), // Marge du bouton techno.
                  decoration: BoxDecoration( // Mise en forme de la techno ISET.
                    color: offer.type.color.withValues(alpha: 0.08), // Pastel semi translucide fond.
                    borderRadius: BorderRadius.circular(20), // Très rond.
                    border: Border.all(color: offer.type.color.withValues(alpha: 0.2)), // Liseré visible.
                  ), // Fin de déco tag.
                  child: Text(s, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: offer.type.color)), // Injection du nom de la technologie !
                )).toList(), // Cast obligatoire en fin de `.map` en liste Flutter brute (`List<Widget>`).
              ), // Fin du panneau de Compétences !
              const SizedBox(height: 28), // Gros écart avec le pied de page ("Call to Action").
              ElevatedButton.icon( // ÉNORME bouton d'action principale flottant de bas de liste pour "POSTULER" à l'offre en direct !!
                style: ElevatedButton.styleFrom( // Style du bouton Flutter.
                  backgroundColor: offer.type.color, // Fond totalement rempli (sans Alpha !) de la couleur principale (Bleu ou Vert).
                  padding: const EdgeInsets.symmetric(vertical: 16), // Un bouton très haut, très facile à cliquer avec le pouce de l'étudiant.
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // Légèrement arrondi et massif.
                ), // Fin style bouton de validation LMD.
                onPressed: () { // Action "Envoyer candidature CV".
                  Navigator.pop(context); // D'abord on rabat violemment le tiroir de l'offre (le Bottom Sheet disparait) pour libérer la vision.
                  ScaffoldMessenger.of(context).showSnackBar( // Ensuite on lève un petit toast furtif positif en bas de l'écran :
                    SnackBar( // L'objet "Snackbar" natif.
                      content: Text('Candidature envoyée pour "${offer.title}"', style: GoogleFonts.plusJakartaSans()), // Texte validant l'action.
                      backgroundColor: offer.type.color, // Teinte le toast à la couleur du type d'offre !
                      behavior: SnackBarBehavior.floating, // Toast flottant "Moderne" qui ne colle pas bêtement au bord d'écran !
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // Toast arrondi aux coins.
                    ), // Fin déclaration Toast OS.
                  ); // Fin de la cascade de l'envoi de candidature.
                }, // Fin handler d'envoi.
                icon: const Icon(Icons.send_rounded, color: Colors.white), // Icône native avion en papier "Envoi".
                label: Text('Postuler maintenant', style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)), // Grosse phrase incitative ("Call To Action" final en marketing) au centre du bouton.
              ), // Fin du Button de fin de page.
              const SizedBox(height: 20), // Protection en bas du bouton contre la Swipe bar de l'OS iOS/Android.
            ], // Fin de TOUS les enfants déroulants du Draggable Sheet décrivant le métier !
          ), // Fin ScrollView ListView Magique !
        ), // Fin bloc décoré du Bottom Sheet.
      ), // Fin système de Drag Sheet complet de la vue Emploi de l'ISET !!
    ); // Fin affichage Modal complet.
  } // Clôture globale de la fonction _showOfferDetail.

  Widget _infoChip(BuildContext context, IconData icon, String label, Color color) { // Fonction privée Factory très courte pour factoriser (DRY) la création des 4 tags d'informations de l'en-tête (Localisation, Salaire...) sans polluer le code principal de pavés géants !
    return Container( // Le petit badge.
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), // Épaisseur.
      decoration: BoxDecoration( // Mise en forme.
        color: color.withValues(alpha: 0.08), // Le fameux pastel translucide de l'application Iset.
        borderRadius: BorderRadius.circular(20), // Arrondi total.
      ), // Fin style de boîte du badge LMD.
      child: Row( // Aligne une icône, puis le mot, de gauche à droite sur une seule ligne serrée.
        mainAxisSize: MainAxisSize.min, // COMPRESSE la ligne horizontale à la stricte largeur de ses enfants !! Sinon la Row prend 100% de la largeur d'écran et casse le système "Wrap" au dessus !!
        children: [ // Les éléments :
          Icon(icon, size: 13, color: color), // Icône pure, petite, et colorée.
          const SizedBox(width: 4), // Marge microscopique.
          Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: color)), // Le texte du badge de métadonnée !
        ], // Fin enfants Row badge.
      ), // Fin organisation visuelle d'un tag.
    ); // Fin bloc container du helper Tag Info !!
  } // Fin Factory.
} // Clôture stricte de l'état (State) de la Page entière "StagesEmploisPage" !

// ─── Offer Card ─────────────────────────────────────────────────────────────── // Composant Majeur Séparé : La Carte de Résultat affichée dans la liste défilante !

class _OfferCard extends StatelessWidget { // Un composant visuel pur (UI Component) totalement déconnecté de la gestion d'état, qui ne fait que lire des attributs passés via le "Constructeur" et "Peindre" (Build) le résultat. Très optimisé !
  final JobOffer offer; // Modèle complet de l'offre API pour remplir les textes.
  final Color surface; // Fond sensible au Dark Mode de l'application parente.
  final bool isSaved; // Détermine si l'icône "Signet" droite doit être Remplie ou Vide !
  final VoidCallback onSave; // L'événement (Closure/Pointeur) injecté par la liste parente pour modifier la base de données quand on tape sur le signet !
  final VoidCallback onTap; // L'événement déclenché au tapotement de la carte (Ouverture du Modal de Détails).

  const _OfferCard({ // Instanciation très stricte.
    required this.offer, // Les paramètres sont nommés et obligatoires.
    required this.surface, // Requis.
    required this.isSaved, // Requis.
    required this.onSave, // Requis.
    required this.onTap, // Requis.
  }); // Fin de déclaration constructeur constant.

  @override // Écriture UI.
  Widget build(BuildContext context) { // Exécuté 60 fois par seconde si l'on scrolle violemment la liste. Doit être extrêmement performant !!
    return GestureDetector( // Capteur tactile global.
      onTap: onTap, // Ouvre le grand "Draggable Bottom Sheet".
      child: Container( // Le conteneur charnel de la carte "Offre" ISET !
        margin: const EdgeInsets.only(bottom: 12), // Protège la carte du dessous en repoussant son ombre portée et sa bordure.
        padding: const EdgeInsets.all(16), // Aère violemment les éléments intérieurs de la carte.
        decoration: BoxDecoration( // Mise en peinture du conteneur carte emploi.
          color: surface, // Peint du thème jour/nuit.
          borderRadius: BorderRadius.circular(18), // Carte à bords lisses, moderne.
          border: Border.all(color: AppColors.borderColor(context)), // Minuscule trait fin de délimitation de la tuile.
          boxShadow: [BoxShadow(color: AppColors.shadowColor(context), blurRadius: 10, offset: const Offset(0, 4))], // Une belle projection d'ombre (Offset 4 vertical vers le sol, Rayon de floutage très élevé 10) qui donne l'impression de "Lévitation" des offres au dessus du fond gris !
        ), // Fin bloc stylisation carte.
        child: Column( // Empilement de 4 groupes d'éléments (Le header, l'Entreprise, les Skills, la Date).
          crossAxisAlignment: CrossAxisAlignment.start, // On aligne bien tous les blocs empilés sur la bordure de gauche.
          children: [ // Groupes.
            Row( // Groupe #1 : En-tête (Logo type, Badge de Type, Badge New, Titre de l'offre et Bouton Signet de fin !!).
              children: [ // Disposition horizontale.
                Container( // Le petit carré d'icône.
                  padding: const EdgeInsets.all(10), // Épaisseur.
                  decoration: BoxDecoration( // Style icône.
                    color: offer.type.color.withValues(alpha: 0.1), // Assorti au type "Stage/Emploi".
                    borderRadius: BorderRadius.circular(14), // Coins carrés lisses.
                  ), // Fin look carré icône de l'entreprise étudiante.
                  child: Icon(offer.type.icon, color: offer.type.color, size: 22), // Le picto (Valise ou Ecole).
                ), // Fin carré gauche.
                const SizedBox(width: 12), // Séparateur vertical invisible.
                Expanded( // Prend tout le milieu pour le Titre et ses Badges associés.
                  child: Column( // Sépare les Badges en haut, du Titre massif en bas !
                    crossAxisAlignment: CrossAxisAlignment.start, // Aligné gauche.
                    children: [ // Bloc titre.
                      Row( // Les badges !
                        children: [ // Badge 1 et Badge 2.
                          Container( // "Pillule" grise claire de qualification.
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), // Tout petit.
                            decoration: BoxDecoration( // Style.
                              color: offer.type.color.withValues(alpha: 0.1), // Translucide.
                              borderRadius: BorderRadius.circular(8), // Micro arrondi.
                            ), // Fin badge tag type métier.
                            child: Text(offer.type.label, style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w800, color: offer.type.color)), // Libellé tag stage/emploi.
                          ), // Fin de la pastille du type contractuel.
                          if (offer.isNew) ...[ // Déclaration conditionnelle de Liste (Spread `...[`). Injecte ce bloc seulement si c'est nouveau !!
                            const SizedBox(width: 6), // Marge du badge "Nouveau".
                            Container( // Badge d'Alerte "Chaud / Frais" Marketing !!
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), // Micro marges.
                              decoration: BoxDecoration(color: const Color(0xFFEF4444).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)), // Couleur spécifiquement sélectionnée : Un ROUGE CARMIN d'urgence et d'alerte, hyper visible ("Red 500" dans les palettes Tailwind) !
                              child: Text('NOUVEAU', style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w800, color: const Color(0xFFEF4444))), // "NOUVEAU" en capitales écrasantes.
                            ), // Fin badge NOUVEAU.
                          ], // Fin bloc conditionnel dynamique de création liste d'Alerte "Nouveauté" ISET !
                        ], // Fin de rangée de tous les tags "Méta".
                      ), // Fin des méta du Titre.
                      const SizedBox(height: 4), // Approche typographique de la baseline Titre.
                      Text(offer.title, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.mainText(context))), // Le vrai titre LMD de l'offre (Ex "Architecte Logiciel").
                    ], // Fin Colonne centripète.
                  ), // Fin widget Colonne texte de carte.
                ), // Fin remplissage du vide.
                GestureDetector( // Le Bouton "Favoris" tout à droite de la tuile !
                  onTap: onSave, // Remonte l'événement d'appui à la liste Mère parente Stateful pour enregistrer dans le Set<> l'ID du job.
                  child: AnimatedSwitcher( // Merveille Flutter : Remplace automatiquement l'icône de Signet par une autre, en jouant un fondu croisé dynamique et doux !
                    duration: const Duration(milliseconds: 250), // Un quart de seconde d'animation.
                    child: Icon( // Dessin de l'icône Signet.
                      isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, // Magie ternaire : Si enregistré, montre un Signet plein ! Sinon, un trait fin de pourtour !
                      key: ValueKey(isSaved), // Clé UNIQUE forçant Flutter à comprendre que l'icône a CHANGER d'état et DOIT être animée dans AnimatedSwitcher !
                      color: isSaved ? offer.type.color : AppColors.mutedText(context), // Magie ternaire Couleur : Vert/Bleu si validé, Gris terne sinon.
                      size: 22, // Fixe la taille de façon inébranlable.
                    ), // Fin Icon builder.
                  ), // Fin du commutateur d'état graphique.
                ), // Fin du capteur tactile discret (hitbox locale !).
              ], // Fin enfants Row d'En-tête Carte (Header).
            ), // Fin Groupe #1 Header complet !!
            const SizedBox(height: 12), // Aération Majeure inter-groupes.
            Row( // Groupe #2 : Informations géographiques et corporate (Entreprise & Ville !).
              children: [ // Alignement à gauche simple.
                Icon(Icons.business_rounded, size: 13, color: AppColors.mutedText(context)), // Picto Immeuble d'affaire (Entreprise).
                const SizedBox(width: 4), // Marge textuelle mini.
                Text(offer.company, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.mutedText(context))), // Libellé ("Sopra Steria").
                const SizedBox(width: 12), // Séparateur double largeur pour casser le lien.
                Icon(Icons.location_on_rounded, size: 13, color: AppColors.mutedText(context)), // Picto Pin carte GPS.
                const SizedBox(width: 4), // Marge.
                Expanded(child: Text(offer.location, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context)), overflow: TextOverflow.ellipsis)), // Libellé ("Tunis, Charguia 2"). Tronqué s'il est énorme !
              ], // Fin de ligne d'information 2ème niveau hiérarchie carte Emploi ISET !
            ), // Fin du groupe corporate !
            const SizedBox(height: 10), // Aération du Groupe 3.
            SizedBox( // Groupe #3 : La Bande des Tags Compétences Technos ! (Scrolable !)
              height: 26, // Contrainte TRÈS STRICTE en hauteur, indispensable car le ListView a besoin d'une limite fixe dans ce layout non restreint par Expanded !!
              child: ListView.separated( // Liste horizontale !
                scrollDirection: Axis.horizontal, // Swipe gauche-droite avec le pouce !
                itemCount: offer.skills.take(4).length, // Astuce List : "Prends au maximum les 4 premiers éléments de ce tableau, s'il n'y en a que 2, prends les 2 !". Évite un débordement moche sur la carte si l'API est verbeuse.
                separatorBuilder: (_, __) => const SizedBox(width: 6), // Petit espace généré nativement entre deux tags !
                itemBuilder: (ctx, i) { // Factory de Tag !
                  final skill = offer.skills[i]; // On sort la string LMD.
                  return Container( // Enveloppe physique visuelle du mot de techno.
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), // Aéré.
                    decoration: BoxDecoration( // Mise en style tag compétence étudiant.
                      color: offer.type.color.withValues(alpha: 0.07), // Même code que le thème global.
                      borderRadius: BorderRadius.circular(20), // Forme ovale type "Pill".
                    ), // Fin bloc customisation couleur tag.
                    child: Text(skill, style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w700, color: offer.type.color)), // Nom de techno ("React Native").
                  ); // Renvoi de ce composant Tag UI pur et autonome !
                }, // Fin Factory boucle de liste.
              ), // Fin Liste Compétence de carte.
            ), // Fin Conteneur forcé en Hauteur.
            const SizedBox(height: 10), // Dernier saut de ligne avec le Pied de la Tuile.
            Row( // Groupe #4 (Footer) : Données Meta temporelles & Financières en bordure basse !
              children: [ // Alignement latéral total.
                Icon(Icons.access_time_rounded, size: 12, color: AppColors.mutedText(context)), // Horloge grise temporelle.
                const SizedBox(width: 4), // Marge micro LMD.
                Text(offer.posted, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.mutedText(context))), // Délai calculé (ex "Il y a 3 jours").
                const Spacer(), // Puissant widget invisible repoussant tout le reste du tableau le plus loin possible sur le mur de droite !! (Créant le vide central typique de ces pieds de page design).
                if (offer.salary.isNotEmpty) // Si et SEULEMENT SI le salaire est renseigné par l'API RH, on ajoute le bloc de prix (Sinon la condition n'injecte rien, la carte est belle !)
                  Text(offer.salary, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF10B981))), // Mention salaire coloré "Vert Billet Monnaie" positif !
              ], // Fin enfants Footer de l'offre LMD universitaire IsetSisi.
            ), // Fin de la disposition horizontale de bas de carte d'offre d'embauche !
          ], // Clôture absolue de la liste des 4 sous-parties empilées constituant la tuile (Column).
        ), // Fin disposition Coloniale de la carte de base de l'étudiant.
      ), // Fin container stylisé Tuile LMD.
    ); // Fin de zone tactile cliquable pour ouverture Modale sur Page IsetSisi !!
  } // Fin méthode `build` optimisée de Composant d'Offre pur.
} // Clôture du fichier ! La documentation de `stages_emplois_page.dart` est Achevée !!!
