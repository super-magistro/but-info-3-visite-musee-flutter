import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';

class ImageParcoursDetaillee extends StatelessWidget {
  const ImageParcoursDetaillee({
    required this.nomParcours,
    required this.image,
    required this.nombreOeuvre,
    required this.duree,
    super.key,
  });

  final String nomParcours;
  final String image;

  final int nombreOeuvre;
  final int duree;

  @override
  Widget build(final BuildContext context) {
    final double tailleImageDuHaut = MediaQuery.of(context).size.width <
            MediaQuery.of(context).size.height / 2
        ? MediaQuery.of(context).size.width
        : MediaQuery.of(context).size.height / 2;

    return Container(
      height: tailleImageDuHaut,
      width: MediaQuery.of(context).size.width,
      foregroundDecoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: <Color>[
            Colors.black,
            Colors.black.withOpacity(1),
            Colors.black.withOpacity(0.5),
            Colors.black.withOpacity(0.3),
            Colors.black.withOpacity(0.15),
          ],
        ),
      ),
      decoration: BoxDecoration(
        image: DecorationImage(
          image: ImageStockage(image),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
