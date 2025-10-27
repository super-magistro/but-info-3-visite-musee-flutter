import 'package:flutter/material.dart';

class BoutonPourConversation {
  BoutonPourConversation(
    String this.texte,
    VoidCallback this.callback,
    Color this.couleur,
    Color this.texteCouleur,
  );

  final Color couleur;
  final String texte;
  final Color texteCouleur;
  VoidCallback callback;
}
