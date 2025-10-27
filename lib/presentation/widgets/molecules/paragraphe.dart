import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/polices.dart';

class Paragraphe extends StatelessWidget {
  const Paragraphe({
    required this.contenu,
    Key? key,
  }) : super(key: key);
  final String contenu;

  @override
  Widget build(BuildContext context) {
    return Text(contenu, style: AppPolices.paragrapheTexte);
  }
}
