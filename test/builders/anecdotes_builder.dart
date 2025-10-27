import 'package:visite_musee/domain/models/anecdotes.dart';
import 'package:visite_musee/domain/models/message.dart';

import 'default_builder.dart';
import 'message_builder.dart';

class AnecdotesBuilder extends DefaultBuilder<Anecdotes> {
  final MessageBuilder messageBuilder = MessageBuilder();

  @override
  Anecdotes build(
          {final int id = 0,
          final int ordre = 1,
          final List<Message>? messages,}) =>
      Anecdotes(
        id: id,
        messages: messages ??
            <Message>[
              messageBuilder.build(),
              messageBuilder.build(),
              messageBuilder.build(
                texte: null,
                imagePrincipale: 'test',
                imageDeBase: 'test-focus',
              ),
            ],
        ordre: ordre,
      );

  @override
  List<Anecdotes> buildMany(final int count) {
    final List<Anecdotes> anecdotes = <Anecdotes>[];
    for (int i = 0; i < count; i++) {
      anecdotes.add(build(id: i, ordre: i + 1));
    }
    return anecdotes;
  }
}
