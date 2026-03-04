import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart'; // N'oubliez pas d'ajouter ce package dans pubspec.yaml
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class Calque extends StatelessWidget {
  final bool alerteActive;
  final Widget body;
  final String nomImage;
  final String texteAlerte;
  final VoidCallback onTap;
  final bool estCalqueIntroduction;

  final String? routeName;

  const Calque({
    super.key,
    required this.body,
    required this.nomImage,
    required this.texteAlerte,
    required this.onTap,
    required this.alerteActive,
    this.estCalqueIntroduction = false,
    this.routeName,
  });

  static const double activeAnimationValue = 10.0;
  static const Duration animationDuration = Duration(milliseconds: 1000);

  @override
  Widget build(final BuildContext context) {
    final Size tailleEcran = MediaQuery.of(context).size;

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
                // --- 1. IMAGE DE LA GIRAFE ---
                if (Device.screenType == ScreenType.tablet)
                  Positioned(
                    left: estCalqueIntroduction ? null : 0,
                    right: 10,
                    bottom: estCalqueIntroduction ? 0 : -50 + 4 * currentAnimationValue,
                    width: estCalqueIntroduction ? tailleEcran.width / 2.5 : null,
                    height: estCalqueIntroduction ? tailleEcran.height / 2 : null,
                    child: estCalqueIntroduction
                        ? FittedBox(
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomRight,
                      child: ClipRect(
                        child: Align(
                          alignment: Alignment.topCenter,
                          heightFactor: 0.7,
                          child: Image.asset(
                            'assets/parcours_scenarises/calque_assets/$nomImage',
                          ),
                        ),
                      ),
                    )
                        : Image(
                      alignment: Alignment.bottomRight,
                      image: AssetImage('assets/parcours_scenarises/calque_assets/$nomImage'),
                      fit: BoxFit.contain,
                    ),
                  ),

                // --- 2. BULLE DE DIALOGUE (UNIQUEMENT POUR L'INTRODUCTION) ---
                if (estCalqueIntroduction && Device.screenType == ScreenType.tablet)
                  Positioned(
                    left: 50,
                    top: tailleEcran.height / 3,
                    height: tailleEcran.height / 3 + 50,
                    width: tailleEcran.width * 0.75,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: SvgPicture.asset(
                            'assets/parcours_scenarises/calque_assets/introduction_enigme_bulle.svg',
                            fit: BoxFit.fill,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(32.0),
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
                      ],
                    ),
                  ),

                // --- 3. TEXTE CLASSIQUE (POUR LES AUTRES CALQUES) ---
                if (!estCalqueIntroduction)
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