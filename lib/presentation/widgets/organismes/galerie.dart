import 'dart:io';

import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';
import 'package:visite_musee/presentation/widgets/atomes/vertical_space.dart';
import 'package:visite_musee/presentation/widgets/molecules/modale_preview_image.dart';


class Galerie extends StatefulWidget {
  final albums;

  const Galerie({
    required this.albums,
    super.key,
  });

  @override
  State<Galerie> createState() => _GalerieState();
}

class _GalerieState extends State<Galerie> {
  var albumSelectionne;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(final BuildContext context) {
    return Column(children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppCouleurs.gris,
          borderRadius: BorderRadius.circular(8),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            value: albumSelectionne,
            hint: const Text("Tous les albums",
                style: TextStyle(color: Colors.white)),
            dropdownColor: AppCouleurs.gris,
            icon: Icon(Icons.arrow_drop_down, color: AppCouleurs.principale),
            items: [
              const DropdownMenuItem(
                value: null, // Représente "Tous"
                child: Text("Tous les albums"),
              ),
              ...widget.albums.keys.map((String nom) {
                return DropdownMenuItem(
                  value: nom,
                  child: Text(nom),
                );
              }),
            ],
            onChanged: (String? nouveauNom) {
              setState(() {
                albumSelectionne = nouveauNom;
              });
            },
          ),
        ),
      ),
      const VerticalSpace(),
      if (albumSelectionne == null)
        ...widget.albums.entries
            .map((entry) => _buildAlbumSection(entry.key, entry.value))
            .toList()
      else
        _buildAlbumSection(albumSelectionne!, widget.albums[albumSelectionne]!),
    ]);
  }
}

// N'oublie pas l'import en haut de ton fichier Galerie.dart !
// import 'package:visite_musee/presentation/widgets/molecules/modale_preview_image.dart';

Widget _buildAlbumSection(String titre, List<String> images) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Texte(contenu: titre, taille: AppPolices.normalTexte)),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: images.length,
        itemBuilder: (context, photoIndex) {
          final cheminImage = images[photoIndex];

          return GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                barrierColor: AppCouleurs.noirFonce,
                builder: (BuildContext context) {
                  return ModalePreviewImage(cheminImage: cheminImage);
                },
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(cheminImage),
                fit: BoxFit.cover,
              ),
            ),
          );
        },
      ),
    ],
  );
}
