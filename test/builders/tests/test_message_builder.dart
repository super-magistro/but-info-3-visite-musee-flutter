import 'package:flutter_test/flutter_test.dart';
import 'package:visite_musee/domain/models/message.dart';

import '../message_builder.dart';

void main() {
  test("Message builder avec des valeurs cutsom ok ✅", () {
    // Given
    final MessageBuilder messageBuilder = MessageBuilder();

    // When
    final Message message = messageBuilder.build(
      id: 1,
      ordre: 2,
      texte: "Bonjour",
    );

    // Then
    expect(message.id, 1);
    expect(message.ordre, 2);
    expect(message.texte, "Bonjour");
  });

  test("Message builder many ok ✅", () {
    // Given
    final MessageBuilder messageBuilder = MessageBuilder();

    // When
    final List<Message> messages = messageBuilder.buildMany(3);

    // Then
    expect(messages.length, 3);
  });
}
