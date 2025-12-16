import 'dart:ui';

import 'package:flutter/material.dart';

import '../../styles/polices.dart';
import '../atomes/texte.dart';

class PopUp extends StatelessWidget {
  final bool alertActive;
  final Widget body;
  final String nomImage;
  final String texteAlerte;
  final onTap;

  const PopUp({
    super.key,
    required this.body,
    required this.nomImage,
    required this.texteAlerte,
    required this.onTap,
    required this.alertActive,
  });

  static const double activeBlurValue = 10.0;

  @override
  Widget build(final BuildContext context) {
    final double currentBlurValue = alertActive ? activeBlurValue : 0.0;

    return GestureDetector(
        onTap: onTap,
        child: Stack(
          children: <Widget>[
            ImageFiltered(
                imageFilter: ImageFilter.blur(
                  sigmaX: currentBlurValue,
                  sigmaY: currentBlurValue,
                ),
                child: body),
            if (alertActive)
              Positioned(
                left: 0,
                right: 0,
                bottom: -10,
                child: Image(
                  image: AssetImage(
                      'assets/parcours_scénarisés/illustration_zarafa/$nomImage'),
                ),
              ),
            if (alertActive)
              Positioned(
                  left: 0,
                  right: 0,
                  bottom: 10,
                  child: Stack(
                      alignment: AlignmentGeometry.center,
                      children: <Widget>[
                        Texte(
                          contenu: texteAlerte,
                          alignement: TextAlign.center,
                          taille: AppPolices.EventZarafaStroke,
                        ),
                        Texte(
                          contenu: texteAlerte,
                          alignement: TextAlign.center,
                          taille: AppPolices.EventZarafa,
                        ),
                      ])),
          ],
        ));
  }
}
