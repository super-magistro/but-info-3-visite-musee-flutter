import 'package:flutter/material.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

/**
 * @brief logique du tutoriel pour les parcours + design
 * @
 */

class Tutoriel {
  /* builder auquel il faut passer les targets pour chaque tuto*/
  static TutorialCoachMark buildTutoriel({
    required BuildContext context,
    required List<TargetFocus> targets,
    double opacity = 0.9,
  }) {
    return TutorialCoachMark(
      targets: targets,
      pulseEnable: true,
      colorShadow: Colors.black,
      opacityShadow: opacity,
    );
  }

  /* lance le tuto, execute le builder, il faut juste lui passer un ptit context*/
  static void show({
    required BuildContext context,
    required Map<GlobalKey, String> listeTarget,
  }) {
    final List<TargetFocus> targets = [];
    listeTarget.forEach((key, text) {
      targets
          .add(TargetFocus(identify: key.toString(), keyTarget: key, contents: [
        TargetContent(
          child: Text(text),
        ),
      ]));
    });

    buildTutoriel(context: (context), targets: targets).show(context: context);
  }
}
