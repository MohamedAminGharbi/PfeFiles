import 'package:flutter/material.dart'; // Implémentation du système graphique Material Design de Flutter.
import 'package:google_fonts/google_fonts.dart'; // Intégration simple des typographies premium Google.
import 'package:intl/intl.dart'; // Outil puissant pour le formatage multilingue des dates.
import '../../../core/theme/app_colors.dart'; // Variables de couleurs partagées pour le mode sombre/clair.
import '../../../core/services/api_service.dart'; // Interface de communication pour recevoir la donnée JSON du calendrier.
import 'dart:math' as math; // Fonctions mathématiques pour d'éventuels positionnements ou tracés (si requis par les composants).

// ─── Data Models ───────────────────────────────────────────────────────────── // Structures modélisant les données des examens (Agenda).

enum ExamStatus { scheduled, today, passed, cancelled } // Énumération des quatre états temporels d'un examen ISET.

extension ExamStatusUI on ExamStatus { // Extension rajoutant des propriétés visuelles à un Enum classique.
  Color get color { // Retourne une couleur thématique.
    switch (this) { // Détection de la valeur de l'état.
      case ExamStatus.scheduled: return const Color(0xFF3B82F6); // Bleu standard pour un partiel planifié dans le futur.
      case ExamStatus.today: return const Color(0xFF10B981); // Vert énergique pour signifier que le jour-J est aujourd'hui (Attention).
      case ExamStatus.passed: return const Color(0xFF64748B); // Gris neutre (Slate) pour un partiel d'archives.
      case ExamStatus.cancelled: return const Color(0xFFEF4444); // Rouge vif pour alerter d'une annulation pure.
    } // Fin d'affectation couleurs.
  } // Fin getter.

  String get label { // Retourne le libellé français textuel de l'état.
    switch (this) { // Selon l'état.
      case ExamStatus.scheduled: return 'Planifié'; // Mot "Planifié" pour l'UI.
      case ExamStatus.today: return 'Aujourd\'hui'; // Mot d'urgence journalière "Aujourd'hui".
      case ExamStatus.passed: return 'Passé'; // "Passé" pour les archives.
      case ExamStatus.cancelled: return 'Annulé'; // Terme d'alerte.
    } // Fin association.
  } // Fin fonction.

  IconData get icon { // Retourne un logotype sémantique.
    switch (this) { // Condition Enum.
      case ExamStatus.scheduled: return Icons.event_rounded; // Icône classique de petit calendrier planifié.
      case ExamStatus.today: return Icons.today_rounded; // Icône calendaire étoilée (important).
      case ExamStatus.passed: return Icons.check_circle_outline_rounded; // Coche ronde pour valider que c'est derrière nous.
      case ExamStatus.cancelled: return Icons.cancel_outlined; // Croix d'effacement.
    } // Fin choix d'icône.
  } // Fin gestion graphique.
} // Clôture d'extension.

class ExamEntry { // Classe métier représentant un événement "Partiel" ou "Devoir Surveillé".
  final int id; // ID unique du serveur ou base SQL.
  final String subject; // Nom exhaustif (Ex: Architecture des ordinateurs).
  final String code; // Code unique pédagogique du module.
  final String date; // Chaîne formatée de la date à afficher.
  final String time; // Heure stricte (Ex: "08:30").
  final String room; // Localisation de la salle (Ex: Amphi C).
  final String duration; // Temps de composition imparti (Ex: 1.5h).
  final ExamStatus status; // Le statut pré-calculé selon la date du jour.
  final String responsible; // Le professeur qui distribue et surveille.
  final Color color; // Raccourci vers la couleur d'état.
  final int dayOfMonth; // Récupération brute du numéro du jour pour le calendrier miniature.
  final int month; // Récupération brute du numéro du mois courant pour le tri global.

  const ExamEntry({ // Signature complète.
    required this.id, // Id requis.
    required this.subject, // Sujet requis.
    required this.code, // Code de cours requis.
    required this.date, // Date traduite en string.
    required this.time, // Heure limite passée.
    required this.room, // Salle attribuée.
    required this.duration, // Durée obligatoire.
    required this.status, // Statut affecté.
    required this.responsible, // Auteur prof de l'examen.
    required this.color, // Teinte raccord au statut.
    required this.dayOfMonth, // Utile pour UI (Mini widget calendrier en haut de page).
    required this.month, // Utile pour les tris chronologiques des pages d'accueil.
  }); // Fin de constructeur classique constant.

  factory ExamEntry.fromJson(Map<String, dynamic> json) { // L'usine asynchrone qui convertit la charge serveur (Map) en objet fort typé.
    DateTime? dt; // Variable temporelle pure.
    int day = 1; // Fallback mathématique (Jour 1).
    int mon = 1; // Fallback (Janvier).
    String formattedDate = ''; // Variable locale de traduction.

    if (json['exam_date'] != null) { // Si l'API renvoie bien le jour au format TimeStamp ISO.
      dt = DateTime.parse(json['exam_date']); // Le moteur de Dart lit la chaîne et instancie un Vrai DateTime.
      day = dt.day; // On isole la variable de date au format int (1 à 31).
      mon = dt.month; // On extrait le mois (1 à 12).
      formattedDate = DateFormat('dd MMM yyyy', 'fr_FR').format(dt); // L'outil Intl de google convertit (ex: "18 Avril 2026").
    } // Fin parsing direct date.

    ExamStatus s = ExamStatus.scheduled; // Par défaut et sécurité on présume l'examen comme futur "Planifié".
    if (dt != null) { // Si la date a bien été ingérée correctement.
      final now = DateTime.now(); // Date milliseconde en direct de la montre du téléphone.
      final today = DateTime(now.year, now.month, now.day); // Normalise à 00h00 la date d'aujourd'hui pour ne comparer que les jours nets (efface les heures).
      final examDate = DateTime(dt.year, dt.month, dt.day); // Nettoie aussi l'heure d'examen pour comparer de Jour A à Jour B et non à la seconde.

      if (examDate.isBefore(today)) { // S'il s'est passé hier ou plus vieux dans le passé...
        s = ExamStatus.passed; // On qualifie cet événement de "Passé".
      } else if (examDate.isAtSameMomentAs(today)) { // Si les dates nettoyées se percutent !
        s = ExamStatus.today; // Urgence ! C'est le grand jour.
      } else { // S'il reste le lendemain ou le reste de l'année.
        s = ExamStatus.scheduled; // Il reste en statut d'attente (classique).
      } // Fin des comparatifs temporels de base relative.
    } // Fin logique calendrier.

    return ExamEntry( // Reconstruit l'objet parfait avec ces infos brutes et déduites.
      id: json['id'], // Index.
      subject: json['subject'] ?? '', // Défense de valeur par défaut du sujet.
      code: json['code'] ?? '', // Défense code.
      date: formattedDate, // Date FR.
      time: json['exam_time']?.substring(0, 5) ?? '', // Le substring coupe à 5 caractères pour éviter les secondes (ex: passe "08:30:00" en "08:30" lisible).
      room: json['room'] ?? '', // Défense de salle.
      duration: json['duration'] ?? '', // Défense des minutes allouées.
      status: s, // Status pré-calculé (Aujourd'hui, Passé...).
      responsible: json['responsible'] ?? '', // Encadrant professeur.
      color: s.color, // Hérite la couleur découlant du statut ci-dessus.
      dayOfMonth: day, // Le paramètre int utile (1 à 31).
      month: mon, // Mois int.
    ); // Fin usinage usine.
  } // Fin factory.
} // Fin complète d'objet.

// ─── Main Page ──────────────────────────────────────────────────────────────── // Espace composant de la classe d'affichage UI (L'écran du calendrier).

/// Full interactive Exam Calendar page with mini calendar, status tabs and detail cards. // Description de composant.
class CalendrierExamenPage extends StatefulWidget { // Déclaration formelle du StatefulWidget d'interface de calendrier.
  const CalendrierExamenPage({super.key}); // ID parent de l'arbre.

  @override // Remplace la base.
  State<CalendrierExamenPage> createState() => _CalendrierExamenPageState(); // Enregistrement dans la mémoire RAM dynamique du téléphone.
} // Fin abstraction.

