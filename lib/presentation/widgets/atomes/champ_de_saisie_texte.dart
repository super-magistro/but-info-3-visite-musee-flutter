import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';

class ChampDeSaisieTexte extends StatelessWidget {
  const ChampDeSaisieTexte(
      {super.key, required this.controller, this.hintText});

  final TextEditingController controller;
  final String? hintText;

  @override
  Widget build(final BuildContext context) => TextField(
        controller: controller,
        keyboardType: TextInputType.text,
        decoration: InputDecoration(
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: AppCouleurs.blanc.withOpacity(0.7),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(30),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          hintStyle: AppPolices.petitTexte
              .copyWith(color: AppCouleurs.blanc.withOpacity(0.7)),
          hintText: hintText,
          hintMaxLines: 1,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 10,
            horizontal: 20,
          ),
        ),
        cursorColor: AppCouleurs.blanc,
      );
}
