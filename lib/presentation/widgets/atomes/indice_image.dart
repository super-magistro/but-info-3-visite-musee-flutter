import 'package:flutter/material.dart';

/**
 * @brief: atome that contains the visual clues to a quizz (just the image)
 * if the clue hasn't been discovered, the image of a present is shown instead.
 */

class IndiceImage extends StatelessWidget {
  const IndiceImage({
    super.key,
    required this.lienImage,
    required this.decouvert,
  });

  final String lienImage;
  final bool decouvert;

  @override
  Widget build(BuildContext context) {
    /* responsive sizing */
    final size = MediaQuery.sizeOf(context).width * 0.09;
    return Image.asset(
      decouvert
          ? "assets/data/images/$lienImage"
          : "assets/data/images/cadeauIndiceferme.png",
      width: size,
      height: size,
      fit: BoxFit.contain,
      //color: decouvert ? null : Colors.black,
      colorBlendMode: decouvert ? null : BlendMode.saturation,
    );
  }
}
