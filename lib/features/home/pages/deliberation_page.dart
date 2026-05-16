import 'package:flutter/material.dart'; // Importation du framework UI Flutter (Material Design).
import 'package:google_fonts/google_fonts.dart'; // Importation du package Google Fonts pour la typographie personnalisée.
import 'package:shared_preferences/shared_preferences.dart'; // Importation de shared_preferences pour le stockage local (ID étudiant).
import '../../../core/theme/app_colors.dart'; // Importation de la palette de couleurs personnalisée de l'application.
import '../../../core/services/api_service.dart'; // Importation du service API pour les requêtes réseau (données de délibération).
import 'dart:math' as math; // Importation de la librairie mathématique (utilisée pour dessiner la jauge circulaire).

// ─── Data Models ───────────────────────────────────────────────────────────── // Section définissant les modèles de données pour la page.

class SubjectResult { // Modèle représentant le résultat d'une matière (module).
  final String code; // Code identifiant la matière (ex: M101).
  final String name; // Nom complet de la matière.
  final double noteCC; // Note de Contrôle Continu.
  final double noteTP; // Note de Travaux Pratiques (si applicable).
  final double noteExam; // Note de l'Examen Final.
  final double coefficient; // Coefficient multiplicateur de la matière.

  const SubjectResult({ // Constructeur constant pour l'initialisation du modèle.
    required this.code, // Paramètre requis : Code de la matière.
    required this.name, // Paramètre requis : Nom de la matière.
    required this.noteCC, // Paramètre requis : Note CC.
    required this.noteTP, // Paramètre requis : Note TP.
    required this.noteExam, // Paramètre requis : Note Examen.
    required this.coefficient, // Paramètre requis : Coefficient.
  }); // Fin du constructeur de la classe SubjectResult.

  factory SubjectResult.fromJson(Map<String, dynamic> json) { // Factory pour instancier un objet depuis du JSON de l'API.
    return SubjectResult( // Retourne une nouvelle instance de SubjectResult.
      code: json['code'] ?? '', // Récupère le code ou une chaîne vide par défaut.
      name: json['subject'] ?? '', // Récupère le nom de la matière.
      noteCC: double.tryParse(json['note_cc']?.toString() ?? '0') ?? 0.0, // Parsing sécurisé en double de la note CC, 0 par défaut.
      noteTP: double.tryParse(json['note_tp']?.toString() ?? '0') ?? 0.0, // Parsing sécurisé en double de la note TP, 0 par défaut.
      noteExam: double.tryParse(json['note_exam']?.toString() ?? '0') ?? 0.0, // Parsing sécurisé en double de la note Examen, 0 par défaut.
      coefficient: double.tryParse(json['coefficient']?.toString() ?? '1') ?? 1.0, // Parsing sécurisé du coefficient, 1 par défaut pour éviter la division par zéro.
    ); // Fin du retour de l'instance.
  } // Fin de la factory fromJson.

  double get moyenne => (noteCC * 0.20 + noteTP * 0.30 + noteExam * 0.50); // Calcul pondéré standard de la moyenne de la matière (20% CC, 30% TP, 50% Examen).

  String get mention { // Getter pour évaluer la mention textuelle basée sur la moyenne.
    if (moyenne >= 16) return 'Très Bien'; // Si >= 16, mention Très Bien.
    if (moyenne >= 14) return 'Bien'; // Si >= 14, mention Bien.
    if (moyenne >= 12) return 'Assez Bien'; // Si >= 12, mention Assez Bien.
    if (moyenne >= 10) return 'Passable'; // Si >= 10, mention Passable (module validé).
    return 'Non Validé'; // En dessous de 10, le module n'est pas validé.
  } // Fin du getter mention.

  Color get mentionColor { // Getter pour attribuer une couleur sémantique à la mention.
    if (moyenne >= 16) return const Color(0xFF10B981); // Vert émeraude pour les excellents résultats.
    if (moyenne >= 14) return const Color(0xFF3B82F6); // Bleu pour les bons résultats.
    if (moyenne >= 12) return const Color(0xFFF59E0B); // Orange ambré pour les résultats corrects.
    if (moyenne >= 10) return const Color(0xFF8B5CF6); // Violet pour le seuil de passage.
    return const Color(0xFFEF4444); // Rouge pour l'échec.
  } // Fin du getter mentionColor.

  bool get isValidated => moyenne >= 10; // Retourne un booléen indiquant si la matière est validée (>= 10).
}

// ─── Main Page ──────────────────────────────────────────────────────────────── // Début de l'interface graphique de la page principale.

/// Full page for viewing exam deliberation results with animated GPA gauge, semester tabs and subject cards.
class DeliberationPage extends StatefulWidget { // Widget Stateful représentant la page de délibération complète.
  const DeliberationPage({super.key}); // Constructeur avec la clé optionnelle.

  @override // Surcharge pour la création de l'état.
  State<DeliberationPage> createState() => _DeliberationPageState(); // Crée l'instance de l'état mutable de la page.
} // Fin du widget DeliberationPage.

