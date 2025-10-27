import 'package:visite_musee/domain/models/message.dart';

import 'default_builder.dart';

class MessageBuilder extends DefaultBuilder<Message> {
  @override
  Message build({
    final int id = 1,
    final int ordre = 1,
    final String? texte = 'Bonjour',
    final String? imagePrincipale,
    final String? imageDeBase,
  }) =>
      Message(
        id: id,
        ordre: ordre,
        texte: texte,
        imagePrincipale: imagePrincipale,
        imageDeBase: imageDeBase,
      );

  @override
  List<Message> buildMany(final int count) {
    final List<Message> messages = <Message>[];
    for (int i = 0; i < count; i++) {
      messages.add(build(id: i, ordre: i, texte: 'Bonjour $i'));
    }
    return messages;
  }
}
