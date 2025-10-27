import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/tag.dart';
import 'package:visite_musee/presentation/widgets/molecules/titre_gras.dart';

class InfoParcoursEnCours extends StatelessWidget {
  const InfoParcoursEnCours({
    required this.nomParcours,
    Key? key,
    this.couleurTexte = AppCouleurs.noir,
  }) : super(key: key);

  final String nomParcours;
  final Color couleurTexte;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Tag(
            nom: 'Parcours du moment',
          ),
          SizedBox(
            height: AppEspacements.tresPetit,
          ),
          TitreGras(
            texte: nomParcours,
            couleurTexte: couleurTexte,
            retourALaLigne: true,
          ),
        ],
      );
}