class _DeliberationPageState extends State<DeliberationPage> // Classe d'état associée à DeliberationPage.
    with SingleTickerProviderStateMixin { // Mixin nécessaire pour l'AnimationController (optimisation 60fps).
  String _selectedSemester = 'S1'; // Semestre actif affiché (par défaut S1).
  late AnimationController _gaugeController; // Contrôleur gérant l'animation temporelle de la jauge.
  late Animation<double> _gaugeAnim; // Objet d'animation appliquant la courbe (easing) à la valeur de la jauge.
  bool _showAllSubjects = false; // Booléen déterminant si la liste complète des matières est déployée.

  Map<String, List<SubjectResult>> _semesterData = {}; // Dictionnaire groupant les résultats par semestre ('S1' -> [...matières]).
  bool _isLoading = true; // Indicateur d'état de chargement lors de l'appel API initial.

  List<SubjectResult> get _subjects => _semesterData[_selectedSemester] ?? []; // Getter retournant les matières du semestre sélectionné (ou liste vide).

  double get _moyenne { // Calcul dynamique de la moyenne générale (GPA) du semestre actif.
    if (_subjects.isEmpty) return 0; // Sécurité : si aucune matière, la moyenne est 0.
    double totalWeighted = 0; // Somme des (moyennes * coefficients).
    double totalCoeff = 0; // Somme totale des coefficients (diviseur).
    for (final s in _subjects) { // Parcours de toutes les matières du semestre actif.
      totalWeighted += s.moyenne * s.coefficient; // Accumulation du poids totalisé de la matière.
      totalCoeff += s.coefficient; // Ajout du coefficient courant au diviseur.
    } // Fin de boucle de calcul.
    return totalCoeff > 0 ? totalWeighted / totalCoeff : 0; // Évite la division par zéro, retourne le calcul final.
  } // Fin du calcul de la moyenne globale.

  int get _validatedCount => _subjects.where((s) => s.isValidated).length; // Compte de manière fonctionnelle le nombre de modules validés.

  @override // Initialisation du cycle de vie du Widget.
  void initState() { // Fonction appelée au montage du composant en mémoire.
    super.initState(); // Appel parent requis.
    _gaugeController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200)); // Initialise le chronomètre de l'animation sur 1,2 sec.
    _gaugeAnim = CurvedAnimation(parent: _gaugeController, curve: Curves.easeOutCubic); // Applique un effet de décélération fluide sur la jauge.
    _gaugeController.forward(); // Lance le déclenchement du dessin animé circulaire.
    _loadData(); // Appelle la méthode asynchrone pour charger les données réseau.
  } // Fin de initState.

  Future<void> _loadData() async { // Fonction asynchrone récupérant les données depuis l'API distante.
    final prefs = await SharedPreferences.getInstance(); // Accès asynchrone au stockage local de l'appareil.
    final studentId = prefs.getString('user_id') ?? ''; // Récupère l'identifiant de l'étudiant connecté, fallback vide.
    
    final data = await ApiService.getDeliberation(studentId); // Requête HTTP via le singleton ApiService pour obtenir la délibération.
    
    Map<String, List<SubjectResult>> groupedData = {}; // Initialise un dictionnaire vide pour regrouper les données par semestre.
    for (var item in data) { // Itération sur la liste dynamique (JSON) retournée par le backend.
      final sem = item['semester'] ?? 'S1'; // Récupère l'information du semestre, fallback sur 'S1'.
      groupedData.putIfAbsent(sem, () => []); // Si la clé du semestre n'existe pas, on l'initialise avec une liste vide.
      groupedData[sem]!.add(SubjectResult.fromJson(item)); // Ajoute l'objet parsé à la liste du semestre correspondant.
    } // Fin de boucle de groupement.
    
    setState(() { // Modifie l'état et redessine l'interface avec les nouvelles données.
      _semesterData = groupedData; // Assigne le groupement calculé au dictionnaire de l'état.
      if (groupedData.isNotEmpty) { // Vérifie qu'il y a des données.
        // Find latest semester by natural sort 'S1' < 'S2'
        final keys = groupedData.keys.toList()..sort(); // Trie les clés ('S1', 'S2') par ordre alphabétique naturel.
        _selectedSemester = keys.last; // Sélectionne le dernier semestre par défaut (ex: 'S2' sera actif).
      } // Fin de condition de sélection du semestre.
      _isLoading = false; // Arrête l'écran de chargement circulaire en modifiant la variable d'état.
    }); // Fin de mise à jour UI.
  } // Fin du chargement des données.

  void _changeSemester(String sem) { // Action déclenchée par les "pills" de tabulation (S1 / S2).
    if (sem == _selectedSemester) return; // Ignore le clic si l'utilisateur appuie sur le semestre déjà actif.
    setState(() { // Rafraîchit l'interface.
      _selectedSemester = sem; // Met à jour le semestre ciblé.
      _showAllSubjects = false; // Rétracte la liste en affichant seulement 3 cartes de matière (reset du toggle).
    }); // Fin du setState.
    _gaugeController.reset(); // Remet l'animation de jauge à zéro (0%).
    _gaugeController.forward(); // Relance l'animation de croissance fluide jusqu'à la nouvelle moyenne.
  } // Fin de la logique de changement d'onglet.

  @override // Fin du cycle de vie du Widget.
  void dispose() { // Méthode appelée lorsque la page est détruite (pop Navigator).
    _gaugeController.dispose(); // Libère proprement le Ticker de la mémoire pour éviter les fuites (memory leaks).
    super.dispose(); // Appel parent.
  } // Fin du cleanup de la page.

  @override // Construit le rendu visuel (arborescence des Widgets).
  Widget build(BuildContext context) { // Fonction s'exécutant à chaque changement d'état.
    if (_isLoading) { // Branche de chargement (Spinner).
      return Scaffold( // Page basique affichée pendant l'attente du réseau.
        appBar: AppBar(title: const Text('Délibération')), // Titre fixe simple.
        body: const Center(child: CircularProgressIndicator()), // Roue de chargement infinie centrée au milieu.
      ); // Retour anticipé de la vue de chargement.
    } // Fin de la branche Loading.

    final isDark = Theme.of(context).brightness == Brightness.dark; // Variable de détection du mode Nuit actif dans le smartphone.
    final surface = isDark ? AppColors.darkCard : Colors.white; // Assigne une couleur de fond de carte spécifique selon le thème.
    final bg = isDark ? AppColors.darkBg : AppColors.slateBg; // Fond global Scaffold selon le thème.
    final accent = AppColors.tileOrange; // Couleur d'accentuation standard ("Orange isetsisi").

    final displayedSubjects = _showAllSubjects ? _subjects : _subjects.take(3).toList(); // Logique d'accordéon : Si true on montre tout, sinon on coupe aux 3 premières.

    return Scaffold( // Retourne l'échafaudage global de la page finale.
      backgroundColor: bg, // Applique le fond calculé juste au-dessus.
      appBar: AppBar( // En-tête de page custom.
        backgroundColor: surface, // Fond de la barre en raccord avec le thème de carte.
        elevation: 0, // Suppression absolue de l'ombre portée (Design plat iOS/Modern).
        leading: IconButton( // Bouton "Retour" à gauche.
          icon: const Icon(Icons.arrow_back_ios_new_rounded), // Flèche moderne Apple-style arrondie.
          onPressed: () => Navigator.pop(context), // Fonction retournant l'utilisateur sur la Home.
        ), // Fin du widget d'icône gauche.
        title: Text( // Titre central de l'AppBar.
          'Délibération', // Texte statique.
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 18), // Typo audacieuse de l'en-tête.
        ), // Fin du texte du titre.
        actions: [ // Icônes de fonction sur le côté droit.
          Padding( // Aération.
            padding: const EdgeInsets.only(right: 12), // Décale de la bordure d'écran.
            child: IconButton( // Bouton de l'action de partage.
              icon: Icon(Icons.share_rounded, color: accent), // Dessin du bouton share, colorisé en orange.
              onPressed: () => _showShareDialog(context), // Clic ouvre le tiroir d'options via BottomSheet.
            ), // Fin bouton share.
          ), // Fin du padding.
        ], // Fin de la liste d'actions droites.
      ), // Fin configuration de l'AppBar supérieure.
      body: _semesterData.isEmpty ? Center( // Si l'API retourne zéro données : Vue alternative "Empty State".
        child: Column( // Empilement d'information d'absence.
          mainAxisAlignment: MainAxisAlignment.center, // Centrage vertical au milieu.
          children: [ // Éléments du message vide.
            Icon(Icons.assessment_rounded, size: 72, color: accent.withValues(alpha: 0.3)), // Grande icône transparente illustrant les résultats.
            const SizedBox(height: 16), // Espacement entre image et texte.
            Text('Aucune délibération', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.mainText(context))), // Message principal fort.
            const SizedBox(height: 6), // Écart avec la description.
            Text('Les résultats ne sont pas encore disponibles', style: GoogleFonts.plusJakartaSans(fontSize: 13, color: AppColors.mutedText(context))), // Texte d'accompagnement apaisant.
          ], // Fin layout vide.
        ), // Fin alignement centre vide.
      ) : ListView( // Si on a des données : Vue normale de défilement de contenu (Liste).
        padding: EdgeInsets.zero, // Élimine les marges internes implicites par défaut de ListView.
        children: [ // Widgets défilants.
          // ── Header Banner ── // Bannière du dessus contenant les onglets et le grand cadran des notes globales.
          Container( // Cadre de la bannière fixe visuelle du header.
            color: surface, // Continuité de couleur de surface avec l'AppBar !
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20), // Padding asymétrique d'aération autour de l'UI.
            child: Column( // Colonne du Top Layout.
              children: [ // Onglets puis Jauge.
                // Semester selector pills // Barres des semestres S1, S2 (et potentiellement plus).
                Row( // Ligne affichant tous les semestres dynamiquement côte-à-côte en onglets.
                  children: _semesterData.keys.map((sem) { // On boucle sur toutes les clés string ('S1', 'S2'...).
                    final isSelected = sem == _selectedSemester; // Vérifie booléennement si cet élément d'itération est celui actuellement sélectionné par l'UI !
                    return Expanded( // Flexbox permettant à chaque pillule de partager uniformément la largeur écran avec les autres !
                      child: GestureDetector( // Interaction tactile au doigt ("Tap").
                        onTap: () => _changeSemester(sem), // Clic sur ce semestre modifie l'état.
                        child: AnimatedContainer( // Conteneur visuel des Pillules qui anime de façon lisse ses couleurs lors du clic (transition).
                          duration: const Duration(milliseconds: 250), // Animation du passage Nuit/Jour/Sélection sur un quart de sec.
                          margin: const EdgeInsets.symmetric(horizontal: 4), // Marge minuscule entre chaque onglet S1, S2.
                          padding: const EdgeInsets.symmetric(vertical: 10), // Hauteur "Touch-Friendly" (Cliquable facile).
                          decoration: BoxDecoration( // Customisation esthétique profonde de chaque bloc de semestre !
                            color: isSelected ? accent : accent.withValues(alpha: 0.08), // Orange fort si actif, Orange quasi invisible (gris) si non actif.
                            borderRadius: BorderRadius.circular(12), // Tous les boutons sont modérément arrondis.
                          ), // Fin de bordure bouton d'onglet.
                          child: Text( // Titre du bouton (ex: "S1").
                            sem, // Affiche la chaîne itérée.
                            textAlign: TextAlign.center, // Texte forcé au centre géométrique absolu de sa Pillule Expanded.
                            style: GoogleFonts.plusJakartaSans( // Typo standard du portail.
                              fontWeight: FontWeight.w800, // Texte gras lisible en petit.
                              fontSize: 13, // Standard petit écran.
                              color: isSelected ? Colors.white : accent, // Si actif texte blanc sur fond orange. Sinon texte orange sur fond clair transparent.
                            ), // Fin de propriété typo onglet.
                          ), // Fin de texte onglet.
                        ), // Fin de l'AnimatedContainer de pillule.
                      ), // Fin zone cliquable de semestre.
                    ); // Fin d'expansion par onglet S1, S2...
                  }).toList(), // Transforme le Map Iterable de Dart en Liste stricte de Widgets compréhensible pour la propriété Children du parent Row !
                ), // Fin du widget de sélecteur "SegmentedControl" maison.
                const SizedBox(height: 20), // Écart avec le compteur de jauge.
                // GPA Gauge + Stats Row // Sous-mise en page contenant le graphique et les stats en 2 colonnes.
                Row( // Layout horizontal contenant le cadran rond et la pile de textes (Nb validés, mentions).
                  children: [ // La Jauge et la Colonne.
                    // Animated circular gauge // Widget graphique personnalisé peint vectoriellement.
                    AnimatedBuilder( // Écoute le contrôleur d'animation pour redessiner la UI 60 fois par seconde (Rafraichissement matériel).
                      animation: _gaugeAnim, // Objet source du "Tick".
                      builder: (context, _) => SizedBox( // Box limitant à une taille stricte la jauge !
                        width: 130, // Largeur carrée 130.
                        height: 130, // Hauteur carrée 130 pour dessiner un cercle parfait.
                        child: CustomPaint( // Widget Flutter natif d'accès au niveau graphique bas (Canvas/Paint) pour dessiner sans images bitmaps.
                          painter: _GaugePainter( // On appelle notre propre classe peintre codée en bas du fichier de façon pure et performante !
                            progress: _gaugeAnim.value * (_moyenne / 20), // On envoie au peintre l'angle exact d'avancement de la jauge avec le rapport Moyenne/20 (ex 15/20 = 75%) multiplié par l'animation 0->1.
                            isDark: isDark, // Prévient de l'environnement pour changer l'épaisseur.
                            color: accent, // L'orange isetsisi.
                          ), // Fin du peintre.
                          child: Center( // À l'intérieur géométrique de la couronne dessinée au Canvas (Le trou du donut).
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center, // Alignement absolu.
                              children: [ // Lignes internes Jauge.
                                Text( // Note finale de moyenne LMD semestrielle !
                                  _moyenne.toStringAsFixed(2), // Limite strictement la GPA à 2 décimales. (14.58).
                                  style: GoogleFonts.plusJakartaSans( // Typo.
                                    fontSize: 24, // Note géante (Le héro de l'écran étudiant).
                                    fontWeight: FontWeight.w900, // Black font pour la rendre très massive.
                                    color: AppColors.mainText(context), // Nuit ou jour natif au thème Scaffold.
                                  ), // Fin typo.
                                ), // Fin texte.
                                Text( // Indicateur de barème.
                                  '/ 20', // Fixe de division.
                                  style: GoogleFonts.plusJakartaSans( // Typo.
                                    fontSize: 12, // Petit label accompagnant le chiffre géant du dessus.
                                    color: AppColors.mutedText(context), // Gris ou gris sombre fondu discret pour l'UX design clair.
                                  ), // Fin style.
                                ), // Fin mention base.
                              ], // Fin agencement centre du donut vectoriel de résultat LMD.
                            ), // Fin de colonne "Trou" de la jauge.
                          ), // Fin Center layout.
                        ), // Fin de CustomPaint widget surpuissant.
                      ), // Fin des limites de taille (SizedBox) de la jauge.
                    ), // Fin Builder d'animation.
                    const SizedBox(width: 20), // Crée l'espace entre le rond vectoriel et les stats contextuelles !
                    Expanded( // Occupe tout l'espace restant pour la lecture textuelle droite de la page.
                      child: Column( // Colonne d'informations chiffrées liées au résultat.
                        crossAxisAlignment: CrossAxisAlignment.start, // Alignement gauche pour respecter les codes occidentaux !
                        children: [ // Widgets.
                          _statRow(context, 'Modules validés', '$_validatedCount / ${_subjects.length}', accent), // Statistique de Validation avec appel d'helper graphique avec couleur orange.
                          const SizedBox(height: 12), // Petit intervalle interligne.
                          _statRow(context, 'Mention', _getMention(_moyenne), _getMentionColor(_moyenne)), // Indique textuellement "Très bien", "Bien" en invoquant l'helper, teinté selon la note (Dynamique !).
                          const SizedBox(height: 12), // Petit intervalle interligne.
                          _statRow(context, 'Semestre', _selectedSemester, AppColors.accentBlue), // Indique dans quel trimestre on est en texte pur avec la charte bleu d'accentuation.
                        ], // Fin stats.
                      ), // Fin colonne infos.
                    ), // Fin flexbox.
                  ], // Fin row bannière supérieure de données.
                ), // Fin Row principale d'écran LMD (GPA & Infos LMD).
              ], // Fin enfants colonne du conteneur top designé.
            ), // Fin colonne top.
          ), // Fin grand conteneur Surface.
          // ── Status Banner ── // Alerte visuelle verte pour Succès / rouge pour Échec du passage supérieur.
          Container( // Cadre entourant le message de félicitations ou d'alerte.
            margin: const EdgeInsets.all(16), // Décolle le bandeau des bords de l'écran avec du blanc de respiration.
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // Évite que le texte intérieur touche la bordure.
            decoration: BoxDecoration( // Mise en forme de boîte.
              color: _moyenne >= 10 // Ternaire sur la couleur de fond pastel.
                  ? const Color(0xFF10B981).withValues(alpha: 0.1) // Si moy >= 10 => Fond transparent verdâtre léger (succès clair).
                  : const Color(0xFFEF4444).withValues(alpha: 0.1), // Si moy < 10 => Fond rougeâtre alerte transparente.
              borderRadius: BorderRadius.circular(14), // Coins lisses.
              border: Border.all( // Dessine un cadre ligne physique tout autour de ce div !
                color: _moyenne >= 10 // Pareil, si >= 10...
                    ? const Color(0xFF10B981).withValues(alpha: 0.3) // Vert émeraude sombre.
                    : const Color(0xFFEF4444).withValues(alpha: 0.3), // Rouge vif sombre.
              ), // Fin trait de contour de boîte de message.
            ), // Fin du style du widget encarté d'état LMD.
            child: Row( // Aligne une icône de pouce ou croix en face de la phrase !
              children: [ // Ses éléments.
                Icon( // Pictogramme de gauche (Check ou Croix).
                  _moyenne >= 10 ? Icons.check_circle_rounded : Icons.cancel_rounded, // Choix du Material icon pertinent et moderne.
                  color: _moyenne >= 10 ? const Color(0xFF10B981) : const Color(0xFFEF4444), // Couleur saturée et non transparente pour contraster avec le fond.
                ), // Fin pictos.
                const SizedBox(width: 10), // Écart avec les mots.
                Expanded( // Pousse la description à remplir l'espace.
                  child: Text( // Phrase de compte rendu à l'étudiant !
                    _moyenne >= 10 // Formule conditionnelle LMD de message d'encouragement/passage.
                        ? 'Félicitations ! Semestre $_selectedSemester validé avec succès.' // Concaténation positive si vrai.
                        : 'Semestre $_selectedSemester non validé. Rattrapage requis.', // Alerte si échec avec invitation à contrôle.
                    style: GoogleFonts.plusJakartaSans( // Typo.
                      fontWeight: FontWeight.w600, // Medium gras.
                      fontSize: 13, // Standard.
                      color: _moyenne >= 10 ? const Color(0xFF10B981) : const Color(0xFFEF4444), // Couleur textuelle raccordée à l'ambiance Succès/Fail.
                    ), // Fin typo bannière.
                  ), // Fin du texte info LMD.
                ), // Fin expansion.
              ], // Fin enfants Row.
            ), // Fin du widget de la Row Status Banner.
          ), // Fin Encadrement Global de la Bannière Alert.
          // ── Subjects Section ── // Zone liste itérative contenant les détails matière par matière sous forme de carte individuelle.
          Padding( // Protection asymétrique gauche / droite d'aération écran.
            padding: const EdgeInsets.symmetric(horizontal: 16), // Aération latérale classique 16px.
            child: Text( // Titre séparateur de domaine d'interface de résultats LMD !
              'Résultats par matière', // Section texte en dur.
              style: GoogleFonts.plusJakartaSans( // Typographie du header section liste.
                fontWeight: FontWeight.w800, // Epais.
                fontSize: 15, // Grand, visible de loin mais moins que la note.
                color: AppColors.mainText(context), // Sensible au thème global d'interface d'OS de l'appareil smartphone.
              ), // Fin config style header section.
            ), // Fin widget du texte de rupture.
          ), // Fin Padding du Titre.
          const SizedBox(height: 10), // Décalage visuel aéré entre le grand titre et les résultats !
          ...displayedSubjects.map((s) => _SubjectCard(subject: s, surface: surface, context: context)), // Astuce puissante Dart `...` (Spread operator) : Itère avec .map la variable filtrée des matières de l'étudiant et injecte séquentiellement de toutes pièces des blocs graphiques encapsulés `_SubjectCard` remplis de données !
          if (_subjects.length > 3) // Logique Conditionnelle : On N'AFFICHE CE BOUTON que si le semestre concerné contient plus de 3 modules dans l'API ! (Le bouton ne sert à rien si tout rentre).
            Padding( // Unité de confort spatial pour encadrer le widget Bouton.
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), // Marges modérées.
              child: GestureDetector( // Capture les pressions tactiles des doigts sur toute la zone pour une très bonne UX !
                onTap: () => setState(() => _showAllSubjects = !_showAllSubjects), // Interaction : si on clique dessus, on inverse l'état booléen global "_showAllSubjects" dans toute la mémoire de l'écran, ce qui déclenchera un rebattage entier du visuel avec plus ou moins de données affichées (Spread Operator ci-dessus recalculé).
                child: Container( // Englobe physiquement le bouton cliquable au look unique.
                  width: double.infinity, // Force le bloc de bouton à s'étendre au maximum sur toute la largeur de son parent (pour une large zone de Touch Point / Clic de validation pour les pouces distraits).
                  padding: const EdgeInsets.symmetric(vertical: 13), // Hauteur large très accessible sur iPhone/Android.
                  decoration: BoxDecoration( // Mise en forme cosmétique du widget Bouton.
                    color: accent.withValues(alpha: 0.08), // Orange ISET décoloré quasi vide (Pastel doux UI).
                    borderRadius: BorderRadius.circular(14), // Coins ronds "Apple Style".
                    border: Border.all(color: accent.withValues(alpha: 0.2)), // Léger halo au trait fin et un peu plus opaque pour mieux délimiter la zone de bouton.
                  ), // Fin de déco du conteneur.
                  child: Row( // Composants mis sur l'axe central (Horizontaux) dans le bloc extensible "Voir Plus".
                    mainAxisAlignment: MainAxisAlignment.center, // Centrage absolu au milieu du container.
                    children: [ // Les acteurs : flèche + mot.
                      Icon( // Pictogramme descriptif.
                        _showAllSubjects ? Icons.expand_less_rounded : Icons.expand_more_rounded, // Si ouvert, flèche en haut. Si caché, flèche en bas incitative.
                        color: accent, // Orange Iset Sisi standard colorant le V de la flèche.
                        size: 20, // Grandeur médium.
                      ), // Fin Icône "Voir plus".
                      const SizedBox(width: 6), // Écart avec les mots de commande du bouton dynamique !
                      Text( // Bouton Action Mot-Clé Principal et conditionnel LMD UI.
                        _showAllSubjects // Ternaire : Déploiement Actif ?
                            ? 'Afficher moins' // Si oui, propose la rétractation simple ("Voir Moins").
                            : 'Voir les ${_subjects.length - 3} autres matières', // Si non, calcule mathématiquement la différence de cours cachés par l'accordéon en temps réel !
                        style: GoogleFonts.plusJakartaSans( // Typographie Action Bouton.
                          fontWeight: FontWeight.w700, // Medium Gras, action visible.
                          fontSize: 13, // Taille de texte normale.
                          color: accent, // S'intègre par l'orange.
                        ), // Fin d'options lettrage du Bouton UI final.
                      ), // Fin libellé de l'action Accordéon UX Liste de modules de cours complets ISET SISI.
                    ], // Fin du set d'enfants visuels du composant Voir Plus / Voir Moins.
  ), // Fin structure ligne.
                ), // Fin conteneur décoratif.
              ), // Fin zone de détection de clics (bouton).
            ), // Fin du padding du bouton "Voir Plus".
          const SizedBox(height: 80), // Marge blanche géante à la fin de l'écran pour permettre de scroller bien au-delà du bouton et de ne pas être gêné par les barres de navigation systèmes tactiles OS ou SafeArea !
        ], // Fin enfants liste UI.
      ), // Fin body défilant !
    ); // Fin du scaffold !
  } // Fin Build.

  Widget _statRow(BuildContext context, String label, String value, Color color) { // Sous-widget réutilisable générant une ligne statistique.
    return Column( // Alignement vertical propre au bloc de droite.
      crossAxisAlignment: CrossAxisAlignment.start, // Libellés collés à gauche.
      children: [ // Textes.
        Text( // Étiquette.
          label, // Mot passé en argument.
          style: GoogleFonts.plusJakartaSans( // Typo standard.
            fontSize: 10, // Petit texte de légende.
            color: AppColors.mutedText(context), // Gris ou translucide.
            fontWeight: FontWeight.w600, // Demi-gras.
            letterSpacing: 0.8, // Lisibilité.
          ), // Fin style légende.
        ), // Fin text label.
        Text( // Valeur de la donnée.
          value, // Chaîne de caractères.
          style: GoogleFonts.plusJakartaSans( // Typo d'accentuation.
            fontSize: 15, // Plus gros.
            fontWeight: FontWeight.w800, // Épais pour contraster.
            color: color, // Couleur custom passée en paramètre pour respecter le thème de l'info.
          ), // Fin style valeur.
        ), // Fin texte valeur.
      ], // Fin colonne mini.
    ); // Fin retour widget stat.
  } // Fin _statRow.

  String _getMention(double m) { // Méthode de calcul textuel globale des mentions LMD.
    if (m >= 16) return 'Très Bien'; // Au dessus de 16 = Très bien.
    if (m >= 14) return 'Bien'; // Plus de 14.
    if (m >= 12) return 'Assez Bien'; // Plus de 12.
    if (m >= 10) return 'Passable'; // Juste à la moyenne.
    return 'Non Validé'; // Cas de la session de contrôle.
  } // Fin méthode string.

  Color _getMentionColor(double m) { // Méthode associée d'attribution colorimétrique ISET.
    if (m >= 16) return const Color(0xFF10B981); // Emerald de Tailwind pour très bonne note.
    if (m >= 14) return const Color(0xFF3B82F6); // Blue de Tailwind pour bonne note.
    if (m >= 12) return const Color(0xFFF59E0B); // Amber de Tailwind pour moyenne correcte.
    if (m >= 10) return const Color(0xFF8B5CF6); // Purple pour succès de justesse.
    return const Color(0xFFEF4444); // Red pour alerte.
  } // Fin méthode Color.

  void _showShareDialog(BuildContext context) { // Ouvre un menu tiroir au bas de l'écran pour l'export.
    showModalBottomSheet( // Fonction native Flutter de "BottomSheet".
      context: context, // Contexte UI.
      backgroundColor: Colors.transparent, // Fond transparent pour arrondir le haut du panel.
      builder: (_) => Container( // Construction du tiroir visuel.
        decoration: BoxDecoration( // Encapsulation esthétique.
          color: AppColors.cardBg(context), // Couleur de fond selon le thème.
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), // Gros arrondis sur le dessus du panneau de partage.
        ), // Fin de déco du menu.
        padding: const EdgeInsets.all(24), // Marges aérées.
        child: Column( // Colonne d'options.
          mainAxisSize: MainAxisSize.min, // N'occupe que la hauteur nécessaire (ne remplit pas l'écran).
          children: [ // Les éléments du panneau.
            Container( // La petite barre grise au sommet ("Handle").
              width: 36, // Largeur courte.
              height: 4, // Très fine.
              decoration: BoxDecoration( // Stylisation.
                color: AppColors.mutedText(context).withValues(alpha: 0.3), // Gris neutre et translucide.
                borderRadius: BorderRadius.circular(2), // Bouts arrondis de la poignée.
              ), // Fin déco poignée.
            ), // Fin poignée visuelle de glissement.
            const SizedBox(height: 20), // Écart avec le titre de menu.
            Text('Exporter le Relevé', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 17)), // Gros titre du menu de partage.
            const SizedBox(height: 16), // Aération des listes.
            _exportOption(context, Icons.picture_as_pdf_rounded, 'Télécharger en PDF', const Color(0xFFEF4444)), // Option 1 : Export document complet au format A4.
            const SizedBox(height: 10), // Écart.
            _exportOption(context, Icons.image_rounded, 'Enregistrer comme Image', const Color(0xFF3B82F6)), // Option 2 : Screenshot de la carte de note et galerie photo.
            const SizedBox(height: 10), // Écart.
            _exportOption(context, Icons.share_rounded, 'Partager', const Color(0xFF10B981)), // Option 3 : Envoi système via WhatsApp, Mail, etc.
            const SizedBox(height: 20), // Vide de bas de tiroir pour la zone sûre (boutons de navigation OS).
          ], // Fin layout tiroir.
        ), // Fin de widget colonne options.
      ), // Fin conteneur principal du menu Modal.
    ); // Exécution de la BottomSheet.
  } // Fin méthode d'ouverture.

  Widget _exportOption(BuildContext context, IconData icon, String label, Color color) { // Sous-composant visuel de génération d'un bouton d'export du tiroir.
    return GestureDetector( // Rends l'élément interactif.
      onTap: () => Navigator.pop(context), // Pour l'instant ferme le menu (stub de fonctionnalité en attente des plugins d'export).
      child: Container( // Cadre d'un bouton de la liste.
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), // Belle hauteur de cliquabilité "Tap Target".
        decoration: BoxDecoration( // Bordures et background d'action.
          color: color.withValues(alpha: 0.08), // Réutilise la couleur passée (rouge, bleu, vert) avec très forte dilution pour un effet pastel soigné.
          borderRadius: BorderRadius.circular(14), // Coins modernes ronds.
        ), // Fin décoration bouton action.
        child: Row( // Aligne l'icône et le label du bouton.
          children: [ // Les éléments de cette ligne.
            Icon(icon, color: color, size: 22), // Le pictogramme correspondant à l'action.
            const SizedBox(width: 12), // Décalage avec texte.
            Text(label, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.mainText(context))), // Label "PDF", "Share", etc, écrit en fort et sombre.
          ], // Fin de la ligne d'un bouton d'export.
        ), // Fin agencement ligne.
      ), // Fin conteneur cliquable individuel.
    ); // Fin de la mécanique de détection.
  } // Fin du helper d'option UI.
} // Fin complète de la State Class de délibération.

