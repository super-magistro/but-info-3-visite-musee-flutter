import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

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
                Positioned(
                  left: (estCalqueIntroduction && Device.screenType == ScreenType.tablet) ? null : 0,

                  right: Device.screenType == ScreenType.tablet ? 10 : 0,

                  bottom: -50 + 4 * currentAnimationValue,

                  // La largeur contrainte n'est appliquée QUE sur tablette en phase d'introduction.
                  width: (estCalqueIntroduction && Device.screenType == ScreenType.tablet)
                      ? tailleEcran.width / 2.5
                      : null,

                  height: estCalqueIntroduction ? tailleEcran.height / 2 : null,

                  child: Align(
                    alignment: (estCalqueIntroduction && Device.screenType == ScreenType.tablet)
                        ? Alignment.bottomRight
                        : Alignment.bottomCenter,

                    child: SizedBox(
                      width: (estCalqueIntroduction && Device.screenType == ScreenType.tablet)
                          ? null
                          : (estCalqueIntroduction
                          ? (tailleEcran.width / 3) + 50
                          : tailleEcran.width),

                      child: estCalqueIntroduction
                          ? FittedBox(
                        fit: BoxFit.contain,
                        alignment: Device.screenType == ScreenType.tablet
                            ? Alignment.bottomRight
                            : Alignment.bottomCenter,
                        child: ClipRect(
                          child: Align(
                            alignment: Alignment.topCenter,
                            heightFactor: 0.7, // Garde le rognage que tu avais
                            child: Image.asset(
                              'assets/parcours_scenarises/calque_assets/$nomImage',
                            ),
                          ),
                        ),
                      )
                          : Image(
                        alignment: Alignment.bottomCenter,
                        image: AssetImage('assets/parcours_scenarises/calque_assets/$nomImage'),
                        fit: BoxFit.fitWidth,
                      ),
                    ),
                  ),
                ),

                // --- 2 & 3. TITRE ET BULLE REGROUPÉS ---
                if (estCalqueIntroduction)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: (tailleEcran.height / 3) - (Device.screenType == ScreenType.tablet ? 120 : 90),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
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

                        // --- Bulle de dialogue ---
                        Align(
                          alignment: Device.screenType == ScreenType.tablet ? Alignment.centerLeft : Alignment.center,
                          child: Padding(
                            padding: EdgeInsets.only(left: Device.screenType == ScreenType.tablet ? 50.0 : 0.0),
                            child: SizedBox(
                              width: Device.screenType == ScreenType.tablet ? tailleEcran.width * 0.75 : tailleEcran.width * 0.90,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxHeight: (tailleEcran.height / 2) + 50,
                                ),
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: SvgPicture.asset(
                                        Device.screenType == ScreenType.tablet
                                            ? 'assets/parcours_scenarises/calque_assets/introduction_enigme_bulle_tablette.svg'
                                            : 'assets/parcours_scenarises/calque_assets/introduction_enigme_bulle_tel.svg',
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                    Padding(
                                      padding: Device.screenType == ScreenType.tablet
                                          ? const EdgeInsets.only(left: 32.0, top: 32.0, right: 64.0, bottom: 115.0)
                                          : const EdgeInsets.only(left: 32.0, top: 32.0, right: 32.0, bottom: 90.0),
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
                                                      child: Icon(
                                                        Icons.search,
                                                        color: AppCouleurs.principale
                                                      )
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
                    bottom: Device.screenType == ScreenType.tablet ? 50 : 22,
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