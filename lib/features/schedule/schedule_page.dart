import 'package:flutter/material.dart'; // Importation du package matériel de Flutter pour utiliser l'interface utilisateur standard.
import 'package:easy_localization/easy_localization.dart'; // Importation du package easy_localization pour la traduction des textes.
import 'package:shared_preferences/shared_preferences.dart'; // Importation de shared_preferences pour stocker et lire des données locales (comme la classe).
import '../../core/services/api_service.dart'; // Importation du service api_service pour effectuer des appels réseau (récupération de l'emploi du temps).
import '../../core/theme/app_colors.dart'; // Importation de la classe contenant la palette de couleurs de l'application.
import 'widgets/schedule_item.dart'; // Importation du composant visuel affichant un cours spécifique de l'emploi du temps.

class SchedulePage extends StatefulWidget { // Déclaration de la classe SchedulePage, widget avec état affichant l'emploi du temps hebdomadaire.
  const SchedulePage({super.key}); // Constructeur constant transmettant la clé au widget parent.

  @override // Annotation indiquant que cette méthode surcharge celle de la classe parente StatefulWidget.
  State<SchedulePage> createState() => _SchedulePageState(); // Création et retour de l'état mutable privé _SchedulePageState.
} // Accolade fermante de la définition de la classe SchedulePage.