// ─── Subject Card ───────────────────────────────────────────────────────────── // Section isolée gérant les cartes spécifiques d'affichage de matière avec menu extensible.

class _SubjectCard extends StatefulWidget { // Composant enfant, nécessitant son propre état pour savoir s'il est "ouvert" (accordéon des détails TP, Examen, etc.).
  final SubjectResult subject; // Données du module passées par paramètre.
  final Color surface; // Fond du parent pour s'y conformer.
  final BuildContext context; // Le contexte principal de l'arbre global pour la réactivité au thème.

  const _SubjectCard({required this.subject, required this.surface, required this.context}); // Initialisateur de tuile de matière.

  @override // Annotation conventionnelle.
  State<_SubjectCard> createState() => _SubjectCardState(); // Crée l'état persistant de la tuile.
} // Fin définition tuile widget.

class _SubjectCardState extends State<_SubjectCard> { // Gestion des données temporelles/interactions de l'accordéon matière.
  bool _expanded = false; // Par défaut, la matière est condensée, n'affichant que sa moyenne (vrai/faux).

  @override // Surcharge standard Flutter.
  Widget build(BuildContext context) { // Boucle de rendu de la carte unité de matière.
    final s = widget.subject; // Raccourci vers les données du constructeur parent.

    return GestureDetector( // Détection de l'action de l'utilisateur sur toute la surface de la carte pour faire de grandes Hitboxes.
      onTap: () => setState(() => _expanded = !_expanded), // Inversion du booléen d'expansion qui provoque un redraw dynamique (setState).
      child: AnimatedContainer( // Conteneur calculant tout seul des transitions de taille pour l'ouverture.
        duration: const Duration(milliseconds: 300), // La glissade vers le bas prendra 0.3s.
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10), // Évite de s'étaler sur les bords gauche/droite et pousse l'élément d'en bas.
        decoration: BoxDecoration( // Enveloppe de style.
          color: widget.surface, // Background "Surface" (Blanc pur ou DarkGrey).
          borderRadius: BorderRadius.circular(16), // Arrondi standard du projet.
          border: Border.all( // Un liseret est dessiné tout autour.
            color: s.mentionColor.withValues(alpha: 0.2), // Il prend subtilement la couleur de la mention (vert, rouge...).
            width: 1.2, // Épaisseur légère de trait pour fermer la carte.
          ), // Fin contour.
          boxShadow: [ // Ombre pour décoller la matière de l'arrière-plan de la page de la liste.
            BoxShadow( // Paramétrage ombre.
              color: s.mentionColor.withValues(alpha: 0.06), // Ombre très très douce de la couleur du résultat (vert halo ou rouge halo).
              blurRadius: 10, // Ombre dispersée largement.
              offset: const Offset(0, 4), // Orientée en biais vers le bas.
            ), // Fin ombrage propre à la note.
          ], // Fin liste d'effets visuels.
        ), // Fin définition cadre de carte.
        child: Padding( // Coussin protégeant les écrits des bords de carte.
          padding: const EdgeInsets.all(14), // Valeur uniforme de 14.
          child: Column( // Les éléments s'empilent verticalement à l'intérieur.
            children: [ // Trois parties : Info Principale -> Barre de progression -> [Optionnel] Détails internes.
              Row( // Haut de carte avec les données de base de la matière.
                children: [ // Bloc horizontal.
                  Container( // Petite bulle du Code Module.
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), // Dimensionnement.
                    decoration: BoxDecoration( // Coloration pastelle.
                      color: s.mentionColor.withValues(alpha: 0.1), // Raccord avec la note.
                      borderRadius: BorderRadius.circular(8), // Capsule.
                    ), // Fin bloc du Code.
                    child: Text( // Ex: "M101".
                      s.code, // La donnée venant de la Map.
                      style: GoogleFonts.plusJakartaSans( // Typo.
                        fontSize: 10, // Minuscule technique.
                        fontWeight: FontWeight.w800, // Epais.
                        color: s.mentionColor, // Couleur contrastée de texte.
                      ), // Fin mise en forme du code matière.
                    ), // Fin écriture.
                  ), // Fin du Badge gauche.
                  const SizedBox(width: 10), // Aération avec le nom.
                  Expanded( // Autorise le nom de la matière à prendre un maximum d'espace et repousser la note finale à droite.
                    child: Text( // Nom de l'Unité d'Enseignement.
                      s.name, // Ex: "Développement Mobile Cross-Platform".
                      style: GoogleFonts.plusJakartaSans( // Typo textuelle.
                        fontWeight: FontWeight.w700, // Forte graisse de titrage.
                        fontSize: 13, // Standard de lecture.
                        color: AppColors.mainText(context), // Adaptatif Nuit/Jour.
                      ), // Fin configuration police.
                      maxLines: 2, // Si le nom est un grand paragraphe, il sera tronqué à 2 lignes.
                      overflow: TextOverflow.ellipsis, // Affichera "..." pour marquer la coupe si le texte est énorme.
                    ), // Fin nom matière.
                  ), // Fin extension flex.
                  const SizedBox(width: 8), // Repousse de l'affichage de la note.
                  Column( // Pile affichant la Moyenne en grand et le petit pillule "Mention" en dessous.
                    crossAxisAlignment: CrossAxisAlignment.end, // Aligné sur le mur de droite parfait.
                    children: [ // Les éléments de cette pile de résultat.
                      Text( // Moyenne (ex: 15.50).
                        s.moyenne.toStringAsFixed(2), // Conversion en décimales fixes formatées.
                        style: GoogleFonts.plusJakartaSans( // Choix police et poids visuel intense.
                          fontSize: 18, // Grosse écriture.
                          fontWeight: FontWeight.w900, // Extra-Black font pour que ce soit la première chose que l'œil accroche.
                          color: s.mentionColor, // Directement colorisé en fonction du succès du module.
                        ), // Fin config note.
                      ), // Fin texte note moyenne.
                      Container( // Pillule en dessous de la note.
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), // Minimale.
                        decoration: BoxDecoration( // Bordure.
                          color: s.mentionColor.withValues(alpha: 0.1), // Transparence extrême pastel.
                          borderRadius: BorderRadius.circular(6), // Boutons anglés.
                        ), // Fin déco pillule mention.
                        child: Text( // Label qualifiant.
                          s.mention, // "Bien", "Passable", etc...
                          style: GoogleFonts.plusJakartaSans( // Typo correspondante en italique virtuel ou petit tag.
                            fontSize: 9, // Mini taille informative (ne vole pas l'attention à la note).
                            fontWeight: FontWeight.w700, // Solide.
                            color: s.mentionColor, // Texte clair-foncé raccord avec son propre fond.
                          ), // Fin typographie de la pilule mention.
                        ), // Fin texte de la mention.
                      ), // Fin composant visuel Pillule de résultat.
                    ], // Fin des lignes du bloc résultat droit.
                  ), // Fin colonne droite.
                ], // Fin des widgets de la première ligne visible fermée.
              ), // Fin bandeau primaire d'info.
              // Progress bar // Indicateur linéaire simulant "sur 20".
              const SizedBox(height: 10), // Écartement avec le bloc du haut.
              ClipRRect( // Masque anti-débordement pour empêcher la barre de sortir des coins arrondis.
                borderRadius: BorderRadius.circular(4), // Force un léger biseautage sur les bouts de la jauge.
                child: LinearProgressIndicator( // Widget natif Flutter de jauge.
                  value: s.moyenne / 20, // Calcule un pourcentage brut entre 0.0 et 1.0 (ex: 10/20 donne 0.5 soit 50% de remplissage).
                  backgroundColor: s.mentionColor.withValues(alpha: 0.1), // Tracé inactif pâle (partie non remplie des 20).
                  valueColor: AlwaysStoppedAnimation<Color>(s.mentionColor), // Couleur de la ligne de progrès vivante.
                  minHeight: 4, // Épaisseur de la ligne très discrète sur le mobile.
                ), // Fin de création jauge.
              ), // Fin du Clipping et de la progress bar.
              // Expanded details // Section conditionnelle n'existant dans le widget Tree que si `_expanded` est actif (vrai) après un Tap !
              if (_expanded) ...[ // Opérateur Spread pour conditionnellement étaler cette liste de widgets cachés.
                const SizedBox(height: 14), // Espacement entre la barre et les nouvelles infos internes ajoutées au DOM virtuel.
                Container( // Zone d'assombrissement/surbrillance "renfoncement".
                  padding: const EdgeInsets.all(12), // Protège le texte inséré en expansion.
                  decoration: BoxDecoration( // Créé un pseudo "encart".
                    color: AppColors.scaffoldBg(context), // Fond différent de la carte globale (produisant l'effet creusé pour le regard).
                    borderRadius: BorderRadius.circular(10), // Arêtes douces.
                  ), // Fin de déco du renfoncement.
                  child: Column( // Colonne regroupant les lignes d'info sur les partiels.
                    children: [ // Les lignes "sous-notes".
                      _noteRow('Contrôle Continu (20%)', s.noteCC, context), // Helper générant la ligne de text pour le "CC".
                      if (s.noteTP > 0) _noteRow('Travaux Pratiques (30%)', s.noteTP, context), // Exclut la ligne TP si le cours est uniquement théorique, évitant l'encombrement par des 0 et des labels inutiles.
                      _noteRow('Examen Final (50%)', s.noteExam, context), // Helper générant la ligne avec le score du partiel de fin de semestre à fort co-efficient.
                      const Divider(height: 16), // Un fin trait de césure avant de changer de sémantique (Séparation notes et métadonnée administrative).
                      _noteRow('Coefficient', s.coefficient, context, isCoeff: true), // Réutilise intelligemment _noteRow mais avec l'option isCoeff à true pour ne pas formater comme "/ 20".
                    ], // Fin lignes de détail "Cachées".
                  ), // Fin de pile d'information approfondie sur le calcul LMD.
                ), // Fin du bloc grisé d'expansion !
              ], // Fin if Spread Operator magique.
              Row( // Dernière rangée incrustée pour offrir un retour visuel à l'utilisateur sur la fonctionnalité.
                mainAxisAlignment: MainAxisAlignment.center, // Centrage absolu au milieu de la largeur carte.
                children: [ // Icône chevron indicatrice avec texte "Masquer/Détails".
                  Icon( // Pictogramme.
                    _expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, // Flèche Haut si déplié pour inciter à rentrer, Flèche bas pour faire l'inverse.
                    size: 16, // Mini flèche subtile pour ne pas polluer.
                    color: AppColors.mutedText(context), // Discret.
                  ), // Fin affichage flèche.
                  Text( // Mot-clé.
                    _expanded ? 'Masquer' : 'Détails', // Indique textuellement l'action attendue sur ce point cliquable (qui est en fait toute la tuile).
                    style: GoogleFonts.plusJakartaSans( // Typo légère d'UI.
                      fontSize: 11, // Taille infime.
                      color: AppColors.mutedText(context), // Couleur effacée/sourde.
                    ), // Fin style.
                  ), // Fin texte indicatif toggle.
                ], // Fin enfants Row Toggle.
              ), // Fin du bouton bas de carte "Cliquable".
            ], // Fin de la colonne englobant la structure entière de la SubjectCard UI.
          ), // Fin agencement parent carte matière.
        ), // Fin bordure protectrice.
      ), // Fin fondement physique et transitionnel.
    ); // Fin et envoi du widget tuile à la page principale.
  } // Fin méthode Build _SubjectCard.

  Widget _noteRow(String label, double value, BuildContext context, {bool isCoeff = false}) { // Générateur de ligne de détail interne "Texte à gauche / Chiffre à droite" utilisé 3 à 4 fois par matière.
    return Padding( // Coussin vertical autour de la ligne.
      padding: const EdgeInsets.symmetric(vertical: 3), // Écarte l'une de l'autre de 6px en tout.
      child: Row( // Les met sur un plan horizontal.
        mainAxisAlignment: MainAxisAlignment.spaceBetween, // Envoie le nom au point Zéro (Gauche) et le score au maximum (Droite).
        children: [ // Les deux protagonistes textuels.
          Text(label, style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.mutedText(context))), // "Examen Final" en gris et en petit.
          Text( // Le chiffre du résultat (Ex: 14.5).
            isCoeff ? value.toStringAsFixed(0) : '${value.toStringAsFixed(1)} / 20', // Si "isCoeff" est activé (Ex: coefficient = 3) on arrondit et supprime '/ 20'. Sinon on garde juste une décimale pour clarifier (Ex: "14.5 / 20").
            style: GoogleFonts.plusJakartaSans( // Style d'accentuation en gras pour faciliter le scanning par l'œil étudiant des zones cruciales de sa délibération.
              fontWeight: FontWeight.w700, // Forte graisse.
              fontSize: 12, // Légèrement plus grand que le label de gauche pour marquer la hiérarchie visuelle.
              color: AppColors.mainText(context), // Couleur contrastante, bien noire en jour, bien blanche en nuit.
            ), // Fin configuration graphique du score individuel détaillé et parsé.
          ), // Fin texte score LMD.
        ], // Fin enfants de la row interne.
      ), // Fin architecture.
    ); // Fin retour widget d'aide UI modulaire.
  } // Fin _noteRow Builder.
} // Clôture absolue de la logique de carte matière.

