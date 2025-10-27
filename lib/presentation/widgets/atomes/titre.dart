import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/polices.dart';

class Titre extends StatelessWidget {
  const Titre({
    required this.contenu,
    this.overflow,
    this.alignement,
    this.couleur,
    this.maxLines,
    super.key,
  });

  final TextAlign? alignement;
  final String contenu;
  final TextOverflow? overflow;
  final Color? couleur;
  final int? maxLines;

  @override
  Widget build(final BuildContext context) => Text(
        contenu,
        maxLines: maxLines,
        style: AppPolices.titre1.copyWith(color: couleur),
        textAlign: alignement,
        overflow: overflow,
      );
}
