import 'package:flutter/material.dart';

class Texte extends StatelessWidget {
  const Texte({
    required this.contenu,
    required this.taille,
    this.overflow,
    this.alignement,
    this.padding,
    super.key,
  });

  final TextAlign? alignement;
  final String contenu;
  final TextStyle taille;
  final TextOverflow? overflow;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(final BuildContext context) => Padding(
        padding: padding ?? EdgeInsets.zero,
        child: Text(
          contenu,
          style: taille,
          textAlign: alignement,
          overflow: overflow,
        ),
      );
}
