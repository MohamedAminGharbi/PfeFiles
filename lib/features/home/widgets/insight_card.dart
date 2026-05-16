import 'dart:async'; // Bibliothèque pour gérer les timers et asynchronisme.
import 'package:flutter/material.dart'; // Outils visuels Flutter.
import 'package:easy_localization/easy_localization.dart'; // Outil de traduction/localisation.
import 'package:shared_preferences/shared_preferences.dart'; // Accès au stockage local (préférences).
import '../../../core/theme/app_colors.dart'; // Thème centralisé.
import '../../../core/services/api_service.dart'; // Service d'appels API.

/// Dynamic InsightCard — fetches the student's live schedule and displays // Documentation : Carte dynamique, charge l'emploi du temps de l'étudiant
/// the next upcoming class, its time, and a live countdown timer. // Documentation : et affiche le prochain cours, son heure, et un compte à rebours.
class InsightCard extends StatefulWidget { // Widget avec état pour gérer le compte à rebours.
  const InsightCard({super.key}); // Constructeur.

  @override // Surcharge création état.
  State<InsightCard> createState() => _InsightCardState(); // Crée l'état mutable.
} // Fin classe widget.

class _InsightCardState extends State<InsightCard> { // Classe contenant l'état.
  // Schedule data // Données d'emploi du temps.
  List<dynamic> _todaySlots = []; // Liste des créneaux.
  Map<String, dynamic>? _nextClass; // Dictionnaire représentant le prochain cours.
  bool _loading = true; // Indicateur de chargement initialisé à vrai.
  bool _noSchedule = false; // Indicateur d'absence d'emploi du temps.

  // Live countdown // Gestion du temps.
  Timer? _ticker; // Objet timer pour mise à jour périodique.
  Duration _timeLeft = Duration.zero; // Temps restant.
  bool _inProgress = false; // Vrai si le cours est actuellement en cours.

  // Day mapping — matches DB values // Correspondance des jours avec la base de données.
  final List<String> _dayKeys = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']; // Liste des jours abrégés en anglais.

