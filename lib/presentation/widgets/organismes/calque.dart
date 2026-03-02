import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class Calque extends StatelessWidget {
  final bool alerteActive;
  final Widget body;
  final String nomImage;
  final String texteAlerte;
  final VoidCallback onTap;

  final String? routeName;

  const Calque({
    super.key,
    required this.body,
    required this.nomImage,
    required this.texteAlerte,
    required this.onTap,
    required this.alerteActive,
    this.routeName,
  });

  static const double activeAnimationValue = 10.0;
  static const Duration animationDuration = Duration(milliseconds: 1000);

  @override
  Widget build(final BuildContext context) {
    final double currentAnimationValue = alerteActive ? activeAnimationValue : 0.0;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: alerteActive ? activeAnimationValue : 0.0),
      duration: animationDuration,
      curve: Curves.easeInOut,
      builder: (context, currentAnimationValue, child) {
        return GestureDetector(
          onTap: onTap,
          child: Stack(
            children: <Widget>[
              ImageFiltered(
                imageFilter: ImageFilter.blur(
                  sigmaX: currentAnimationValue,
                  sigmaY: currentAnimationValue,
                ),
                child: body,
              ),
              if (currentAnimationValue > 0) ...[
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -50 + 4 * currentAnimationValue,
                  child: Image(
                    image: AssetImage('assets/parcours_scenarises/calque_assets/$nomImage'),
                    fit: BoxFit.fitWidth,
                  ),
                ),
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 50,
                  child: Stack(
                    alignment: Alignment.center,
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
                    ],
                  ),
                ),
              ]
            ],
          ),
        );
      },
    );
  }
}