// ─── Gauge Painter ──────────────────────────────────────────────────────────── // Dernier compartiment du code (dessin à bas niveau pour l'aspect de performance graphique et vectoriel natif de la jauge circulaire).

class _GaugePainter extends CustomPainter { // Héritier CustomPainter de Flutter (dessine avec les GPU).
  final double progress; // Pousse l'aiguille de 0 à un ratio, injecté par le parent "AnimatedBuilder".
  final bool isDark; // Paramètre la luminosité des arcs par défauts de la base.
  final Color color; // S'occupe de la peinture (orange par défaut défini plus haut, parfois vert ou rouge selon).

  _GaugePainter({required this.progress, required this.isDark, required this.color}); // Constructeur requérant la transmission instantanée de ces données pour pouvoir repeindre à chaque "frame".

  @override // Substitution du dessinateur système vers notre logique trigonométrique vectorielle native bas niveau de l'AppISET Sisi.
  void paint(Canvas canvas, Size size) { // Le Canvas est l'objet peintre, Size est la taille dévolue par SizedBox parent (130x130).
    final center = Offset(size.width / 2, size.height / 2); // Détermine le centre absolu (X, Y) comme pivot géométrique.
    final radius = math.min(size.width, size.height) / 2 - 8; // Le rayon du cercle parfait (déduit l'espace du trait pour éviter de cropper le cercle au pixel limite du layout widget Flutter).

    final bgPaint = Paint() // Définition du stylo (Pinceau d'Arrière Plan de la trace de jauge circulaire 0 à 100%).
      ..color = color.withValues(alpha: 0.1) // Couche transparente et faible en opacité pour marquer un chemin inactif.
      ..style = PaintingStyle.stroke // Uniquement les contours (vide à l'intérieur, sinon c'est un fromage ou un camembert, on veut un "Donut").
      ..strokeWidth = 10 // Pinceau de 10 pixels de large. Épais mais design (UX moderne).
      ..strokeCap = StrokeCap.round; // Les terminaisons de la trace "Stroke" seront parfaitement sphériques (bouts arrondis) au lieu de carrés francs industriels.

    final fgPaint = Paint() // Pinceau "Foreground" de premier plan pour dessiner le pourcentage de note en surimpression par-dessus le tracé précédent !
      ..color = color // Pinceau de teinte pure (Orange/TileOrange AppColors) à forte opacité 100%.
      ..style = PaintingStyle.stroke // Identique, seulement en tracé linéaire.
      ..strokeWidth = 10 // Pinceau tout aussi épais.
      ..strokeCap = StrokeCap.round; // Identique (StrokeCap.round => extrémités semi-circulaires lisses).

    canvas.drawCircle(center, radius, bgPaint); // Étape 1 : Le peintre trace l'anneau de base inerte et complet (le 20/20 non-acquis) de couleur grise à l'instant T.
    canvas.drawArc( // Étape 2 : Le peintre superpose son second tracé sur l'arc proportionnel en fonction de "Progress" passé comme variable Mathématique de type Double (Flottante), de 0 à la Note obtenue pondérée !
      Rect.fromCircle(center: center, radius: radius), // Calcule la bounding-box du cercle précédent par un rectangle parfait l'englobant, permettant de dessiner dessus !
      -math.pi / 2, // "StartAngle". Position de départ du pinceau (démarre en Haut, Midi sur une horloge = -90° ou -Pi/2 en Radians standards Trigonométriques pour un repère cartésien non-inversé !).
      2 * math.pi * progress, // "SweepAngle". Formule calculant l'arc à peindre en radian (Circonférence absolue "2 Pi" X le pourcentage partiel d'avancée "Progress" comme la moyenne obtenue).
      false, // "UseCenter". Si "True", les tracés convergeraient vers le point mort du "Center" (Faisant une pointe de Pizza/PacMan !). On veut un Donut, donc faux !
      fgPaint, // Application physique finale du stylet Foreground paramétré juste au-dessus sur cette passe spécifique en cours du Frame Rate de l'application ! (Colorisée en solide).
    ); // Fin de l'appel bas niveau sur GPU !
  } // Clôture du bloc "Paint" et nettoyage de la Frame de l'Animation Controller par le garbage collector.

  @override // Informe le système que l'on manipule le moteur de ré-évaluation graphique de Dart VM pour des optimisations temporelles profondes et d'efficacité de l'arbre et du CPU Mobile.
  bool shouldRepaint(_GaugePainter old) => old.progress != progress; // L'intelligence économique Flutter : Ne gaspille aucune batterie ni cycle CPU si le chiffre reçu est strictement identique au millième près à l'ancien _GaugePainter rendu sur le mobile. Le recalcul visuel ne se déclenche que pendant les changements réels d'animation ou switch de semestres (T>T-1 != 0) !
} // Fin finale et fermeture de notre implémentation CustomPainter de Flutter.
