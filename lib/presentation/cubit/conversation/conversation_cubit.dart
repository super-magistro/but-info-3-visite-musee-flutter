import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_state.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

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

  void attendreProchainMessage() {
    if (state.elementsAAfficher.isNotEmpty) {
      state.unElementEstEnCoursDAffichage = true;
      final ElementDeConversation element =
          state.elementsAAfficher[state.nombreElementDejaVues];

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
    state.unElementEstEnCoursDAffichage=false;
  }

  void _afficherMessage(final ElementDeConversation element) {
    _suprimmerChargement();

    _updateListeAvatars(
      !element.peutPorterUnAvatar ? null : (element.avatar ?? avatarParDefaut),
    );

    _ajouterMessageDansLeState(element.getWidget(theme: theme));
    state.nombreElementDejaVues++;

    if (!element.estUnELementBloquant &&
        state.elementsAAfficher.length > state.nombreElementDejaVues) {
      attendreProchainMessage();
    }
  }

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
    emit(state.copierAvec(elementsVisibles: nouvelleListe));
  }

  void forcerProchainMessage() {
    if(state.elementsAAfficher.length > state.nombreElementDejaVues) {
      final ElementDeConversation element = state.elementsAAfficher[state.nombreElementDejaVues];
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
    state.unElementEstEnCoursDAffichage=true;
  }
}
