import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/quizz.dart';
import 'package:visite_musee/domain/models/response.dart';
// Assurez-vous que ces chemins d'accès sont corrects dans votre projet
import 'package:visite_musee/presentation/cubit/conversation/conversation_state.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_quiz_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

import '../../widgets/templates/conversation/text_message/element_text_message.dart';

class ConversationCubit extends Cubit<ConversationState> {
  ConversationCubit({
    required final List<ElementDeConversation> elementsAAfficher,
    required this.theme,
    required this.avatarParDefaut,
    this.estUneListeImbriquee = false,
  }) : super(
          ConversationState(elementsAAfficher: elementsAAfficher),
        ) {
    attendreProchainMessage();
  }

  Timer? _timer;
  String avatarParDefaut;
  ConversationTheme theme;
  bool estUneListeImbriquee;

  void mettreAJourMessages(List<ElementDeConversation> nouveauxMessages) {
    emit(state.copierAvec(elementsAAfficher: nouveauxMessages));
  }

  void attendreProchainMessage() {
    if (state.elementsAAfficher.isNotEmpty &&
        state.nombreElementDejaVues < state.elementsAAfficher.length) {
      state.unElementEstEnCoursDAffichage = true;
      final ElementDeConversation element =
          state.elementsAAfficher[state.nombreElementDejaVues];
      // print('CUBIT: Tente d\'afficher l\'index ${state.nombreElementDejaVues}. Élément: ${element.runtimeType}');
      // Gère la temporisation avant l'affichage du message
      if (element.temporisation != 0) {
        _timer = Timer(
            Duration(milliseconds: (element.temporisation * (1 / 3)).toInt()),
            () {
          _afficherAttente(element);
        });
      } else {
        _afficherMessage(element);
      }
    }
  }

  void _afficherAttente(final ElementDeConversation element) {
    emit(state.copierAvec(afficherAttente: true));
    _timer = Timer(
        Duration(milliseconds: (element.temporisation * (2 / 3)).toInt()), () {
      _afficherMessage(element);
    });
    state.unElementEstEnCoursDAffichage = true;
  }

  void _suprimmerChargement() {
    if (state.afficherAttente) {
      emit(state.copierAvec(afficherAttente: false));
    }
    _timer?.cancel();
    _timer = null;
    state.unElementEstEnCoursDAffichage = false;
  }

  void _afficherMessage(final ElementDeConversation element) {
    _suprimmerChargement();

    _updateListeAvatars(
      !element.peutPorterUnAvatar ? null : (element.avatar ?? avatarParDefaut),
    );

    _ajouterMessageDansLeState(element.getWidget(theme: theme));
    state.nombreElementDejaVues++;

    // print('CUBIT: Affiché ${element.runtimeType}. Est bloquant: ${element.estUnELementBloquant}. Nouveaux index vus: ${state.nombreElementDejaVues}');

    // LOGIQUE DE BLOCAGE
    if (element.estUnELementBloquant) {
      state.unElementEstEnCoursDAffichage = false;
      // print('CUBIT: BLOCAGE ACTIF. En attente d\'interaction.');
    } else if (state.elementsAAfficher.length > state.nombreElementDejaVues) {
      attendreProchainMessage();
    } else {
      state.unElementEstEnCoursDAffichage = false;
    }
  }

  // --- NOUVELLES MÉTHODES POUR L'AJOUT DYNAMIQUE DE MESSAGES (SOLUTION À L'ÉNIGME) ---

  void ajouterElement(final ElementDeConversation element) {
    ajouterElements([element]);
  }

  void ajouterElements(final List<ElementDeConversation> elements) {
    // 1. On crée la nouvelle liste locale
    final List<ElementDeConversation> nouvelleListeAAfficher =
        List<ElementDeConversation>.from(state.elementsAAfficher)
          ..addAll(elements);

    // 2. On émet l'état
    emit(state.copierAvec(elementsAAfficher: nouvelleListeAAfficher));

    // 3. 🚨 CORRECTION : On vérifie sur la variable locale 'nouvelleListeAAfficher'
    // On retire aussi la vérification de 'unElementEstEnCoursDAffichage'
    // car si on vient de faire 'supprimerDernierMessage', on veut forcer la suite.
    if (nouvelleListeAAfficher.length > state.nombreElementDejaVues) {
      attendreProchainMessage();
    }
  }

  // --- Méthodes existantes ---

  void passerMessages(final int nombre) {
    state.nombreElementDejaVues += nombre;
  }

  void _updateListeAvatars(final String? avatar) {
    if (avatar != null && state.listeAvatars.contains(avatar)) {
      state.listeAvatars[state.listeAvatars.indexOf(avatar)] = null;
    }

    final List<String?> nouvelleListe = List<String?>.from(state.listeAvatars)
      ..add(avatar);
    state.listeAvatars = nouvelleListe;
  }

  void _ajouterMessageDansLeState(final ElementDeConversationWidget element) {
    final List<ElementDeConversationWidget> nouvelleListe =
        List<ElementDeConversationWidget>.from(state.elementsVisibles)
          ..add(element);
    // print('CUBIT: Widget ${element.runtimeType} ÉMIS dans elementsVisibles.');
    emit(state.copierAvec(elementsVisibles: nouvelleListe));
  }