  @override // Initialisation.
  void initState() { // Appelé à la création du widget.
    super.initState(); // Appel parent.
    _loadAndCompute(); // Lancement du chargement asynchrone des données.
    // Refresh every minute so time-left stays accurate // Rafraîchit toutes les minutes.
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) { // Création du timer périodique.
      if (mounted) _computeNext(); // Recalcule le cours suivant si le widget est toujours visible.
    }); // Fin timer.
  } // Fin initState.

  @override // Destruction.
  void dispose() { // Appelé quand le widget est retiré de l'arbre.
    _ticker?.cancel(); // Annulation du timer pour éviter les fuites de mémoire.
    super.dispose(); // Appel parent.
  } // Fin dispose.

  Future<void> _loadAndCompute() async { // Fonction pour charger les données API.
    setState(() => _loading = true); // Affiche le spinner.
    try { // Essaie d'exécuter.
      final prefs = await SharedPreferences.getInstance(); // Charge les préférences.
      final classe = prefs.getString('user_classe') ?? ''; // Récupère la classe de l'étudiant.
      if (classe.isEmpty) { // Si aucune classe n'est assignée.
        if (mounted) setState(() { _loading = false; _noSchedule = true; }); // Stoppe le chargement et affiche l'état vide.
        return; // Quitte.
      } // Fin condition.
      final schedule = await ApiService.getSchedule(classe); // Appel API pour récupérer l'emploi du temps de cette classe.
      if (mounted) { // Vérifie si le widget existe toujours après l'appel réseau.
        _todaySlots = schedule; // Stocke la liste.
        _computeNext(); // Calcule le temps et le cours pertinent.
        setState(() => _loading = false); // Termine le chargement visuel.
      } // Fin if mounted.
    } catch (_) { // Erreur réseau ou parsing.
      if (mounted) setState(() { _loading = false; _noSchedule = true; }); // Considère qu'il n'y a pas d'emploi du temps.
    } // Fin catch.
  } // Fin de chargement.

  void _computeNext() { // Fonction analytique déterminant le prochain cours.
    if (_todaySlots.isEmpty) { // Si aucun créneau trouvé dans la semaine entière.
      setState(() { _noSchedule = true; _nextClass = null; }); // État vide.
      return; // Quitte.
    } // Fin if.

    final now = DateTime.now(); // Heure actuelle.
    // Today's short day key e.g. "Mon" // Clé du jour courant.
    final todayKey = _dayKeys[now.weekday - 1 < _dayKeys.length // Gestion du dimanche (index débordant).
        ? now.weekday - 1 // Récupère le bon jour (Lundi = 0).
        : _dayKeys.length - 1]; // Fallback au samedi si dimanche.

    // Get today's slots sorted by start_time // Trie les cours du jour par heure de début.
    final todayClasses = _todaySlots // Depuis tout l'emploi du temps.
        .where((s) => s['day_of_week'] == todayKey) // Filtre pour aujourd'hui.
        .toList() // Convertit en liste locale.
      ..sort((a, b) => (a['start_time'] as String) // Trie ascendant.
          .compareTo(b['start_time'] as String)); // Compare les chaînes "HH:MM".

    // Find first class that starts or is currently in progress // Recherche le cours en cours ou à venir.
    Map<String, dynamic>? found; // Variable stockant le cours trouvé.
    bool inProgress = false; // Variable booléenne d'état.

    for (final slot in todayClasses) { // Boucle sur les cours d'aujourd'hui.
      final start = _parseTime(slot['start_time'] ?? '00:00'); // Convertit chaîne en tuple d'heure.
      final end   = _parseTime(slot['end_time']   ?? '00:00'); // Convertit fin.

      final startDt = DateTime(now.year, now.month, now.day, start.$1, start.$2); // Objet Date complet pour le début.
      final endDt   = DateTime(now.year, now.month, now.day, end.$1,   end.$2); // Objet Date complet pour la fin.

      if (now.isBefore(endDt)) { // Si l'heure actuelle est avant la fin de ce cours.
        found = slot; // C'est notre cible.
        inProgress = now.isAfter(startDt); // Est-il déjà commencé ?
        break; // Stoppe la boucle.
      } // Fin if.
    } // Fin boucle.

    // If nothing left today, look at tomorrow // Si tous les cours d'aujourd'hui sont terminés, on cherche demain.
    if (found == null) { // Si cible non trouvée.
      final tomorrowKey = _dayKeys[now.weekday % _dayKeys.length]; // Récupère le jour suivant circulairement.
      final tomorrowClasses = _todaySlots // Extrait l'emploi du temps de demain.
          .where((s) => s['day_of_week'] == tomorrowKey) // Filtre.
          .toList() // Liste.
        ..sort((a, b) => (a['start_time'] as String) // Trie.
            .compareTo(b['start_time'] as String)); // Trie par heure.
      if (tomorrowClasses.isNotEmpty) { // S'il y a cours demain.
        found = tomorrowClasses.first; // Prend le premier cours du matin.
        inProgress = false; // Il n'est évidemment pas en cours.
      } // Fin condition.
    } // Fin recherche demain.

    if (found == null) { // Si aucun cours aujourd'hui et aucun demain.
      setState(() { _nextClass = null; _noSchedule = true; }); // Met l'affichage en pause/vide.
      return; // Fin.
    } // Fin if found null.

    // Calculate time left until start (or until end if in progress) // Calcule la durée restante.
    final dayKey = found['day_of_week'] as String; // Jour du cours trouvé.
    final int dayOffset = _dayKeys.indexOf(dayKey) - (now.weekday - 1); // Différence de jours par rapport à aujourd'hui.
    final targetBase = now.add(Duration(days: dayOffset)); // Crée une date pointant vers le bon jour.

    final timePart = inProgress // Selon l'état.
        ? _parseTime(found['end_time'] ?? '00:00') // On compte jusqu'à la fin.
        : _parseTime(found['start_time'] ?? '00:00'); // On compte jusqu'au début.

    final targetDt = DateTime( // Date complète ciblée.
      targetBase.year, targetBase.month, targetBase.day, // Garde Y/M/D.
      timePart.$1, timePart.$2, // Injecte Heure et Minute.
    ); // Fin date.

    final diff = targetDt.difference(now); // Calcule l'intervalle de temps.

    setState(() { // Met à jour l'état de l'UI.
      _nextClass  = found; // Le cours cible.
      _timeLeft   = diff.isNegative ? Duration.zero : diff; // Évite les temps négatifs résiduels.
      _inProgress = inProgress; // L'état d'avancement.
      _noSchedule = false; // Il y a bien un événement.
    }); // Fin SetState.
  } // Fin méthode calcul.

  (int, int) _parseTime(String t) { // Helper : convertit "08:30" en (8, 30).
    final parts = t.split(':'); // Sépare heures et minutes.
    return (int.tryParse(parts[0]) ?? 0, int.tryParse(parts[1]) ?? 0); // Retourne un record de deux entiers sécurisé.
  } // Fin parser.

  String _formatDuration(Duration d) { // Helper : crée une chaîne lisible de la durée.
    if (d.inHours >= 1) return '${d.inHours}h ${d.inMinutes.remainder(60)}min'; // Affiche heures et minutes si >= 1h.
    return '${d.inMinutes}min'; // Affiche seulement minutes sinon.
  } // Fin formateur.

  @override // Build UI.
  Widget build(BuildContext context) { // Fonction de rendu.
    final isDark = Theme.of(context).brightness == Brightness.dark; // Vérifie le thème.
    final bg     = isDark ? AppColors.darkSurface : AppColors.navy; // Couleur de fond principale de la carte.
    final shadow = isDark // Couleur de l'ombre adaptée au mode clair/sombre.
        ? Colors.black.withValues(alpha: 0.4) // Noir semi-transparent.
        : AppColors.navy.withValues(alpha: 0.2); // Bleu marine transparent.

    return AnimatedContainer( // Conteneur avec transition.
      duration: const Duration(milliseconds: 350), // Durée du changement de mode.
      curve: Curves.easeInOutCubic, // Courbe visuelle.
      width: double.infinity, // Largeur maximale.
      padding: const EdgeInsets.all(24), // Marges internes généreuses.
      decoration: BoxDecoration( // Dessin du fond.
        color: bg, // Applique fond.
        borderRadius: BorderRadius.circular(28), // Coins très ronds.
        border: isDark ? Border.all(color: AppColors.darkDivider, width: 1) : null, // Bordure seulement de nuit.
        boxShadow: [BoxShadow(color: shadow, blurRadius: 20, offset: const Offset(0, 10))], // Effet de flottaison.
      ), // Fin décoration.
      child: _loading // Rendu conditionnel selon l'état.
          ? _buildLoading() // Si chargement API en cours.
          : _noSchedule || _nextClass == null // Si pas de cours à afficher.
              ? _buildNoSchedule() // Affiche le message de repos.
              : _buildNextClass(), // Affiche les infos du cours.
    ); // Fin retour widget.
  } // Fin build principal.

  Widget _buildLoading() { // Widget de chargement.
    return const SizedBox( // Boîte de taille fixe.
      height: 90, // Hauteur forcée pour garder les proportions de la page.
      child: Center( // Centre l'indicateur.
        child: SizedBox( // Limite la taille de l'indicateur circulaire.
          width: 24, height: 24, // Dimensions.
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white54), // Spinner natif blanc transparent.
        ), // Fin child.
      ), // Fin center.
    ); // Fin retour.
  } // Fin fonction chargement.

  Widget _buildNoSchedule() { // Message quand rien n'est prévu.
    return Column( // Dispose verticalement.
      crossAxisAlignment: CrossAxisAlignment.start, // Aligné à gauche.
      children: [ // Textes.
        Text( // Étiquette haute.
          "home.nextClass".tr().toUpperCase(), // "PROCHAIN COURS" via la traduction i18n.
          style: const TextStyle(color: Colors.white60, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold), // Style discret.
        ), // Fin text.
        const SizedBox(height: 16), // Espacement.
        Text("home.noUpcomingClasses".tr(), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)), // "Aucun cours prévu".
        const SizedBox(height: 6), // Petit espace.
        Text("home.enjoyFreeTime".tr(), style: const TextStyle(color: Colors.white60, fontSize: 13)), // "Profitez de votre temps libre".
      ], // Fin colonne.
    ); // Fin retour.
  } // Fin bloc vide.

  Widget _buildNextClass() { // Fonction d'affichage du cours.
    final subject  = _nextClass!['subject']    ?? 'Cours'; // Matière.
    final room     = _nextClass!['room']       ?? '—'; // Salle.
    final start    = _nextClass!['start_time'] ?? ''; // Heure de départ.
    final end      = _nextClass!['end_time']   ?? ''; // Heure de fin.
    final type     = _nextClass!['class_type'] ?? 'Cours'; // Type : TD, TP, Cours.

    final typeColors = { // Dictionnaire associant type de cours et code couleur.
      'Cours': const Color(0xFF3B82F6), // Bleu.
      'TD':    const Color(0xFF10B981), // Vert émeraude.
      'TP':    const Color(0xFFF59E0B), // Orange/Ambre.
    }; // Fin de map de couleurs.
    final typeColor = typeColors[type] ?? const Color(0xFF3B82F6); // Récupère la couleur avec bleu comme fallback.

    return Column( // Alignement du panneau info.
      crossAxisAlignment: CrossAxisAlignment.start, // Justification à gauche.
      children: [ // Les éléments.
        // Label row // Ligne d'étiquettes.
        Row( // Alignement horizontal de badges.
          children: [ // Liste d'enfants.
            Text( // Texte du statut "EN COURS" ou "PROCHAIN COURS".
              (_inProgress ? "home.inProgress".tr() : "home.nextClass".tr()).toUpperCase(), // Logique ternaire avec majuscules et trad.
              style: const TextStyle(color: Colors.white60, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold), // Typographie label.
            ), // Fin text.
            const Spacer(), // Repousse le badge tout à droite.
            // Type badge  (Cours / TD / TP) // Badge du type de classe.
            Container( // Conteneur du badge.
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3), // Marges internes du badge.
              decoration: BoxDecoration( // Visuel du badge.
                color: typeColor.withValues(alpha: 0.25), // Fond coloré mais très transparent.
                borderRadius: BorderRadius.circular(8), // Bords légèrement arrondis.
              ), // Fin de déco.
              child: Text(type, style: TextStyle(color: typeColor, fontSize: 11, fontWeight: FontWeight.bold)), // Texte de type au format coloré.
            ), // Fin du conteneur badge.
          ], // Fin rangée.
        ), // Fin row.

        const SizedBox(height: 12), // Espacement avec le nom du cours.

        // Subject name // Nom du module/matière.
        Text( // Widget de texte principal.
          subject, // La valeur de la matière.
          style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold, height: 1.2), // Gros texte blanc dense.
          maxLines: 2, // Limite d'affichage à deux lignes.
          overflow: TextOverflow.ellipsis, // Points de suspension si trop long.
        ), // Fin texte module.

        const SizedBox(height: 6), // Petit espacement.

        // Room • Time range // Informations de la séance.
        Text( // Affichage salle et plages horaires.
          "$room  •  $start – $end", // Concaténation formatée.
          style: const TextStyle(color: Colors.white70, fontSize: 13), // Texte secondaire clair.
        ), // Fin de description de séance.

        const SizedBox(height: 18), // Espace avec le timer.

        // Time left chip // Puce affichant le compte à rebours dynamique.
        Container( // Boîte de fond visuel.
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7), // Tailles internes.
          decoration: BoxDecoration( // Bordures et fond de la puce.
            color: Colors.white.withValues(alpha: 0.10), // Fond translucide sur base blanche.
            borderRadius: BorderRadius.circular(12), // Arrondi.
          ), // Fin déco.
          child: Row( // Aligne l'icône et le texte.
            mainAxisSize: MainAxisSize.min, // N'occupe que sa taille.
            children: [ // Widgets internes.
              const Icon(Icons.timer_outlined, color: AppColors.accentBlue, size: 15), // Petite icône de chrono bleue.
              const SizedBox(width: 6), // Espace.
              Text( // Le décompte.
                _inProgress // Si déjà en cours.
                    ? "${"home.endsIn".tr()} ${_formatDuration(_timeLeft)}" // Affiche "Se termine dans X min".
                    : "${"home.startsIn".tr()} ${_formatDuration(_timeLeft)}", // Sinon "Commence dans X min".
                style: const TextStyle(color: AppColors.accentBlue, fontSize: 12, fontWeight: FontWeight.bold), // Mots bleus gras pour attirer le regard.
              ), // Fin du texte compte à rebours.
            ], // Fin enfants.
          ), // Fin row.
        ), // Fin de conteneur de puce.
      ], // Fin de la colonne principale.
    ); // Fin de retour du composant construit.
  } // Fin méthode rendering.
} // Fin complète du code.
