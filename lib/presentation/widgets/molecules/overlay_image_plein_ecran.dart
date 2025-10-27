import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class OverlayImagePleinEcran extends StatelessWidget {
  const OverlayImagePleinEcran({
    required this.nomImage,
    this.auteur,
    this.legende,
    this.visible = true,
    super.key,
  });

  final String nomImage;
  final String? auteur;
  final String? legende;
  final bool visible;

  @override
  Widget build(final BuildContext context) => Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(
                top: AppEspacements.petit,
                left: AppEspacements.petit,
              ),
              child: IconButton(
                icon: const Icon(Icons.close),
                onPressed: visible
                    ? (() {
                        Navigator.of(context).pop();
                      })
                    : null,
              ),
            ),
          ),
          Container(
            width: 100.w,
            color: AppCouleurs.noirFonce.withValues(
              alpha: 0.8,
            ),
            child: Padding(
              padding: EdgeInsets.all(AppEspacements.normal),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (auteur != null)
                    Texte(
                      contenu: 'Auteur : ${auteur!}',
                      taille: AppPolices.creditTexte,
                    ),
                  if (legende != null)
                    Texte(
                      contenu: 'Légende : ${legende!}',
                      taille: AppPolices.creditTexte,
                    ),
                ],
              ),
            ),
          ),
        ],
      );
}
