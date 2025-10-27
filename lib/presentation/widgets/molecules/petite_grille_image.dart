import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';

class PetiteGrilleImage extends StatelessWidget {
  const PetiteGrilleImage({required this.images, super.key});

  final List<String> images;

  @override
  Widget build(final BuildContext context) => GridView.builder(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 5,
          mainAxisSpacing: 5,
        ),
        itemCount: 4,
        itemBuilder: (final BuildContext context, final int index) {
          if (index >= images.length) {
            return const SizedBox();
          }
          final Container image = Container(
            decoration: BoxDecoration(
              borderRadius: AppDecoration.normalRadius,
              image: DecorationImage(
                image: ImageStockage(images[index]),
                fit: BoxFit.cover,
              ),
            ),
          );

          if (index == 3) {
            return Stack(
              children: <Widget>[
                image,
                // Ombre avec le nombre d'images restantes👇
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(.5),
                    borderRadius: AppDecoration.normalRadius,
                  ),
                  child: Center(
                    child: Text(
                      '+${images.length - 3}',
                      style: AppPolices.titre3enGras,
                    ),
                  ),
                ),
              ],
            );
          }

          return image;
        },
      );
}
