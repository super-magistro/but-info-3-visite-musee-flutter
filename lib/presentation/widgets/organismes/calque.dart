import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

import '../atomes/icone.dart';

class Calque extends StatelessWidget {
  final bool alerteActive;
  final Widget body;
  final String nomImage;
  final String texteAlerte;
  final VoidCallback onTap;
  final bool estCalqueIntroduction;
  final String? texteMission;

  final String? routeName;

  const Calque({
    super.key,
    required this.body,
    required this.nomImage,
    required this.texteAlerte,
    required this.onTap,
    required this.alerteActive,
    this.estCalqueIntroduction = false,
    this.texteMission,
    this.routeName,
  });

  static const double activeAnimationValue = 10.0;
  static const Duration animationDurationIn = Duration(milliseconds: 1000);
  static const Duration animationDurationOut = Duration(milliseconds: 300);

  @override
  Widget build(final BuildContext context) {
    final Size tailleEcran = MediaQuery.of(context).size;
    final double tailleIcone = (AppPolices.paragrapheTexte.fontSize ?? 16.0) * 1.3;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: alerteActive ? activeAnimationValue : 0.0),
      duration: alerteActive ? animationDurationIn : animationDurationOut,
      curve: alerteActive ? Curves.easeOutBack : Curves.easeIn,
      builder: (context, currentAnimationValue, child) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Stack(
            children: <Widget>[
              IgnorePointer(
                ignoring: currentAnimationValue > 0,
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(
                    sigmaX: currentAnimationValue,
                    sigmaY: currentAnimationValue,
                  ),
                  child: body,
                ),
              ),
              if (currentAnimationValue > 0) ...[
                // --- 1. IMAGE DE LA GIRAFE (Tiers inférieur) ---
                if (Device.screenType == ScreenType.tablet)
                  Positioned(
                    left: estCalqueIntroduction ? null : 0,
                    right: 10,
                    bottom: -50 + 4 * currentAnimationValue,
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

                // --- 2 & 3. TITRE ET BULLE REGROUPÉS (Liés par la hauteur, séparés par la largeur) ---
                if (estCalqueIntroduction && Device.screenType == ScreenType.tablet)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: (tailleEcran.height / 3) - 50,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // --- Titre du calque, 50px au-dessus de la bulle de dialogue qui varie en hauteur
                        Stack(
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
                        const SizedBox(height: 50.0),
                        // --- Bulle de dialogue de Zarafa
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 50.0),
                            child: SizedBox(
                              width: tailleEcran.width * 0.75, // La bulle prend 75% de toute la largeur, alignée à gauche
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxHeight: (tailleEcran.height / 2),
                                ),
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: SvgPicture.asset(
                                        'assets/parcours_scenarises/calque_assets/introduction_enigme_bulle.svg',
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(left: 32.0, top: 32.0, right: 64.0, bottom: 115.0),
                                      child: SingleChildScrollView(
                                        physics: const BouncingScrollPhysics(),
                                        child: RichText(
                                          text: TextSpan(
                                              children: [
                                                TextSpan(
                                                  text: 'On m\'a donné la mission suivante :\n\n',
                                                  style: AppPolices.paragrapheTexte,
                                                ),
                                                TextSpan(
                                                  text: '"${texteMission ?? ""}"\n\n',
                                                  style: AppPolices.paragrapheTexte.copyWith(fontStyle: FontStyle.italic),
                                                ),
                                                TextSpan(
                                                  text: "Joins-toi à l'enquête ! ",
                                                  style: AppPolices.paragrapheTexte.copyWith(fontWeight: FontWeight.w900),
                                                ),
                                                WidgetSpan(
                                                  alignment: PlaceholderAlignment.middle,
                                                  child: Padding(
                                                    padding: const EdgeInsets.only(bottom: 2.0),
                                                    child: SizedBox(
                                                      width: tailleIcone,
                                                      height: tailleIcone,
                                                      child: Icone(
                                                        assetName: 'assets/icons/icon_search.png',
                                                      ),
                                                    ),
                                                  ),
                                                )
                                              ]
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // --- 4. TEXTE CLASSIQUE (Pour les autres calques non-intro) ---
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