  void forcerProchainMessage() {
    if (state.elementsAAfficher.length > state.nombreElementDejaVues) {
      final ElementDeConversation element =
          state.elementsAAfficher[state.nombreElementDejaVues];
      if (state.unElementEstEnCoursDAffichage) {
        _suprimmerChargement();
        _afficherMessage(element);
      }
    }
  }

  void supprimerDernierMessage() {
    _suprimmerChargement();
    emit(
      state.copierAvec(
        elementsVisibles:
            List<ElementDeConversationWidget>.from(state.elementsVisibles)
              ..removeLast(),
        listeAvatars: List<String?>.from(state.listeAvatars)..removeLast(),
      ),
    );
  }

  void nettoyerConversation() {
    _suprimmerChargement();
    emit(
      state.copierAvec(
        elementsVisibles: <ElementDeConversationWidget>[],
        listeAvatars: <String?>[],
      ),
    );
    state.unElementEstEnCoursDAffichage = true;
  }

  // À ajouter dans ConversationCubit
  void remplacerDernierMessage(final ElementDeConversation nouvelElement) {
    _suprimmerChargement();

    // 1. Crée le nouveau widget à partir du nouvel élément de données
    final ElementDeConversationWidget nouveauWidget =
        nouvelElement.getWidget(theme: theme);

    // 2. Supprime l'ancien widget de la liste visible
    final List<ElementDeConversationWidget> nouvelleListeWidgets =
        List<ElementDeConversationWidget>.from(state.elementsVisibles)
          ..removeLast();

    // 3. Ajoute le nouveau widget (mis à jour)
    nouvelleListeWidgets.add(nouveauWidget);

    // 4. Emet le nouvel état
    emit(state.copierAvec(elementsVisibles: nouvelleListeWidgets));

    // L'état bloquant/en cours n'est pas touché car on est juste en train de rafraîchir la vue.
  }

  void gererSelectionReponse({
    required Reponse reponse,
    required int indexClique,
    required Quiz quiz,
    required List<int> indicesErreurs,
    required Function onVictoire,
    required Function onDefaite,
  }) {
    if (reponse.bonneReponse) {
      // --- VICTOIRE ---
      fermerQuiz(); // Retire la grille de l'écran
      onVictoire();
    } else {
      // --- ERREUR ---
      // 1. On mémorise la mauvaise réponse
      final nouveauxIndicesErreurs = List<int>.from(indicesErreurs)
        ..add(indexClique);

      if (nouveauxIndicesErreurs.length < 2) {
        // PREMIÈRE MAUVAISE RÉPONSE

        // 2. On fait disparaître le quiz immédiatement
        fermerQuiz();

        // 3. On ajoute le message de dialogue (le compagnon réagit)
        ajouterElement(
          const ConversationElementTexteMessage(
            "Mmmh... non, ce n'est pas tout à fait ça. Regarde bien l'œuvre ! Il te reste une chance.",
            temporisation: 500,
          ),
        );

        // 4. On fait réapparaître la grille de quiz après le message
        // On utilise un délai pour simuler le temps de réflexion/parole
        Future.delayed(const Duration(milliseconds: 1200), () {
          ajouterElement(
            ConversationElementQuiz(
              quiz: quiz,
              indicesErreurs: nouveauxIndicesErreurs,
              // ✅ La case cliquée sera grise
              onAction: (r, i) {
                gererSelectionReponse(
                  reponse: r,
                  indexClique: i,
                  quiz: quiz,
                  indicesErreurs: nouveauxIndicesErreurs,
                  onVictoire: onVictoire,
                  onDefaite: onDefaite,
                );
              },
            ),
          );
        });
      } else {
        // DEUXIÈME MAUVAISE RÉPONSE (ÉCHEC FINAL)
        fermerQuiz(); //
        onDefaite();
      }
    }
  }

  /// Remplace la grille actuelle par une nouvelle (utile pour rafraîchir après une erreur)
  void actualiserGrilleQuiz({
    required Quiz quiz,
    required Function(Reponse, int) onAction, // ✅ Ajout de l'int index
    List<int> indicesErreurs = const [], // ✅ Ajout des index à griser
  }) {
    remplacerDernierMessage(
      ConversationElementQuiz(
        quiz: quiz,
        onAction: onAction,
        indicesErreurs:
            indicesErreurs, // ✅ On transmet les erreurs au constructeur
      ),
    );
  }

  /// Retire la grille et prépare la suite
  void fermerQuiz() {
    supprimerDernierMessage();
  }

  void mettreAJourElements(List<ElementDeConversation> nouveauxMessages) {
    // On met à jour la source de données du Cubit
    // Cela permet au bouton de changer de "Passer l'œuvre" à "Faire le Quiz"
    // tout en restant sur le même écran de conversation.
    emit(state.copierAvec(elementsAAfficher: nouveauxMessages));
  }
}
