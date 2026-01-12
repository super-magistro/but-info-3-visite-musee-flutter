import 'dart:io';

import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';
import 'package:visite_musee/presentation/styles/polices.dart';

class Galerie extends StatelessWidget {
  final dynamic albums;

  const Galerie({
    required this.albums,
    super.key,
  });

  @override
  Widget build(final BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: albums.keys.length,
      itemBuilder: (context, index) {
        final String nomAlbum = albums.keys.elementAt(index);
        final List<String> photosAlbum = albums[nomAlbum]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Texte(
                  contenu: nomAlbum,
                  taille: AppPolices.normalTexte)
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: photosAlbum.length,
              itemBuilder: (context, photoIndex) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(photosAlbum[photoIndex]),
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
