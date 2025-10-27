import 'package:equatable/equatable.dart';
import 'package:visite_musee/domain/models/message.dart';

class Anecdotes extends Equatable {
  const Anecdotes({required this.id, required this.messages, this.ordre});

  factory Anecdotes.fromJson(final Map<String, dynamic> json) => Anecdotes(
        id: json['id'] as int,
        messages:
            List<Map<String, dynamic>>.from(json['itemsContenu'] as Iterable)
                .map((e) => Message.fromJson(e))
                .toList(),
        ordre: json['ordre'] as int?);

  final int id;
  final List<Message> messages;
  final int? ordre;

  @override
  List<Object?> get props => [id, messages, ordre];
}
