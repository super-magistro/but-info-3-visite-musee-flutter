import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class DetailsParcours extends StatelessWidget {
  const DetailsParcours({
    required this.description,
    required this.nbOeuvres,
    required this.duree,
    required this.nomParcours,
    super.key,
    this.nbMaxLigne = 100,
  });

  final String description;
  final int nbMaxLigne;
  final int nbOeuvres;
  final int duree;

  final String nomParcours;

  @override
  Widget build(final BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 100.w,
            padding: EdgeInsets.only(
              bottom: AppEspacements.tresPetit,
            ),
            child: Texte(
              contenu: nomParcours,
              taille: AppPolices.titre2,
            ),
          ),
          Text(
            description,
            style: AppPolices.corpsDeTexte,
            maxLines: nbMaxLigne,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      );
}
