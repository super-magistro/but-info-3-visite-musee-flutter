import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';

class Bouton extends StatelessWidget {
  const Bouton({
    required this.onPressed,
    this.texte = '',
    this.largeur,
    this.icone,
    this.couleur, // 1. Ajout du paramètre optionnel
    super.key,
  });

  final double? largeur;
  final String texte;
  final String? icone;
  final Color? couleur; // 2. Déclaration de la variable
  final VoidCallback onPressed;

  @override
  Widget build(final BuildContext context) {
    // 3. On définit la couleur finale à utiliser
    final couleurBouton = couleur ?? AppCouleurs.principale;

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        surfaceTintColor: couleurBouton, // On applique la couleur ici
        backgroundColor: couleurBouton,  // Et ici
        foregroundColor: AppCouleurs.blanc,
      ),
      child: Container(
        padding: EdgeInsets.all(10.sp),
        width: largeur,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            Text(
              texte,
              style: AppPolices.paragrapheTexte1,
            ),
            if (icone != null)
              Image.asset(
                icone!,
                width: 20.sp,
                color: AppCouleurs.blanc,
              ),
          ],
        ),
      ),
    );
  }
}