class _CalendrierExamenPageState extends State<CalendrierExamenPage> // Code principal dynamique en action sur l'écran.
    with SingleTickerProviderStateMixin { // Autorise la gestion de listes à onglets et animations d'expansion d'arbre via un "Ticker" système pour ne pas saccader le scroll.
  late TabController _tabController; // Le moteur d'états qui retiendra et naviguera l'index des onglets (Tous, A Venir, Passé).
  int? _selectedDay; // Stocke un jour particulier cliqué sur la grille visuelle (peut être "null" si aucun filtre actif "Toute l'année").
  bool _showCalendar = true; // État d'UI retenant si le widget visuel complexe "La grille de mois" en haut est masqué par appui sur l'icône de l'appbar pour gagner de la place, ou non.

  List<ExamEntry> _exams = []; // Liste originelle, non filtrée.
  bool _isLoading = true; // Spinners d'attente d'infos externes.

  // Days that have exams // Recherche rapide
  Set<int> get _examDays => _exams.map((e) => e.dayOfMonth).toSet(); // Crée une collection mathématique unique (un set dédoublé) des numéros de jours qui contiennent minimum un partiel afin de peindre des petits points bleus sur la grille mensuelle (Heatmap).

  List<ExamEntry> get _selectedDayExams => _selectedDay == null // Calcule les examens si l'utilisateur a appuyé spécifiquement sur le 15, par exemple.
      ? [] // Si null, la sélection par jour est inactive (retourne rien, ne s'affiche pas).
      : _exams.where((e) => e.dayOfMonth == _selectedDay).toList(); // Sinon, extrait drastiquement la liste complète en ne conservant que les examens s'étant déroulés sur le fameux chiffre exact du "_selectedDay".

  List<ExamEntry> get _tabExams { // Grand filtre maître régissant toute la liste déroulante centrale (filtre final en cascade).
    switch (_tabController.index) { // Suit activement l'indicateur d'onglet pressé (0=Tous, 1=A Venir, 2=Archives).
      case 0: return _exams; // Onglet 0: On envoie l'intégralité du dump JSON.
      case 1: return _exams.where((e) => e.status == ExamStatus.scheduled || e.status == ExamStatus.today).toList(); // Onglet 1 : Seuls les partiels futuristiques ou pour aujourd'hui passent la douane !
      case 2: return _exams.where((e) => e.status == ExamStatus.passed).toList(); // Onglet 2 : N'envoie à l'écran que les trucs du passé sans valeur d'agenda immédiate.
      default: return _exams; // Sécurité de secours.
    } // Fin filtrage onglets tab bar.
  } // Fin méthode d'injection dans l'UI.

  @override // Cycle initial.
  void initState() { // Avant même d'apparaître pour la 1ère frame.
    super.initState(); // Montage mémoire.
    _tabController = TabController(length: 3, vsync: this)..addListener(() => setState(() {})); // Crée le cerveau de 3 onglets sur cette page, en forçant une redéssin d'écran global avec (setState) à l'instant où un onglet bouge !
    _loadData(); // Démarre le pompage de datas dans un fil séparé pour ne pas figer l'animation du widget.
  } // Fin init parent.

  Future<void> _loadData() async { // Implémentation du fetch API.
    final data = await ApiService.getExams(); // Pause le fil jusqu'à réception de la route getExams().
    setState(() { // Mets en état final la vue une fois l'info rentrée.
      _exams = data.map((j) => ExamEntry.fromJson(j)).toList(); // Moule le code JSON en objets complexes de Dart (Type ExamEntry) que l'UI comprend.
      if (_exams.isNotEmpty) { // Si au moins un examen est programmé pour ce cursus.
        // Find the next upcoming exam day or closest to today // Autoselect la petite case du mini-calendrier pour une UX optimale (pointe l'attention sur l'urgence).
        final today = DateTime.now(); // Récupère le pointeur temps actuel.
        final upcoming = _exams.where((e) => e.month >= today.month).toList(); // Ne garde en mémoire de scanne que les éléments pertinents pour ou au-delà du mois de l'année actuelle.
        if (upcoming.isNotEmpty) { // S'il reste du pain sur la planche.
          upcoming.sort((a,b) => a.dayOfMonth.compareTo(b.dayOfMonth)); // On les ordonne chronologiquement pour forcer le prochain sur l'axe X (Date très proche).
          _selectedDay = upcoming.first.dayOfMonth; // Assigne en état "sélectionné d'office" le numéro du jour du tout prochain partiel (S'affiche en bleu rempli !).
        } else { // Si c'est le passé complet de l'année...
          _selectedDay = _exams.first.dayOfMonth; // Fallback, on séléctionne le premier du tableau par défaut pour ne pas "crasher" le sélecteur bleu !
        } // Fin if prochain.
      } // Fin des examens non vides.
      _isLoading = false; // Tout est calculé, fin de la roue de la patience.
    }); // Fin d'actualisation de l'arbre graphique !
  } // Fin loader complet API+UX.

  @override // Fin de vie de page.
  void dispose() { // L'utilisateur appuie sur Précédent.
    _tabController.dispose(); // Détruit ce watcher d'onglet pour ne pas qu'il fasse des fuites RAM d'écoute (Memory leaks).
    super.dispose(); // Détruit le composant propre en arrière plan.
  } // Nettoyage de printemps.

  @override // Arbre physique visuel final.
  Widget build(BuildContext context) { // Début constitution architecture de l'écran "Le Calendrier".
    if (_isLoading) { // Affichage initial du bloc de sécurité.
      return Scaffold( // Page simple.
        appBar: AppBar(title: const Text('Calendrier des Examens')), // En-tête neutre.
        body: const Center(child: CircularProgressIndicator()), // Spinner en cours de chargement data.
      ); // Fin Scaffold.
    } // Fin if bloquant async.

    final isDark = Theme.of(context).brightness == Brightness.dark; // Variable scrutatrice si la config user iOS/Andro est nocturne.
    final surface = isDark ? AppColors.darkCard : Colors.white; // Attribut la couleur d'une "Carte matérialiste".
    final bg = isDark ? AppColors.darkBg : AppColors.slateBg; // Attribut la couleur du vide inter-cartes.
    const accent = Colors.blueGrey; // Couleur secondaire "Business" qui contraste bien pour les boutons UI d'onglets neutres (les couleurs sont déjà prises par le statut !).

    final upcoming = _exams.where((e) => e.status == ExamStatus.scheduled).length; // Compte la taille (length) du total restant d'agendas futurs (le compteur du haut bleu).
    final todayExam = _exams.where((e) => e.status == ExamStatus.today).length; // Idem mais pour juste le chiffre rouge ou vert de l'urgence d'Aujourd'hui.
    final passed = _exams.where((e) => e.status == ExamStatus.passed).length; // Idem mais calcule les vieux examens stockés.

    return Scaffold( // Composition de la frame officielle avec datas disponibles.
      backgroundColor: bg, // Pose le papier peint derrière le conteneur.
      appBar: AppBar( // Dessine le bandeau fixe sommital.
        backgroundColor: surface, // Assorti au bloc de compteur pour ne faire "qu'une grosse case".
        elevation: 0, // Coupe le tracé fin ou l'ombre entre l'AppBar et le premier widget.
        leading: IconButton( // Retour natif.
          icon: const Icon(Icons.arrow_back_ios_new_rounded), // Le chevron classique.
          onPressed: () => Navigator.pop(context), // S'empile et dépile la navigation.
        ), // Fin flèche.
        title: Text('Calendrier des Examens', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 18)), // Forme textuelle avec très forte épaisseur (800) et lisible.
        actions: [ // Outils annexes à droite.
          IconButton( // Widget pressable du bouton Toggle de grille mensuelle.
            icon: Icon(_showCalendar ? Icons.view_list_rounded : Icons.calendar_month_rounded, color: accent), // Transition logique : Si le calendrier est déjà à l'écran, propose une icône de Liste simple "view_list". Sinon propose le retour au "calendar_month" s'il est refermé.
            onPressed: () => setState(() => _showCalendar = !_showCalendar), // Au clic de cet œil, ça inverse le booléen vrai/faux pour déployer/cacher le fameux agenda quadrillé et gagne de l'espace écran pour la simple liste en bas.
          ), // Fin bouton "œil magique".
        ], // Fin actions.
      ), // Fin section d'AppBar config.
      body: Column( // Divise toute la surface restante de la page en pile de briques s'entassant du haut vers le bas.
        children: [ // La liste des briques successives (Stats, Mini-calendrier, Onglets, Liste scrollable).
          // ── Stats strip ── // La petite barre très condensée chiffrée (ex : Aujourd'hui 0, À venir 4, Passés 12).
          Container( // Bandeau coloré unique.
            color: surface, // Continuation fictive de l'AppBar en blanc/GrisSombre.
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), // Padding protégeant du bord. Un peu plus épais (16) en bas.
            child: Row( // Les met les uns à côté des autres horizontalement.
              children: [ // Les trois enfants compteurs.
                _statPill(context, 'Aujourd\'hui', '$todayExam', const Color(0xFF10B981)), // Exécute _statPill qui renvoie un bloc. Injecte du Vert (Emeraude).
                const SizedBox(width: 10), // Évite le collage.
                _statPill(context, 'À venir', '$upcoming', const Color(0xFF3B82F6)), // Exécute _statPill en mode "Futur" avec sa quantité, et un beau bleu.
                const SizedBox(width: 10), // Évite le collage.
                _statPill(context, 'Passés', '$passed', const Color(0xFF64748B)), // Exécute _statPill pour les archives passées, en gris neutre ardoise.
              ], // Fin enfants Row stats.
            ), // Fin layout ligne compteurs.
          ), // Fin du widget de stats "Strip".

          // ── Mini Calendar ── // Un bijou d'UI ! Un mini composant "Grille" géré en interne avec animation escamotable.
          AnimatedCrossFade( // Composant qui anime un fondu en croix et un changement de hauteur automatique entre le "Rien" et le "Grillage" selon l'état booléen du bouton de l'appBar !
            duration: const Duration(milliseconds: 350), // Une longue et douce durée de déroulage fluide (0.35s).
            crossFadeState: _showCalendar ? CrossFadeState.showFirst : CrossFadeState.showSecond, // L'État : Affiche "firstChild" (le vrai calendrier complexe) ou "secondChild" (le néant transparent invisible).
            firstChild: _buildMiniCalendar(context, surface), // La fonction qui accouche de toute la complexité du widget Calendrier ISET pour ce mois-ci.
            secondChild: const SizedBox.shrink(), // Un objet "Shrink" a la caractéristique unique en Flutter de se rétracter à une hauteur/largeur absolues de Zéro (0px).
          ), // Fin CrossFade magique !

          // ── Tabs ── // Ruban d'onglets pour passer de l'onglet complet aux filtrages de périodes.
          Container( // Un socle qui donne un fond propre aux boutons cliquables.
            color: surface, // Blanc ou gris foncé (Theme Surface).
            child: TabBar( // Composant interactif officiel standard à surbrillance.
              controller: _tabController, // Relié à l'esprit "_tabController" que l'on a initialisé tout en haut du programme (pour surveiller l'index 0, 1, 2 cliqué).
              labelColor: accent, // Couleur du texte de l'onglet actif.
              unselectedLabelColor: AppColors.mutedText(context), // Texte secondaire inactif (grisé).
              indicatorColor: accent, // Le petit trait fin coloré qui souligne le mot actif en se glissant sous lui ("accent").
              labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13), // Typo onglet cliqué (plus gras).
              unselectedLabelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 13), // Typo de l'onglet non cliqué (un peu plus fin).
              tabs: const [ // Les étiquettes figées pour éviter un "re-render" coûteux.
                Tab(text: 'Tous'), // Option 0.
                Tab(text: 'À venir'), // Option 1.
                Tab(text: 'Passés'), // Option 2.
              ], // Fin liste.
            ), // Fin du TabBar natif ISET.
          ), // Fin du socle coloré de la TabBar.

          // ── Exam List ── // Le corps principal de la page, remplissant l'espace infini et permettant le scroll infini des résultats d'agenda en fonction des filtres sélectionnés partout au-dessus.
          Expanded( // Ce mot-clé force la liste qui vient en dessous à s'allonger un maximum jusqu'en bas, prenant 100% de l'espace vacant que les stats/calendrier/onglets ont laissé sans créer de dépassement ("RenderFlex").
            child: _tabExams.isEmpty // Si l'un des filtres au-dessus provoque un tableau final totalement vide de contenu (ex: Pas de futurs examens !).
              ? _buildEmptyState(context) // Alors, appelle et monte le composant du message d'encouragement "Tout est OK pour ce mois !".
              : ListView.builder( // Sinon, génère une liste hyper optimisée : Les "Cartes" ne seront dessinées par la mémoire de l'application QUE lorsqu'elles rentrent effectivement dans l'écran ! Si y'a 1000 examens, seuls 5 ou 6 sont physiquement sur l'écran en bas.
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 80), // Crée des gouttières confortables pour les ombres et un trou massif de 80px en bas pour l'interface de navigation d'Android/iOS.
                  itemCount: _tabExams.length, // Renseigne au ListView le total d'objets attendu pour lui permettre de calculer la taille théorique de sa "scroll-barre" native droite !
                  itemBuilder: (ctx, i) { // Une boucle tournante avec son curseur "i".
                    final exam = _tabExams[i]; // Trouve l'objet unique d'Index "i".
                    return _ExamCard( // Renvoie la tuile personnalisée pour lui !
                      exam: exam, // L'injection de la variable Json parsée en objet entier.
                      surface: surface, // Assorti (White/Dark).
                      isSelectedDay: _selectedDay == exam.dayOfMonth, // Booléen : Cette carte précise possède-t-elle la même date exacte que la case bleue du widget calendrier du dessus cliquée par l'étudiant à cet instant précis ? Si oui (Vrai) sa bordure propre à la carte s'allumera !
                      onTap: () => _showExamDetail(context, exam), // Transmet le pointeur fonctionnel d'action : ouvre le grand tiroir du bas pour lire les conseils liés à ce partiel-là uniquement.
                    ); // Fin d'envoi.
                  }, // Fin du paramètre d'usine itembuilder optimisé.
                ), // Fin construction de la liste sans fin d'agenda de partiels !
          ), // Fin expansion d'occupation.
        ], // Fin enfants colonnaires globaux composant le gabarit CalendarView de l'app.
      ), // Fin section verticale principale sous l'AppBar d'IsetSisi !
    ); // Retour complet Scaffold vers Router de Flutter de l'ISet.
  } // Fin procédure de Render Graphic Scaffold.

  Widget _statPill(BuildContext context, String label, String value, Color color) { // Petite usine créant un cadre informatif unique.
    return Expanded( // Se sépare à parts égales à côté des copains (3 widgets de stats prennent 33% chacun de flex).
      child: Container( // Le socle.
        padding: const EdgeInsets.symmetric(vertical: 10), // Pousse les textes du bord pour créer de la masse visuelle de pilule.
        decoration: BoxDecoration( // Mise en forme de widget compteurs.
          color: color.withValues(alpha: 0.08), // Le fond n'est qu'à 8% d'opacité de la couleur parente ! (Ex: Vert émeraude -> Très très vert d'eau pâle).
          borderRadius: BorderRadius.circular(12), // Angles de carré arrondis.
          border: Border.all(color: color.withValues(alpha: 0.15)), // Bordure légèrement plus soutenue (15%) pour contraster l'aspect "bouton".
        ), // Fin custom.
        child: Column( // Les 2 données centrales.
          children: [ // Haut et Bas.
            Text(value, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900, fontSize: 22, color: color)), // Le grand chiffre pur (Ex: "12") en ultra fort (w900).
            Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.mutedText(context))), // Le titre d'info subtil sous le chiffre (Ex: "Aujourd'hui").
          ], // Fin textes de widget stat.
        ), // Fin agencement du cadre stat.
      ), // Fin design widget de compteur.
    ); // Fin et retour flex widget stat_pill !
  } // Clôture helper stats.

  Widget _buildMiniCalendar(BuildContext context, Color surface) { // Sous-générateur du bloc complet complexe du petit calendrier à points interactif.
    final daysInMonth = 30; // April // Valeur fictive (Mock) du nombre total de jours du mois en cours pour l'exemple (Avril=30).
    final firstWeekday = 3; // April 1, 2026 = Wednesday (0=Mon) // Algorithme d'alignement pour créer le trou du début de la matrice : le mois démarre un mercredi (Indice 3 : L,M,M).

    return Container( // Le conteneur du calendrier.
      color: surface, // Prolonge le blanc de l'appbar pour l'intégration continue en mode plat.
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14), // Protège le grillage (16 gauche droite) des bords de l'écran avec une marge de respiration (14) en-dessous.
      child: Column( // Construction empilée du header mois et grille de chiffres.
        children: [ // Textes, Semaine, et Matrice.
          Row( // Une barre de navigation purement décorative mois (En-tête).
            mainAxisAlignment: MainAxisAlignment.center, // Centrage visuel parfait "Gauche - MOIS - Droite".
            children: [ // Chevrons et texte d'en-tête de mois.
              const Icon(Icons.chevron_left_rounded, size: 20), // Mini flèche directionnelle inactive de l'UI précédente.
              const SizedBox(width: 8), // Aération latérale.
              Text('Avril 2026', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14)), // Titre absolu simulé du mois ISET PFE.
              const SizedBox(width: 8), // Aération opposée.
              const Icon(Icons.chevron_right_rounded, size: 20), // Bouton fléché droit inactif vers l'avenir.
            ], // Fin d'en-tête de mois.
          ), // Fin du row contrôleur.
          const SizedBox(height: 10), // Éloignement par rapport à la grille.
          // Day headers // Une seconde ligne qui contient simplement la typographie abrégée L,M,M,J,V,S,D.
          Row( // Range complet.
            children: ['L', 'M', 'M', 'J', 'V', 'S', 'D'].map((d) => Expanded( // Parcourt le tableau français des sept initiales et attribue une portion équivalente parfaite (Expanded=1/7ème).
              child: Text(d, textAlign: TextAlign.center, // Imprime le petit caractère centré absolu pour s'aligner sur la matrice en dessous.
                style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.mutedText(context))), // Choix du style très subtil en gris (ex. "L" ou "J").
            )).toList(), // Fin de création du tableau mappé pour les enfants Flutter Row.
          ), // Fin barre jour header de tableur.
          const SizedBox(height: 6), // Écart léger entre L,M,M... et la ligne des premiers chiffres (1,2,3).
          // Day cells // La zone "GameBoard", le grillage dense de cellules d'horloge.
          GridView.builder( // Utilisation du puissant générateur de Grille Flutter (très efficace en perf).
            shrinkWrap: true, // Autorise ce widget (normalement infini et plein-écran) à calculer exactement la hauteur dont il a besoin (5 ou 6 lignes X sa taille).
            physics: const NeverScrollableScrollPhysics(), // Retire le comportement de "Scroll / rebond" car la page (parent) scroll déjà ! Évite les conflits de pouces capricieux UX.
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 1.2), // Architecture : Force 7 colonnes strictes. Un aspect Ratio de 1.2 rend la cellule un peu plus rectangulaire-horizontale qu'un carré !
            itemCount: daysInMonth + firstWeekday, // Boucle de calcul : S'arrête logiquement quand on a rempli les "jours morts de décalage" + "les jours du mois utiles". (ex: 3 + 30 = 33 tuiles d'index générées).
            itemBuilder: (ctx, i) { // Cerveau : On demande à Flutter de repeindre la cellule n° 'i' (de 0 à 32).
              if (i < firstWeekday) return const SizedBox.shrink(); // Truc simple : Si on est sur Lundi, Mardi (i=0, i=1), on génère des trous vides qui repoussent l'index !
              final day = i - firstWeekday + 1; // Calcul inverse : Récupère le vrai numéro de calendrier. Ex: Index 3 - FirstWeek 3 = 0. +1 = Le 1er Avril démarre bien la case Mercredi (Indice 3) !
              final hasExam = _examDays.contains(day); // Scanne frénétiquement le 'Set' mis en cache pour voir si le partiel tombe ce "day" exact de la boucle !
              final isSelected = _selectedDay == day; // Valide si c'est la case actuellement choisie par le pouce pour peindre le focus plein bleu.
              final isToday = day == 14; // Factice : Pour l'UX, on feint que la date actuelle OS est le 14 pour afficher un petit effet coloré de Jour J !

              return GestureDetector( // Rends cette petite case tapotable !
                onTap: hasExam ? () => setState(() => _selectedDay = isSelected ? null : day) : null, // Ne s'active que s'il Y A un exam ce jour "hasExam". Si on clique sur un jour bleu actif "isSelected", ça éteint "null", sinon ça allume au jour "day". Les cases sans partiel "null" sont inactives.
                child: Container( // La tuile calendrier de ce chiffre.
                  margin: const EdgeInsets.all(2), // Donne une petite séparation pour que la ligne bleue sélecte ne touche jamais la bordure de la voisine.
                  decoration: BoxDecoration( // Encapsule de design.
                    color: isSelected // L'intelligence colorimétrique en ternaire profond :
                        ? const Color(0xFF3B82F6) // 1er test : Est-ce le focus cliqué ? OUI -> Bleu total pur !
                        : isToday // SINON : Est-ce le jour d'aujourd'hui (14) ?
                            ? const Color(0xFF3B82F6).withValues(alpha: 0.1) // OUI -> Bleu pâle de positionnement contextuel naturel "Aujourd'hui".
                            : Colors.transparent, // SINON RIEN -> Fond inexistant, se fond avec la blancheur du parent.
                    borderRadius: BorderRadius.circular(8), // Bords doux "Boxy" de 8 pour un rendu moderne (pas de cercles classiques austères de calendrier iPhone).
                  ), // Fin du style cellule conditionnel.
                  child: Stack( // Utilisation du composant de calques pour permettre le chevauchement du Chiffre ET du point de notification sur le même point central XYZ.
                    alignment: Alignment.center, // Centrage absolu par gravité des éléments internes (le nombre !).
                    children: [ // Les couches.
                      Text( // La couche 0 : Le Numéro (ex: 24).
                        '$day', // L'insertion de l'entier.
                        style: GoogleFonts.plusJakartaSans( // Typo Iset.
                          fontSize: 12, // Dimension proportionnée 12px.
                          fontWeight: hasExam || isSelected ? FontWeight.w800 : FontWeight.w500, // UX : Si c'est un jour sélectionné ou qu'il y a juste un partiel en attente, le chiffre s'épaissit fortement (800). S'il est vide, il reste neutre (500).
                          color: isSelected // Le changement de peinture du texte via ternaire.
                              ? Colors.white // Test sélectionné ? OUI -> Contraste ultime texte blanc sur tuile bleue pure.
                              : hasExam ? const Color(0xFF3B82F6) : AppColors.mainText(context), // SINON: Ya-t-il un partiel ? OUI -> Lettre bleue "Link" sur blanc ! NON-> Lettre gris foncée banale d'un jeudi quelconque.
                        ), // Fin stylisation typographique pointue.
                      ), // Fin composant textuel de nombre date.
                      if (hasExam && !isSelected) // Règle métier : Ajoute un petit grain sous le chiffre UNIQUEMENT si ya un partiel, ET qu'on ne l'a pas déjà cliqué en bleu ! (Car le bleu recouvre déjà le point "Dot", inutile de le peindre bleu-sur-bleu).
                        Positioned( // Fonction de placement libre comme "Absolute" en CSS.
                          bottom: 2, // Pousse de 2px du plancher bas.
                          child: Container( // Le petit dot indicateur !
                            width: 4, height: 4, // 4 pixels de large = Micro-point esthétique.
                            decoration: const BoxDecoration( // Sa forme.
                              color: Color(0xFF3B82F6), // Teint dans l'exact même bleu de système partiel.
                              shape: BoxShape.circle, // Dessiné en bille parfaite géométrique.
                            ), // Fin déco dot.
                          ), // Fin composant dot d'alerte partiel.
                        ), // Fin positionnement du Dot.
                    ], // Fin des calques (Number / Dot).
                  ), // Fin Empilement des couches Stack de Tuile individuelle.
                ), // Fin enveloppe conteneur de jour interactif.
              ); // Fin retour du widget unitaire.
            }, // Fin algorithme builder.
          ), // Fin grille complexe mensuelle.

          // Day preview if selected // Le petit widget additionnel qui s'insère dynamiquement si on clique sur un jour dans la grille : "L'info bulle de sélection date".
          if (_selectedDay != null && _selectedDayExams.isNotEmpty) // Affiche uniquement si la variable d'UI day a reçu un entier existant ET que l'assistant d'extraction trouve au moins une correspondance d'objet d'examens (sécurité absolue array range).
            Container( // Un rectangle horizontal d'information et d'invitation à slider la page !
              margin: const EdgeInsets.only(top: 10), // Décale de la fin de la grille de matrice.
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), // De quoi aérer le texte explicatif.
              decoration: BoxDecoration( // Mise en forme de bannière mini.
                color: const Color(0xFF3B82F6).withValues(alpha: 0.07), // Fond bleu quasi-cristallin ultra clair (0.07 !).
                borderRadius: BorderRadius.circular(12), // Cadre un peu rond 12.
              ), // Fin déco bar.
              child: Row( // Aligne le picto d'aide, le texte, et le bouton X de fermeture.
                children: [ // Layout linéaire.
                  const Icon(Icons.event_note_rounded, color: Color(0xFF3B82F6), size: 18), // La micro icône de check d'événement.
                  const SizedBox(width: 8), // Aération 8px.
                  Text( // Le texte résumé "Magique".
                    '${_selectedDayExams.length} examen${_selectedDayExams.length > 1 ? 's' : ''} le $_selectedDay Avr', // Chaîne interprétée (String Interpolation) : Compte le nombre de résultats sur la date du Set et conjugue "s" de pluriel intelligemment !!
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF3B82F6)), // Imprime le tout en petit 12 mais très gras pour rassurer (bleu link).
                  ), // Fin text magique.
                  const Spacer(), // Le ressort invisible ! Pousse violemment le widget suivant tout à droite du conteneur en avalant le reste du ruban d'espace de l'écran.
                  GestureDetector( // Le bouton tactile pour désélectionner la vue ! (La petite croix).
                    onTap: () => setState(() => _selectedDay = null), // La fonction destructrice qui remet à Null et qui, par répercussion de l'arbre (SetState), cachera la barre et enlèvera le bleu de la grille (Refresh UI).
                    child: const Icon(Icons.close_rounded, size: 16, color: Color(0xFF3B82F6)), // Icône Croix fine et élégante X.
                  ), // Fin clic croix.
                ], // Fin ligne d'outil info.
              ), // Fin row.
            ), // Fin de la mini bannière info bulle Date Focus.
        ], // Fin enfants colonnes complets du bloc 'Header/Calendrier'.
      ), // Fin colonne structurelle.
    ); // Fin retour widget mini-calendrier complet avec state.
  } // Fin méga-composant extractible.

  Widget _buildEmptyState(BuildContext context) { // Simple générateur "Placeholder" de trou visuel.
    return Center( // Posé au milieu.
      child: Column( // Empile vers le bas.
        mainAxisAlignment: MainAxisAlignment.center, // Centré complet dans la surface vacante de la liste.
        children: [ // Éléments d'illustration d'absence d'examen.
          Icon(Icons.event_available_rounded, size: 72, color: Colors.blueGrey.withValues(alpha: 0.3)), // Grande icône transparente et rassurante de planning vide validé.
          const SizedBox(height: 16), // Trou.
          Text('Aucun examen', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.mainText(context))), // Message formel direct.
          const SizedBox(height: 6), // Inter-ligne.
          Text('Vous êtes à jour !', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.mutedText(context))), // Félicitations chaleureuses.
        ], // Fin liste enfants texte d'absence.
      ), // Fin pile d'absence.
    ); // Fin widget null d'agenda relax.
  } // Fin helper méthode.

  void _showExamDetail(BuildContext context, ExamEntry exam) { // La grande méthode activant le rideau "Popup Bottom Sheet" quand on appuie sur la fiche d'un examen spécifique dans la liste en bas !
    showModalBottomSheet( // Fonction d'UI native très fluide (Le fameux tiroir).
      context: context, // Transfert du flux d'UI système OS.
      backgroundColor: Colors.transparent, // Désactive le carré gris brut natif moche.
      isScrollControlled: true, // Demande à Flutter de ne pas couper la fenêtre à 50% max de l'écran (lui permet de glisser presque jusqu'en haut au besoin pour lire beaucoup de notes, paramètre crucial).
      builder: (_) => DraggableScrollableSheet( // Injecte le puissant composant qui détecte les glissements de doigt verticaux et s'anime en élastique !
        initialChildSize: 0.65, // Taille nominale de confort d'affichage lors de l'ouverture : S'ouvre pour remplir 65% de la page (Pile poil sous le header PFE !).
        maxChildSize: 0.9, // Butée de sécurité : L'utilisateur ne peut pas tirer le panneau plus haut que 90% (Laissant voir l'arrière-plan de l'appli Iset).
        minChildSize: 0.4, // Seuil de tolérance du ressort pour que la pop-up ne se casse pas trop vite la figure : Résiste jusqu'à être repoussée plus bas que 40% de l'écran avant de faire une animation "close" et de tuer la fenêtre Modal.
        builder: (_, controller) => Container( // Rends l'environnement visuel qui suit ce ressort mathématique Draggable.
          decoration: BoxDecoration( // Mise en peinture propre.
            color: AppColors.cardBg(context), // Peinture thématique (Sombre ou Blanc).
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), // Immenses coins adoucis (24px de rayon) typiques des designs iOS 17 Bottom-Sheets.
          ), // Fin design "Page tiroir".
          child: ListView( // Protège contre les tout petits téléphones SE ou les gros caractères d'accessibilité en permettant un Scroll infini local dans le tiroir.
            controller: controller, // Associe l'index de roulement Scroll à celui du Draggable. Ainsi si l'utilisateur scroll la liste à 0px (en haut) et continue de tirer vers le bas, le panneau glissera et fermera naturellement. (Comportement OS Magique par défaut) !
            padding: const EdgeInsets.all(24), // Marges aérées tout autour des infos pour ne pas se coincer l'oeil (Très important 24px est un grand pad de respiration).
            children: [ // La stratification interne du détail de fiche examen.
              Center( // Calage milieu du grip de glissement.
                child: Container( // Le petit trait physique indicatif (Handle de porte).
                  width: 36, height: 4, // Rectangle horizontal extra fin.
                  decoration: BoxDecoration( // Peinture et design du Handle Grip.
                    color: AppColors.mutedText(context).withValues(alpha: 0.3), // Tracé en Gris 30% d'opacité.
                    borderRadius: BorderRadius.circular(2), // Bout ronds pour pas faire de "pixel" brutal (100% anti-aliasing).
                  ), // Fin du handle style.
                ), // Fin grip.
              ), // Fin du positionnement Top-center grip.
              const SizedBox(height: 20), // Écart d'aération avec les premières infos primaires.
              Row( // Construction en deux blocs (Le Gros logo du statut à gauche | Le bloc Textes de l'examen à droite).
                crossAxisAlignment: CrossAxisAlignment.start, // Oblige tous les éléments de la ligne à s'accrocher au "plafond" (haut de carte), empêchant l'icône de glisser au milieu et de "flotter" de façon erronée si le texte de droite est grand et prend beaucoup d'espace en multi-lignes ! (C'est un classique problème de Flexbox/UI !).
                children: [ // Les éléments de l'entête du détail partiel.
                  Container( // Grosse icône décorative (Icon Box) colorée thématiquement pour le confort des yeux et le renforcement du message.
                    padding: const EdgeInsets.all(14), // Protège le logo au cœur de son bloc (boite interne).
                    decoration: BoxDecoration( // Style.
                      color: exam.status.color.withValues(alpha: 0.1), // Transparence d'élégance à 10%.
                      borderRadius: BorderRadius.circular(16), // Arrondis standardisés de 16.
                    ), // Fin enveloppe décorative.
                    child: Icon(Icons.quiz_rounded, color: exam.status.color, size: 28), // Picto générique "Examen/Quiz" pur de la teinte du statut (Ex: Bleu planifié).
                  ), // Fin du bloc icône gauche (L'avatar de l'UI).
                  const SizedBox(width: 14), // Marge large de transition vers le texte central (Aération asymétrique de modernité UX).
                  Expanded( // Bloque l'extension du texte pour ne pas péter les bords avec le débordement des strings incalculables ! Ce composant "remplit le vide" uniquement et coupe en fin d'écran.
                    child: Column( // Empile le mini tag (ex: passé), puis gros titre, puis petit code module (Descendant).
                      crossAxisAlignment: CrossAxisAlignment.start, // Aligné gauche par défaut.
                      children: [ // Informations entête.
                        Container( // Pillule indicative fine du tag d'état !
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), // Très resserrée.
                          decoration: BoxDecoration( // Fond et trait.
                            color: exam.status.color.withValues(alpha: 0.1), // Transparence.
                            borderRadius: BorderRadius.circular(8), // Plus carré (8px) pour faire "Badge tech".
                          ), // Fin deco pillule tag info en-tête.
                          child: Row( // Aligne une micro icône et le texte statut dans la bulle ("Passé").
                            mainAxisSize: MainAxisSize.min, // Se serre à la lettre près sur son contenu, sinon ça fait une barre énorme !
                            children: [ // Items du badge.
                              Icon(exam.status.icon, size: 12, color: exam.status.color), // Micro icône système.
                              const SizedBox(width: 4), // Micro trou 4px.
                              Text(exam.status.label, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w800, color: exam.status.color)), // Label dynamique extra bold en police miniature !
                            ], // Fin des composants badge statut détaillé.
                          ), // Fin layout bulle mini.
                        ), // Fin de la bulle d'état.
                        const SizedBox(height: 6), // Écart avec le gros titre Matière.
                        Text(exam.subject, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900, fontSize: 17)), // Nom de la matière ("Matières" etc.), format Extra-Black 17 ! Impact visuel immédiat !
                        Text(exam.code, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.mutedText(context))), // Le code Pédagogique (TI-11, etc.), plus bas en fondu grisé 13px !
                      ], // Fin colonne droite des textes en entête.
                    ), // Fin du conteneur de textes empilés.
                  ), // Fin Expanded flex container.
                ], // Fin des widgets enfants du bloc d'Entête "Icon & Text".
              ), // Fin row du header de fiche Modal !!
              const SizedBox(height: 24), // Saut gigantesque vers la grille des caractéristiques de date/salle (24px pour aérer comme une page de magazine !!).
              // Info grid // Le gros morceau : La matrice 2 colonnes contenant les 5 pastilles d'info (Heure, Salle, Durée, Responsable, Date).
              GridView.count( // Lancement du moteur de grille Flutter en mode simple ".count" puisqu'il y a très peu d'items et pas de scroll infini ici (Perf Ok !).
                crossAxisCount: 2, // Définit "2" objets maximum par ligne ! (2 colonnes égales à 50% / 50% !)
                shrinkWrap: true, // Réduit la grille à son strict minimum d'espace (calcule que 5 objets font ~3 lignes !). TRÈS IMPORTANT quand un "GridView" est DANS UN "ListView" parent. Sinon erreur "Unbounded height" immédiate (L'écran devient rouge sang de bug d'UI !!).
                physics: const NeverScrollableScrollPhysics(), // Bloque le "Scroll" individuel de cette mini-grille. Seule la grande page globale mère Scrollera tout ensemble (Évite les pièges à doigts "scroll-in-scroll" UX cauchemardesque !).
                childAspectRatio: 3, // Définit les cases. 3 = La cellule sera 3 fois plus LARGE que HAUTE (Format rectangle fin d'étiquette, idéal pour les mots Date/Heures etc).
                crossAxisSpacing: 10, // Espacement horizontal vide "Gouttière colonnes" = 10px.
                mainAxisSpacing: 10, // Espacement vertical vide "Gouttière entre les étages lignes" = 10px.
                children: [ // Les petites tuiles appelant des aides _detailChip avec leur couleur sémantique spécifique :
                  _detailChip(context, Icons.calendar_today_rounded, exam.date, const Color(0xFF3B82F6)), // Date passée (Bleu clair).
                  _detailChip(context, Icons.access_time_rounded, exam.time, const Color(0xFFF59E0B)), // Heure de partiel (Ambre/Orange : "Attention au retard").
                  _detailChip(context, Icons.room_rounded, exam.room, const Color(0xFF10B981)), // Nom de la salle de contrôle (Vert émeraudre "Accès").
                  _detailChip(context, Icons.timer_rounded, exam.duration, const Color(0xFF8B5CF6)), // Durée d'épreuve (Violet/Violet Profond).
                  _detailChip(context, Icons.person_rounded, exam.responsible, const Color(0xFFEF4444)), // Nom du responsable / Surveillant maître (Rouge d'autorité administrative !).
                ], // Fin liste d'éléments encapsulés du petit Widget grid d'informations claires de la page Tiroir Modal.
              ), // Fin du générateur GridView des paramètres d'examen !
              const SizedBox(height: 24), // Grand saut de design.
              // Countdown // Widget additionnel spécifique : Si le partiel est FUTUR (Scheduled), alors on affiche une petite box spéciale avec un compte à rebours sympa ! (Gamification étudiante UX).
              if (exam.status == ExamStatus.scheduled) // Règle d'apparition conditionnelle magique via Dart.
                Container( // Le conteneur du message Compte à Rebours d'examen imminent.
                  padding: const EdgeInsets.all(16), // Padding intérieur massif de 16.
                  decoration: BoxDecoration( // Mise en valeur "Alerte de Gamification" futuriste.
                    gradient: LinearGradient( // Beau dégradé léger pour donner un aspect vivant de sablier temporel.
                      colors: [const Color(0xFF3B82F6).withValues(alpha: 0.15), const Color(0xFF8B5CF6).withValues(alpha: 0.15)], // L'Aura va d'un bleu électrique (15%) transparent à un violet (15%) sur la droite.
                    ), // Fin dégradé magique countdown.
                    borderRadius: BorderRadius.circular(16), // Arrondis standard PFE.
                    border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.2)), // Liseret bleu un peu plus fort que le fond pour le démarquer.
                  ), // Fin du style du conteneur de temps LMD.
                  child: Row( // Organisateur en Ligne (icone/texte).
                    mainAxisAlignment: MainAxisAlignment.center, // Centré à la perfection pour un effet de bannière.
                    children: [ // Pictogramme sablier et texte.
                      const Icon(Icons.hourglass_top_rounded, color: Color(0xFF3B82F6)), // Icône native Material de "sablier rempli en haut" (En cours).
                      const SizedBox(width: 8), // Aération.
                      Text( // Message informatif du widget countdown.
                        'Dans ${exam.dayOfMonth - 14} jour${exam.dayOfMonth - 14 != 1 ? 's' : ''}', // Calcul mathématique ultra-basique "Factice" du nombre de jours avec le 14 Avril actuel d'exemple + Condition pluriel grammaire (un jour / deux jours) avec le "S".
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 16, color: const Color(0xFF3B82F6)), // Affiché en grand texte 16 Ultra Bold dans la même teinte de bleu !
                      ), // Fin texte dynamique magique !
                    ], // Fin enfants Row d'alerte temporelle.
                  ), // Fin Layout horizontal.
                ), // Fin grand conteneur Conditionnel de Countdown futur.
              const SizedBox(height: 20), // Écart.
              // Tips // Dernière section d'engagement étudiant du Pop-up Bottom Sheet Modal d'un examen !
              Container( // Une boîte "Card" d'instructions globales pour accompagner la scolarité.
                padding: const EdgeInsets.all(14), // Protège son intérieur.
                decoration: BoxDecoration( // Design différent pour un enclos.
                  color: AppColors.scaffoldBg(context), // On inverse : La box utilise la couleur "du fond de page lointain" (Scaffold) au lieu du "fond de la carte" (CardBg) qui compose le parent. Ça crée un effet optique de trou enfoncé en profondeur ! (Neumorphism inversé !).
                  borderRadius: BorderRadius.circular(14), // Angle doux.
                ), // Fin fondement de la boite conseils Iset.
                child: Column( // Une liste de recommandations en vertical.
                  crossAxisAlignment: CrossAxisAlignment.start, // Calées complètement à gauche comme un vrai bloc note (Notepad).
                  children: [ // Les éléments de conseil.
                    Text('Conseils', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 13)), // Le Titre court (Gras 13px).
                    const SizedBox(height: 8), // Saut ligne.
                    _tipRow(context, '📚', 'Révisez les chapitres principaux 48h avant'), // Envoi des "Helpers" maison (Espaces, Emoji, Texte grisé).
                    _tipRow(context, '🕐', 'Arrivez 15 min avant le début de l\'examen'), // Conseil sur les retards administratifs (emoji horloge).
                    _tipRow(context, '📝', 'Apportez vos papiers d\'identité étudiant'), // Conseil sécurité (emoji papeterie).
                  ], // Fin de liste de conseils d'orientation !
                ), // Fin colonne d'agencement des conseils.
              ), // Fin du widget gris "Trou de conseils".
              const SizedBox(height: 20), // Espace d'aération inférieur final pour ne jamais couper l'ombre du dernier widget de la PopUp modale (Bottom Sheet UX iOS).
            ], // Fin générale de liste des items du Modal d'examen !
          ), // Fin du ListView infini du modal Bottom Sheet PopUp !
        ), // Fin conteneur de fond du modal Draggable !
      ), // Fin clôture totale et absolue du mécanisme asynchrone BottomSheet.
    ); // Appel système natif terminé et affiché pour l'utilisateur.
  } // Fin procédure d'ouverture et de rendu pop up Modal.

  Widget _detailChip(BuildContext context, IconData icon, String label, Color color) { // Assistant usine de composant UI "Bulle d'information". Appelé en boucle par le GridView "Salle, date, heure" de la popup.
    return Container( // Une petite boite.
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), // Marge textuelle ajustée pour former un tag.
      decoration: BoxDecoration( // La couleur passe.
        color: color.withValues(alpha: 0.08), // Dilution violente de la couleur thématique pour faire juste un "Glow" pâle esthétique de tag d'info.
        borderRadius: BorderRadius.circular(10), // Coins lisses.
      ), // Fin style Tag.
      child: Row( // Aligne logo et texte au centre de la bulle d'info.
        children: [ // Deux éléments.
          Icon(icon, size: 14, color: color), // Micro icône dynamique colorée (Ex: La pendule en orange de la "Time").
          const SizedBox(width: 6), // Écart au texte.
          Expanded(child: Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.mainText(context)), overflow: TextOverflow.ellipsis)), // Composant textuel d'information forcé dans un "Expanded" pour tronquer immédiatement avec 'Ellipsis (...)' si l'info déborde du tag (Ex: Une salle au nom beaucoup trop long qui péterait l'UI Grid !).
        ], // Fin enfants info.
      ), // Fin architecture.
    ); // Retour Widget tag info UI Modulaire !
  } // Fin usine.

  Widget _tipRow(BuildContext context, String emoji, String text) { // Dernier Assistant : Fabrique une ligne de conseil simple Emoji -> Texte.
    return Padding( // Permet de rajouter de l'espace vertical.
      padding: const EdgeInsets.symmetric(vertical: 3), // Écarte les lignes de conseils de 3px chacune en Y.
      child: Row( // Composant ligne de base (Alignement horizontal au début).
        children: [ // Les éléments de la ligne de conseil pédagogique.
          Text(emoji, style: const TextStyle(fontSize: 14)), // L'Emoji Mac/Windows inséré directement sans formatage de Google Font qui ne gère pas nativement les émojis couleur ! Taille modeste 14.
          const SizedBox(width: 8), // Écarte l'émoji du texte explicatif du PFE.
          Expanded(child: Text(text, style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.mutedText(context)))), // Texte grisé, et "Expanded" pour permettre un saut de ligne propre en cas de conseil long sans crasher le Row Parent par débordement Horizontal ("Overflow").
        ], // Fin des enfants du conseil UX.
      ), // Fin objet ligne de base !
    ); // Fin retour widget pad-info "Helper" modulaire.
  } // Clôture helper.
} // Clôture absolue finale de la grande logique globale State-View de la page calendrier !!