class _SchedulePageState extends State<SchedulePage> { // Déclaration de la classe d'état gérant la logique et les données de l'emploi du temps.
  final List<String> days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]; // Déclaration d'une liste constante des jours de la semaine (de lundi à samedi).
  late int selectedDayIndex = () { // Déclaration et initialisation différée de l'index du jour sélectionné (calculé immédiatement via une fonction anonyme).
    final int wd = DateTime.now().weekday; // Récupération du jour de la semaine actuel (1 pour Lundi, 7 pour Dimanche).
    return (wd - 1).clamp(0, days.length - 1); // Conversion du jour en index (0-indexé) et restriction entre 0 et 5 (Lundi à Samedi).
  }(); // Exécution immédiate de la fonction anonyme calculant l'index du jour.
  late Future<List<dynamic>> _scheduleFuture; // Déclaration d'une variable Future contenant la liste des cours asynchrones (promesse).
  String _userClasse = ""; // Déclaration d'une chaîne de caractères pour stocker la classe de l'étudiant.

  @override // Annotation indiquant la surcharge de la méthode initState de la classe State.
  void initState() { // Surcharge de initState, exécutée une seule fois lors de la création du widget.
    super.initState(); // Appel obligatoire de la méthode initState de la classe parente.
    _scheduleFuture = _loadSchedule(); // Lancement de la récupération de l'emploi du temps et assignation à la variable _scheduleFuture.
  } // Accolade fermante de initState.

  Future<List<dynamic>> _loadSchedule() async { // Déclaration de la méthode asynchrone _loadSchedule pour lire les données.
    final prefs = await SharedPreferences.getInstance(); // Récupération de l'instance asynchrone de SharedPreferences.
    final classe = prefs.getString('user_classe') ?? ''; // Lecture de la classe de l'utilisateur sauvegardée, ou chaîne vide par défaut.
    if (mounted) setState(() => _userClasse = classe); // Si le widget est toujours affiché, mise à jour de la variable _userClasse via setState.
    if (classe.isEmpty) return []; // Si la classe est vide, retourne immédiatement une liste vide (pas d'emploi du temps).
    return await ApiService.getSchedule(classe); // Sinon, appel asynchrone à l'API pour récupérer l'emploi du temps de cette classe.
  } // Accolade fermante de la méthode _loadSchedule.

  Future<void> _refresh() async { // Déclaration de la méthode asynchrone _refresh appelée lors d'un "tirer-pour-rafraîchir".
    final future = _loadSchedule(); // Relance du processus de chargement de l'emploi du temps.
    setState(() => _scheduleFuture = future); // Mise à jour de l'état de _scheduleFuture avec la nouvelle promesse de chargement.
    await future.catchError((_) => <dynamic>[]); // Attente de la fin du chargement, en retournant une liste vide en cas d'erreur réseau.
  } // Accolade fermante de la méthode _refresh.

  Color _getColorForSubject(int index) { // Déclaration de la méthode attribuant une couleur au cours selon son index dans la liste.
    const colors = [ // Création d'une liste constante de couleurs prédéfinies.
      AppColors.accentBlue, // Ajout du bleu d'accentuation à la palette des cours.
      AppColors.tileGreen, // Ajout du vert à la palette des cours.
      AppColors.tileRed, // Ajout du rouge à la palette des cours.
      AppColors.tileOrange, // Ajout de l'orange à la palette des cours.
      AppColors.tilePurple, // Ajout du violet à la palette des cours.
    ]; // Fermeture de la liste des couleurs.
    return colors[index % colors.length]; // Retourne une couleur en boucle (modulo) selon l'index du cours.
  } // Accolade fermante de la méthode _getColorForSubject.

  @override // Annotation indiquant que la méthode build redéfinit celle de la classe parente.
  Widget build(BuildContext context) { // Déclaration de la méthode build chargée de générer l'interface utilisateur.
    return Scaffold( // Retourne un widget Scaffold structurant la page (barre d'application, corps).
      appBar: AppBar( // Configuration de la barre d'application (AppBar) en haut de l'écran.
        title: Column( // Titre personnalisé composé d'une colonne verticale.
          children: [ // Liste des widgets enfants de la colonne du titre.
            Text( // Texte principal du titre.
              "schedule.title".tr(), // Traduction du mot "Emploi du temps".
              style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.headerText(context)), // Style du titre principal, en gras avec couleur adaptative.
            ), // Parenthèse fermante du widget Text du titre.
            if (_userClasse.isNotEmpty) // Condition vérifiant si la classe de l'utilisateur n'est pas vide.
              Text( // Affichage du sous-titre indiquant la classe.
                _userClasse, // Affichage de la valeur de la classe (ex: DSI2.1).
                style: TextStyle( // Style appliqué au sous-titre de la classe.
                  fontSize: 12, // Petite taille de police (12px).
                  fontWeight: FontWeight.w500, // Poids de police moyen.
                  color: AppColors.mutedText(context), // Couleur de texte atténuée (grisée) selon le thème.
                ), // Parenthèse fermante du TextStyle.
              ), // Parenthèse fermante du widget Text du sous-titre.
          ], // Crochet fermant de la liste des enfants de la colonne.
        ), // Parenthèse fermante de la Column du titre.
        centerTitle: true, // Demande au framework de centrer le titre dans l'AppBar.
        elevation: 0, // Suppression de l'ombre de l'AppBar pour un aspect plat.
        actions: [ // Liste de widgets d'action placés à droite de l'AppBar.
          IconButton( // Création d'un bouton d'icône cliquable.
            icon: const Icon(Icons.refresh_rounded), // Définition de l'icône de rafraîchissement arrondie.
            tooltip: 'Rafraîchir', // Infobulle apparaissant lors d'un appui long.
            color: AppColors.headerText(context), // Application de la couleur de texte d'en-tête sur l'icône.
            onPressed: _refresh, // Assignation de la méthode de rafraîchissement lors du clic.
          ), // Parenthèse fermante du IconButton.
        ], // Crochet fermant de la liste d'actions de l'AppBar.
      ), // Parenthèse fermante de l'AppBar.
      body: Column( // Corps de la page, agencé en colonne.
        children: [ // Liste des enfants composant le corps de la page.
          Container( // Conteneur définissant l'espace de la barre de sélection des jours.
            height: 90, // Hauteur fixe de 90 pixels allouée au sélecteur de jours.
            padding: const EdgeInsets.symmetric(vertical: 15), // Marges internes verticales de 15 pixels.
            child: ListView.builder( // Création d'une liste défilable d'éléments générés dynamiquement (les jours).
              scrollDirection: Axis.horizontal, // Configuration du défilement à l'horizontale.
              padding: const EdgeInsets.symmetric(horizontal: 20), // Ajout de marges internes horizontales pour écarter les éléments des bords.
              itemCount: days.length, // Définition du nombre total d'éléments à créer (6 jours).
              itemBuilder: (context, index) { // Fonction construisant chaque jour de la liste selon son index.
                final isSelected = selectedDayIndex == index; // Déclaration d'un booléen vérifiant si ce jour spécifique est actuellement sélectionné.
                return GestureDetector( // Widget détectant les interactions tactiles de l'utilisateur.
                  onTap: () => setState(() => selectedDayIndex = index), // Au clic, mise à jour de l'index sélectionné et reconstruction de l'interface.
                  child: AnimatedContainer( // Conteneur capable d'animer ses propriétés visuelles (couleur, taille).
                    duration: const Duration(milliseconds: 300), // La transition visuelle s'étale sur 300 millisecondes.
                    curve: Curves.easeInOutCubic, // La transition suit une courbe de vitesse fluide de type easeInOutCubic.
                    width: 65, // Fixation de la largeur du bouton de jour à 65 pixels.
                    margin: const EdgeInsets.only(right: 12), // Espacement de 12 pixels à droite de chaque bouton.
                    decoration: BoxDecoration( // Configuration de l'apparence de fond du bouton.
                      color: isSelected ? AppColors.navBarBg(context) : AppColors.cardBg(context), // Fond coloré vif si sélectionné, sinon couleur de carte neutre.
                      borderRadius: BorderRadius.circular(18), // Arrondissement important des bords (18 pixels).
                      border: Border.all(color: AppColors.borderColor(context)), // Tracé d'une fine bordure autour du bouton.
                    ), // Parenthèse fermante du BoxDecoration.
                    child: Center( // Widget centrant son enfant (le texte) en son milieu.
                      child: AnimatedDefaultTextStyle( // Widget animant le style du texte (changement de couleur/graisse).
                        duration: const Duration(milliseconds: 300), // L'animation de texte dure également 300 millisecondes.
                        curve: Curves.easeInOutCubic, // Utilisation de la même courbe de vitesse fluide.
                        style: TextStyle( // Style de texte cible.
                          color: isSelected ? Colors.white : AppColors.headerText(context), // Texte blanc si sélectionné, sinon couleur de texte par défaut.
                          fontWeight: FontWeight.bold, // Maintien du texte en gras.
                        ), // Parenthèse fermante du TextStyle.
                        child: Text("schedule.${days[index].toLowerCase()}".tr()), // Affichage du nom du jour traduit, récupéré depuis la clé de localisation.
                      ), // Parenthèse fermante de AnimatedDefaultTextStyle.
                    ), // Parenthèse fermante de Center.
                  ), // Parenthèse fermante de AnimatedContainer.
                ); // Parenthèse fermante de GestureDetector.
              }, // Accolade fermante de la fonction itemBuilder.
            ), // Parenthèse fermante du ListView.builder.
          ), // Parenthèse fermante du Container du sélecteur de jours.

          Expanded( // Widget s'étirant pour occuper tout l'espace vertical restant sous le sélecteur de jours.
            child: FutureBuilder<List<dynamic>>( // Widget construisant son interface selon l'état d'une variable Future.
              future: _scheduleFuture, // Liaison à la promesse de chargement de l'emploi du temps.
              builder: (context, snapshot) { // Fonction construisant l'interface selon l'avancement (snapshot) de la promesse.
                if (snapshot.connectionState == ConnectionState.waiting) { // Vérification si la requête réseau est toujours en attente (chargement).
                  return const Center(child: CircularProgressIndicator()); // Si oui, affichage d'un cercle de progression tournant au centre.
                } // Accolade fermante de la condition d'attente.

                if (snapshot.hasError) { // Vérification si la requête a retourné une erreur (ex: pas d'internet).
                  return RefreshIndicator( // Utilisation du widget RefreshIndicator pour autoriser la relance manuelle via glissement vers le bas.
                    onRefresh: _refresh, // Définition de la méthode à exécuter lors du glissement (le rechargement).
                    child: ListView(children: [ // Liste défilable requise par RefreshIndicator, englobant le message d'erreur.
                      SizedBox( // Widget allouant un espace défini pour encadrer le contenu.
                        height: 300, // Hauteur fixe de 300 pixels pour le message d'erreur.
                        child: Center( // Centrage du message d'erreur au milieu de ce bloc.
                          child: Column( // Agencement vertical de l'icône et du texte d'erreur.
                            mainAxisAlignment: MainAxisAlignment.center, // Alignement de ces éléments parfaitement au centre vertical.
                            children: [ // Liste des éléments d'erreur.
                              Icon(Icons.wifi_off_rounded, size: 48, color: AppColors.mutedText(context)), // Affichage d'une grande icône de wifi barré atténuée.
                              const SizedBox(height: 12), // Petit espacement de 12 pixels.
                              Text('Erreur de chargement', // Titre du message d'erreur réseau.
                                  style: TextStyle(color: AppColors.mainText(context), fontWeight: FontWeight.w600)), // Application d'un style semi-gras et couleur standard.
                              const SizedBox(height: 6), // Espacement très réduit de 6 pixels.
                              Text('Tirez vers le bas pour réessayer', // Sous-titre expliquant comment forcer une nouvelle tentative.
                                  style: TextStyle(color: AppColors.mutedText(context), fontSize: 12)), // Style plus petit et atténué pour le texte indicatif.
                            ], // Crochet fermant listant les enfants de Column.
                          ), // Parenthèse fermante de Column.
                        ), // Parenthèse fermante de Center.
                      ), // Parenthèse fermante de SizedBox.
                    ]), // Crochet fermant et parenthèse fermante de ListView.
                  ); // Parenthèse fermante et point-virgule de RefreshIndicator.
                } // Accolade fermante du bloc conditionnel de gestion d'erreur.

                if (!snapshot.hasData || snapshot.data!.isEmpty) { // Vérification si les données reçues sont inexistantes ou si la liste est vide (pas de cours du tout).
                  return RefreshIndicator( // Englobement du message de vide dans un RefreshIndicator pour vérifier plus tard.
                    onRefresh: _refresh, // Définition de la fonction à exécuter au rafraîchissement manuel.
                    child: ListView(children: [ // Nécessité d'une liste pour que le glissement fonctionne.
                      SizedBox( // Espace défini pour l'affichage du message vide.
                        height: 300, // Hauteur de 300 pixels allouée au bloc vide.
                        child: Center( // Widget de centrage du message d'absence de données.
                          child: Column( // Colonne agençant l'icône et les textes explicatifs.
                            mainAxisAlignment: MainAxisAlignment.center, // Centrage vertical au sein de la colonne.
                            children: [ // Début de la liste des widgets enfants du bloc d'absence de données.
                              Icon(Icons.calendar_today_rounded, size: 48, color: AppColors.mutedText(context)), // Affichage d'une icône de calendrier grise en grande taille.
                              const SizedBox(height: 12), // Espacement intermédiaire de 12 pixels.
                              Text( // Affichage d'un texte conditionnel.
                                _userClasse.isEmpty // Vérification si l'utilisateur a une classe enregistrée.
                                    ? 'Aucune classe assignée.' // Si vide, affichage d'un message signalant l'absence de classe.
                                    : 'Aucun emploi du temps pour $_userClasse.', // Sinon, affichage signalant que cette classe n'a pas de cours.
                                style: TextStyle(color: AppColors.mainText(context), fontWeight: FontWeight.w600), // Application du style gras et coloré selon le thème.
                                textAlign: TextAlign.center, // Centrage horizontal du texte.
                              ), // Parenthèse fermante du widget Text principal.
                              const SizedBox(height: 6), // Petit espacement avant la seconde ligne de texte.
                              Text( // Affichage du sous-texte explicatif supplémentaire.
                                "L'admin n'a pas encore publié votre emploi du temps.", // Texte précisant que c'est lié au panneau d'administration.
                                style: TextStyle(color: AppColors.mutedText(context), fontSize: 12), // Texte en petite taille et couleur discrète.
                                textAlign: TextAlign.center, // Centrage horizontal du texte.
                              ), // Parenthèse fermante de ce widget Text.
                              const SizedBox(height: 16), // Espacement plus grand de 16 pixels avant l'instruction.
                              Text('↑ Tirez vers le bas pour actualiser', // Ajout d'une flèche et d'une incitation à rafraîchir la vue.
                                  style: TextStyle(color: AppColors.mutedText(context), fontSize: 11)), // Texte très petit (11px) et discret.
                            ], // Crochet fermant de la liste des enfants de Column.
                          ), // Parenthèse fermante de la Column.
                        ), // Parenthèse fermante du Center.
                      ), // Parenthèse fermante du SizedBox.
                    ]), // Crochet et parenthèse fermants du ListView enfant de RefreshIndicator.
                  ); // Parenthèse fermante de RefreshIndicator.
                } // Accolade fermante du bloc conditionnel de liste vide.

                final todayString = days[selectedDayIndex]; // Récupération de la chaîne courte du jour sélectionné (ex: "Mon").
                final dayItems = snapshot.data! // Accès forcé (!) aux données validées, retournant la liste complète de tous les cours.
                    .where((item) => item['day_of_week'] == todayString) // Filtrage de la liste complète pour ne garder que les cours ayant lieu le jour sélectionné.
                    .toList(); // Conversion du résultat filtré (Iterable) en liste standard de Dart.

                if (dayItems.isEmpty) { // Vérification s'il n'y a aucun cours prévu spécifiquement pour le jour sélectionné.
                  return RefreshIndicator( // Emballage du message dans le système de rafraîchissement au tirage.
                    onRefresh: _refresh, // Assignation de l'action de rechargement réseau.
                    child: ListView(children: [ // Création de la liste défilable supportant le RefreshIndicator.
                      SizedBox( // Création d'une zone de taille définie.
                        height: 300, // Hauteur de 300 pixels.
                        child: Center( // Centrage du contenu du jour libre.
                          child: Column( // Empilement vertical.
                            mainAxisAlignment: MainAxisAlignment.center, // Centrage sur l'axe vertical.
                            children: [ // Début de la liste des enfants.
                              Icon(Icons.free_breakfast_rounded, size: 48, color: AppColors.mutedText(context)), // Icône de tasse de café (pause) pour signifier un jour sans cours.
                              const SizedBox(height: 12), // Espacement de 12 pixels.
                              Text('Aucun cours ce jour-là.', // Texte explicite annonçant qu'il n'y a rien à afficher.
                                  style: TextStyle(color: AppColors.mainText(context), fontWeight: FontWeight.w600)), // Texte principal avec un poids semi-gras.
                            ], // Fermeture de la liste d'enfants de Column.
                          ), // Fermeture de Column.
                        ), // Fermeture de Center.
                      ), // Fermeture de SizedBox.
                    ]), // Fermeture de la ListView.
                  ); // Fermeture du RefreshIndicator gérant le jour vide.
                } // Accolade fermante de la condition vérifiant les jours libres.

                return RefreshIndicator( // Retour du widget d'affichage de la liste des cours pour le jour sélectionné (avec tirage-pour-actualiser).
                  onRefresh: _refresh, // Toujours permettre le rafraîchissement réseau par glissement sur la liste.
                  child: ListView.builder( // Création d'une liste générant dynamiquement les éléments visibles à l'écran (performant).
                    padding: const EdgeInsets.all(20), // Application d'une marge interne globale de 20 pixels sur la liste des cours.
                    itemCount: dayItems.length + 1, // Le nombre total d'éléments est le nombre de cours + 1 (pour l'espace vide en bas de liste).
                    itemBuilder: (context, index) { // Définition de la fonction générant chaque tuile de cours selon son numéro d'index.
                      if (index == dayItems.length) return const SizedBox(height: 100); // Si c'est le dernier élément (index fantôme), ajout d'un grand vide de 100px pour dégager la barre de navigation.
                      final item = dayItems[index]; // Récupération des données du cours courant depuis la liste filtrée.
                      return ScheduleItem( // Instanciation et retour d'un widget ScheduleItem personnalisé.
                        time: "${item['start_time']}\n${item['end_time']}", // Concaténation de l'heure de début et de fin avec un saut de ligne.
                        subject: item['subject'] ?? 'Unknown', // Transmission de la matière du cours (ou texte 'Unknown' par défaut).
                        room: item['room'] ?? 'TBD', // Transmission de la salle où se déroule le cours (ou 'TBD' à définir).
                        type: item['class_type'] ?? 'Cours', // Transmission du type d'enseignement (ex: Cours, TP, TD).
                        color: _getColorForSubject(index), // Assignation d'une couleur d'identification unique à l'aide de la méthode calculant la couleur par modulo.
                      ); // Fermeture de l'instanciation de ScheduleItem.
                    }, // Accolade fermante de la fonction constructeur itemBuilder.
                  ), // Fermeture du constructeur de la ListView.
                ); // Fermeture du widget RefreshIndicator listant les cours.
              }, // Accolade fermante de la fonction builder du FutureBuilder.
            ), // Fermeture du widget FutureBuilder.
          ), // Fermeture du widget Expanded.
        ], // Crochet fermant listant tous les enfants majeurs de la page.
      ), // Fermeture de la Column constituant le corps principal (body) de la page.
    ); // Fermeture du widget Scaffold principal et point-virgule final.
  } // Accolade fermante de la fonction build surchargée.
} // Accolade fermante clôturant la définition de la classe d'état _SchedulePageState.
