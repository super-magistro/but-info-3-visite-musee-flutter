import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';

class noteCarteParcours extends StatelessWidget {
  const noteCarteParcours({
    required this.note,
    required this.nbNotation,
    super.key,
  });

  final double note;
  final int nbNotation;

  @override
  Widget build(final BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: AppEspacements.tresPetit,
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(5, (index) {
              double valeurEtoile = index + 1.0;
              IconData icon;
              if (note >= valeurEtoile) {
                icon = Icons.star;
              } else if (note >= valeurEtoile - 0.5) {
                icon = Icons.star_half;
              } else {
                icon = Icons.star_border;
              }
              return Icon(
                icon,
                color: Colors.white,
                size: 16,
              );
            }),
          ),
          const SizedBox(width: 4),
          Text(
            "($nbNotation)",
            style: AppPolices.corpsDeTexte,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
