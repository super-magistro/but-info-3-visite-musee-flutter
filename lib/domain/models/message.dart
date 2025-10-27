// ignore_for_file: avoid_dynamic_calls
import 'package:equatable/equatable.dart';

class Message extends Equatable {
  final int id;
  final String? texte;
  final int ordre;
  final String? imageDeBase;
  final String? legendeImage;
  final String? auteurImage;
  final String? imagePrincipale;

  final String? imageDescription;
  final String? audioAnecdote;
  final String? audioDescription;

  const Message({
    required this.id,
    required this.ordre,
    this.texte,
    this.imageDeBase,
    this.imagePrincipale,
    this.legendeImage,
    this.auteurImage,
    this.audioAnecdote,
    this.audioDescription,
    this.imageDescription,
  });

  factory Message.fromJson(final Map<String, dynamic> json) => Message(
        id: json['id'] as int,
        texte: json['texte'] as String?,
        imageDeBase: json['imageDeBase'] != null
            ? ((json['imageDeBase']['url']) as String).split('/').last
            : null,
        legendeImage: json['imageDeBase'] != null
            ? json['imageDeBase']['legende'] as String?
            : null,
        auteurImage: json['imageDeBase'] != null
            ? json['imageDeBase']['auteur'] as String?
            : null,
        imageDescription: json['description'] as String?,
        imagePrincipale: json['imagePrincipale'] != null
            ? ((json['imagePrincipale']['url'] ?? '') as String).split('/').last
            : null,
        audioAnecdote: json['urlAudioAnecdote'] != null
            ? ((json['urlAudioAnecdote'] ?? '') as String).split('/').last
            : null,
        audioDescription: json['audioDescription'] as String?,
        ordre: json['ordre'] as int,
      );

  @override
  List<Object?> get props => <Object?>[
        texte,
        ordre,
        imageDeBase,
        legendeImage,
        auteurImage,
        imagePrincipale,
        audioAnecdote,
        audioDescription,
      ];
}
