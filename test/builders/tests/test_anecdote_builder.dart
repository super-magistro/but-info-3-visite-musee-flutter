import 'package:flutter_test/flutter_test.dart';
import 'package:visite_musee/domain/models/anecdotes.dart';

import '../anecdotes_builder.dart';
import '../message_builder.dart';

void main() {
  test("anecdotes builder avec des valeurs cutsom ok ✅", () {
    // Given
    final AnecdotesBuilder anecdotesBuilder = AnecdotesBuilder();

    // When
    final Anecdotes anecdotes = anecdotesBuilder.build(
      id: 1,
      ordre: 2,
      messages: MessageBuilder().buildMany(3),
    );

    // Then
    expect(anecdotes.id, 1);
    expect(anecdotes.ordre, 2);
    expect(anecdotes.messages.length, 3);
  });

  test("anecdotes builder many ok ✅", () {
    // Given
    final AnecdotesBuilder anecdotesBuilder = AnecdotesBuilder();

    // When
    final List<Anecdotes> anecdotes = anecdotesBuilder.buildMany(3);

    // Then
    expect(anecdotes.length, 3);
  });
}
