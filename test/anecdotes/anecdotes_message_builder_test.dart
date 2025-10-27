import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visite_musee/domain/models/anecdotes.dart';
import 'package:visite_musee/domain/models/oeuvre_parcours.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/utils/anecdotes_messages_builder.dart';

import '../builders/oeuvre_builder.dart';
import '../builders/oeuvre_parcours_builder.dart';
import '../builders/parcours_builder.dart';

void main() {
  test("Test AnecdoteMessagesBuilder renvoie bien la bonne conversation",
      () async {
    // Arrange

    await dotenv.load(fileName: ".env");

    final OeuvreParcours oeuvreParcours = OeuvreParcoursBuilder().build();

    final AnecdoteMessagesBuilder builder = AnecdoteMessagesBuilder(
      parcoursState: ParcoursEnCoursState(
        ParcoursBuilder().build(),
        0,
        <Widget>[],
        <int, bool>{},
      ),
      oeuvreParcours: oeuvreParcours,
      oeuvre: OeuvreBuilder().build(),
      estDerniereOeuvre: false,
      estDansParcours: false,
      naviguerVersFinDeParcours: () {},
      continuerParcours: () {},
      continuerConversationAction: () {},
    );

    // Act
    final List<ElementDeConversation> messages =
        builder.genererMessagesAnecdote();

    // Assert

    // 1 pour le message d'initialisation et les boutons de navigation
    int nbMessage = 2;

    for (final Anecdotes anecdote
        in oeuvreParcours.personnalisation.anecdotes!) {
      nbMessage += anecdote.messages.length + 2;
      // +1 pour le bouton "passer à la suite" et le message de fin d'anecdote
    }

    expect(messages.length, nbMessage);
  });
}
