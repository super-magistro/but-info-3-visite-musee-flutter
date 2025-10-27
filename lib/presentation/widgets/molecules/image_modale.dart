import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';

class ImageModale extends StatelessWidget {

  const ImageModale({
    required this.image,
    Key? key,
  }) : super(key: key);
  final String image;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppCouleurs.principale,
      ),
      backgroundColor: Colors.black,
      body: InteractiveViewer(
        maxScale: 10,
        child: Center(
          child: Container(
              decoration: BoxDecoration(
                  image: DecorationImage(
                      image: ImageStockage(image)
                  )
              )
          ),
        ),
      ),
    );
  }
}
