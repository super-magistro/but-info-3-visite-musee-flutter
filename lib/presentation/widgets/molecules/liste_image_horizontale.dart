import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';

class ListeImageHorizontale extends StatelessWidget {
  const ListeImageHorizontale({required this.images, super.key});

  final List<String> images;

  @override
  Widget build(final BuildContext context) => GridView.builder(
        scrollDirection: Axis.horizontal,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 1,
          mainAxisSpacing: AppEspacements.petit,
        ),
        itemCount: images.length,
        itemBuilder: (final BuildContext context, final int index) => Container(
          decoration: BoxDecoration(
            borderRadius: AppDecoration.normalRadius,
            image: DecorationImage(
              image: ImageStockage(images[index]),
              fit: BoxFit.cover,
            ),
          ),
        ),
      );
}