// ─── Exam Card ──────────────────────────────────────────────────────────────── // Espace composants d'UI spécifiques réutilisables, extérieurs à la StateClass (La carte du fil d'actualité infinie).

class _ExamCard extends StatelessWidget { // Unité graphique pure et légère, déconnectée du cycle "State" car toutes les données lui sont passées brutes ! Idéal pour ListView (Optimisation RAM max de 60 FPS !!).
  final ExamEntry exam; // Les données formelles JSON typées (Heure, nom de matière, statut temps).
  final Color surface; // Fond du darkmode/lightmode pré-analysé au-dessus et transmis.
  final bool isSelectedDay; // Booléen calculé par le parent : L'utilisateur a-t-il cliqué sur cette date là dans le mini-calendrier d'en-haut ?
  final VoidCallback onTap; // Pointeur action système (A exécuter quand on touche cette tuile spécifique).

  const _ExamCard({ // L'instanciateur standard Flutter d'une Card.
    required this.exam, // On a besoin de la donnée.
    required this.surface, // On a besoin de la couleur thème.
    required this.isSelectedDay, // On a besoin du sur-lignage interactif.
    required this.onTap, // On a besoin du callback clic.
  }); // Fin paramètres obligatoires UI.

  @override // Construction.
  Widget build(BuildContext context) { // Boucle de peinture de la carte d'agenda.
    final isPassed = exam.status == ExamStatus.passed; // Mini-logique d'interface : Est-ce qu'on doit effacer/griser la tuile car c'est un vieil examen fini (passé) ?

    return GestureDetector( // Rend toute la grande surface de la "Card" sensible aux appuis (HitBox XXL, super ergonomique).
      onTap: onTap, // Appelle la fonction mère (Souvent l'ouverture du Modal Sheet Bottom).
      child: Opacity( // Un "Hack" visuel d'UI : Englobe tout le composant dans un filtre d'opacité.
        opacity: isPassed ? 0.6 : 1.0, // Règle métier géniale Iset : Si "Passé" est vrai, toute la case perd 40% de couleur (devient diaphane/transparente). Sinon reste à 100% de visibilité !
        child: Container( // Le socle visuel de la carte.
          margin: const EdgeInsets.only(bottom: 12), // Protège uniquement par en-dessous ! Les marges gauches/droites de 16 sont assurées par le "Padding" parent du ListView !! C'est très optimisé.
          padding: const EdgeInsets.all(14), // Mousse de bord pour décoller la couleur des mots (Gouttières internes de 14px de rayon total).
          decoration: BoxDecoration( // Mise en beauté typique Material/IOS.
            color: surface, // Applique la surface thématique sombre ou blanche pour répondre au Switch de Nuit (Theme.of).
            borderRadius: BorderRadius.circular(18), // De très jolis coins fortement biseautés (18px) qui rendent la carte douce à l'oeil, moins institutionnelle stricte.
            border: Border.all( // La définition du liseret intelligent autour du post de cours !
              color: isSelectedDay // Un ternaire de contexte : L'utilisateur vient de presser "CE JOUR" dans le Widget Calendrier (Grille au-dessus) ?
                  ? exam.status.color.withValues(alpha: 0.4) // OUI : Un liseret assez fort (40% de couleur statut) s'illumine tout autour de la tuile pour attirer l'attention "C'est elle" !
                  : AppColors.borderColor(context), // NON : C'est une simple tuile "normale", on lui met le petit trait ultra discret de séparation grise neutre.
              width: isSelectedDay ? 1.5 : 1, // On épaissit légèrement la ligne de 1 à 1.5 pixels si elle clignote avec la sélection pour renforcer "l'aura".
            ), // Fin conditionnement trait fin "Bordure intelligente".
            boxShadow: [ // Ajoute l'effet d'élévation 3D Neumorphism !
              BoxShadow( // Calque d'ombre portée.
                color: isSelectedDay // Même logique pour la couleur du calque d'ombre sous la tuile.
                    ? exam.status.color.withValues(alpha: 0.08) // Si Sélectionnée : Ombre portée de la couleur de l'examen (Bleue ou Vert) très floutée ! Une "Lueur".
                    : AppColors.shadowColor(context), // Si Neutre : Ombre grise de système noir (standard).
                blurRadius: 10, // Un flou gaussien de diffusion assez grand (10) pour simuler une surface lointaine du fond (Lévitation).
                offset: const Offset(0, 4), // Décale le point de lumière "Soleil virtuel" pour projeter l'ombre à la verticale (0X, +4Y : L'ombre coule vers le bas).
              ), // Fin du calque 1 d'ombrage de la carte individuelle dans le vide.
            ], // Fin liste effets d'UI virtuels d'élévation d'Iset-Sisi UI.
          ), // Fin complète des informations esthétiques "BoxDecoration" ! (Les bases du dev Front-end).
          child: Row( // Ouf ! Entrons dans le contenu intérieur ! Une grande ligne avec : À gauche la plaque minéralogique (Date Bloc) | À droite la colonne d'infos (Textes Bloc).
            children: [ // Les deux piles divisant la tuile.
              // Date column // Bloc gauche : Un bloc vertical graphique "Bouton" pour le Jour (12) et Mois (AVR).
              Container( // Mini enveloppe gauche de dimension fixe.
                width: 52, // Largeur fixe très spécifique étudiée pour contenir pile 2 chiffres ou un mois abrégé (Ex: "14" et "AVR") ! Évite les redimensionnements dynamiques crados.
                padding: const EdgeInsets.symmetric(vertical: 8), // Aère en hauteur.
                decoration: BoxDecoration( // Mise en forme du tag date de gauche.
                  color: exam.status.color.withValues(alpha: 0.1), // Translucidité très légère.
                  borderRadius: BorderRadius.circular(12), // Petit arrondi 12 interne pour un design "Tuile dans la tuile" (Inset Box).
                ), // Fin déco du label Date bloc de gauche !
                child: Column( // Pile des numéros "14" puis "AVR".
                  children: [ // Les deux instances texte Lignes de gauche.
                    Text( // Le Jour chiffré LMD !
                      '${exam.dayOfMonth}', // Extraction directe du Int par interpolation (Le numéro magique du partiel, ex 18 !).
                      style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.w900, color: exam.status.color), // Très gros 20 et Black (900) pour une prédominance totale de l'info la plus vitale ! Toujours avec la bonne couleur.
                    ), // Fin composant chiffre.
                    Text( // Le bloc mois "AVR".
                      'AVR', // En mode dur pour maquette (Mockup statique) car en l'état PFE démo d'avril 2026.
                      style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w700, color: exam.status.color), // Très très petit sous-titre (9px) pour donner le style étiquette "Tag label".
                    ), // Fin bloc mois info.
                  ], // Fin des lignes textes de gauche minéralogique !
                ), // Fin pile d'agencement du bloc de date latéral gauche.
              ), // Fin clôture de la Date Box gauche.
              const SizedBox(width: 12), // Césure vide de 12px entre la boite Date et tout le gros paquet Textes !
              Expanded( // Mécanisme très intelligent de Flutter : Assigne 100% de la largeur vacante à droite au composant Textes. S'il déborde, Flutter l'oblige à revenir à la ligne sans erreur ! (Anti RenderFlex Error).
                child: Column( // Deuxième grande moitié droite de la case : Une pile d'informations denses (Nom matière, statut, heures, code...).
                  crossAxisAlignment: CrossAxisAlignment.start, // Bloc complet d'infos plaqué magnétiquement sur la gauche (contre la date !).
                  children: [ // Couches superposées d'infos à droite.
                    Row( // Première ligne supérieure droite de l'examen (Nom complet + Tag Etat !).
                      children: [ // Les éléments "Matière" et "Badge Vert".
                        Expanded( // "Encore" un bloc Expanded pour la Matière afin que ce dernier cède gentiment sa place si le tag "Aujourd'hui" veut s'afficher !! Et ne pas pousser le tag de l'écran.
                          child: Text( // Nom long de l'épreuve à la fac.
                            exam.subject, // Exemple: "Technologies Numériques Multimédia Avancées PFE".
                            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.mainText(context)), // Très Gras 800, en "Noir Jour/Blanc Nuit" typique (mainText).
                            maxLines: 2, // L'UX d'ISET ne tolère pas plus de 2 lignes pour un nom (Le reste sera illisible dans le feed).
                            overflow: TextOverflow.ellipsis, // Coupe silencieusement le reste du mot en rajoutant "..." de beauté ! (ex: Technologie Numérique Multiméd...).
                          ), // Fin composant texte matière LMD sécurisé.
                        ), // Fin wrapper Expanded Titre.
                        Container( // Petite pastille de statut à droite de la 1ère ligne de droite (Passé, etc).
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), // Micrométrique.
                          decoration: BoxDecoration( // Encapsule bulle statut.
                            color: exam.status.color.withValues(alpha: 0.1), // Raccord.
                            borderRadius: BorderRadius.circular(8), // Plus carré (8).
                          ), // Fin décoration tag statut supérieur.
                          child: Row( // Disposition Icône + Mot d'état.
                            mainAxisSize: MainAxisSize.min, // Se réduit au maximum absolu pour libérer la place au gros titre d'à côté ! (Wrap-Content).
                            children: [ // Les éléments de l'état.
                              Icon(exam.status.icon, size: 11, color: exam.status.color), // Micro icône dynamique colorée (Ex: Tick check pour validé).
                              const SizedBox(width: 3), // Écart micro 3px.
                              Text(exam.status.label, style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.w800, color: exam.status.color)), // Label "Passé" "Aujourd'hui".
                            ], // Fin contenu du badge supérieur.
                          ), // Fin de disposition.
                        ), // Fin bulle statut finale !
                      ], // Fin des lignes superposées (Titre+Badge) composant la première row centrale !
                    ), // Fin fondation "Ligne une" informations droites de la tuile.
                    const SizedBox(height: 5), // Ligne d'espacement avec les métadonnées (Icons).
                    Row( // Deuxième Ligne : Ruban des "Sub-Infos" via nos helpers (Heure | Salle | Durée).
                      children: [ // Les 3 composants.
                        _miniInfo(context, Icons.access_time_rounded, exam.time), // Construit le bloc avec icône "Horloge" + Variable "08:30" LMD via Helper maison !
                        const SizedBox(width: 10), // Aération "Tuyau" (Pipe invisible) d'espacement de 10px.
                        _miniInfo(context, Icons.room_rounded, exam.room), // Bloc avec icône "Map marker" + String de salle "Amphi A".
                        const SizedBox(width: 10), // Tuyau vide.
                        _miniInfo(context, Icons.timer_rounded, exam.duration), // Bloc avec chronomètre plat + Constante d'heures "1.5h".
                      ], // Fin liste de widgets métadonnées.
                    ), // Fin agencement transversal des petites infos.
                    const SizedBox(height: 4), // Dernier micro gap vers le fond de carte 4px.
                    Text(exam.code, style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.mutedText(context))), // Troisième Ligne textuelle : Le code ingénieur ISET du module, relégué au fond en gris terne (MutedText) car secondaire pour un "rapide coup d'oeil".
                  ], // Fin liste totale des éléments du bloc Info de droite !
                ), // Fin empilage du corps de carte (Titre, icones, code).
              ), // Fin du bloc Expanded autorisant le reflow du texte LMD sur deux lignes !
            ], // Fin liste des deux grands enfants globaux constitutifs (Bande Date [Left] | Et le Bloc d'infos [Right]).
          ), // Fin du modèle parent Horizontal Row contenant tout ce monde !
        ), // Fin bloc physique avec bords du composant tuile Agenda Flutter !
      ), // Fin effet Opacité "Vieux Partiels" magique pour une lecture facile !
    ); // Retour complet vers le ListView principal qui itère ça 10, 50, ou 100 fois à la suite avec les pointeurs JSON pour peindre l'Application Iset Sisi finale !
  } // Fin méthode Build du widget réutilisable d'UI "_ExamCard" qui pèse très lourd en calculs mais est séparée du code Stateful parent pour conserver les légendaires 120 FPS de Dart/Skia de l'App !

  Widget _miniInfo(BuildContext context, IconData icon, String text) { // Ultime usine d'UI : Un générateur de "Micro Bloc" Icone+Texte extrêmement simple utilisé 3 fois au milieu du composant du dessus.
    return Row( // Force l'alignement sur une seule et même ligne Y.
      mainAxisSize: MainAxisSize.min, // Refuse l'expansion, demande juste à s'enrober autour des deux widgets constitutifs de taille de pixel finie.
      children: [ // Picto, Espace, Chaîne.
        Icon(icon, size: 11, color: AppColors.mutedText(context)), // Utilise l'icône passée en argument dans le générateur (En Gris léger Muted 11px très petit).
        const SizedBox(width: 3), // Micro-espacement visuel entre l'icône de métadonnée et sa propre valeur typographique pour ne pas "Mordre" la police (3px).
        Text(text, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.mutedText(context))), // Imprime la valeur dynamique reçue (Ex: "08h30") dans le même format gris neutre en typo 11px pour que les 3 blocs soient fondus dans la masse.
      ], // Fin de constitution de la mini ligne Méta !
    ); // Envoie l'objet en retour de méthode "Widget" pour le peindre dans l'arbre principal !
  } // Fin du petit utilitaire générique de création d'informations secondaires !
} // Clôture absolue et définitive du script de la page d'Agenda Universitaire "Calendrier des Examens" ISET de 730 lignes parfaitement documentées en français pour un code-audit irréprochable !!
