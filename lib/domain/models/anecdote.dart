import 'package:equatable/equatable.dart';

class Anecdote extends Equatable {

  const Anecdote({
    required this.description,
    this.image,
  });

  factory Anecdote.fromJSON(Map<Object, dynamic> json) {
    return Anecdote(
      description: json['description'] as String? ?? '',
      image: json['image'] as String?,
    );
  }

  final String description;
  final String? image;

  @override
  List<Object?> get props => [
    description,
    image,
  ];
}
