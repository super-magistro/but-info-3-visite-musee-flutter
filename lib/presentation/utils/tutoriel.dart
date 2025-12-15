import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

/**
 * @brief logique du tutoriel pour les parcours + design
 * @
 */

class Tutoriel {
  /* builder -> you juste have to give him the targets for each tutoriel */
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
        alignSkip: Alignment.bottomLeft,
        skipWidget: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          margin: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: BoxBorder.all(width: 2.0, color: const Color(0xFFFFFFFF)),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'Passer le tutoriel',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ));
  }

  /* launches the tuto, executes the builder, just need to give it some context*/
  static void show({
    required BuildContext context,
    required Map<GlobalKey, String> listeTarget,
  }) {
    /* liste where we are going to put the steps (tergets) of the tutoriel*/
    final List<TargetFocus> targets = [];
    final double screenHeight = MediaQuery.of(context).size.height;

    listeTarget.forEach((key, text) {
      /* log for the tests */
      developer.log("nouveau target");
      developer.log(key.toString() + " " + text);

      /* we get the position of the element that is currently in focus*/
      final RenderBox box = key.currentContext!.findRenderObject() as RenderBox;
      final Offset position = box.localToGlobal(Offset.zero);

      /* we verify if te element is high or not (no drugs) tu adjust the position of the text*/
      /* we do this because if we don't the text is always above it and then you can't see it if the element is high on the page*/
      final ContentAlign align = position.dy < screenHeight / 2
          /*the element is high so we put the text bellow and vice versa */
          ? ContentAlign.bottom
          : ContentAlign.top;

      /* creation ofTargetFocus for every step of the tutoriel*/
      targets.add(TargetFocus(
          identify: key.toString(),
          keyTarget: key,
          enableOverlayTab: true,
          contents: [
            TargetContent(
              align: align,
              child: Text(text),
            ),
          ]));
    });

    buildTutoriel(context: (context), targets: targets).show(context: context);
  }
}
