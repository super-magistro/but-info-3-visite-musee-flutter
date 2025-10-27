import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';

class BarreTelechargementSynchronisation extends StatelessWidget {
  const BarreTelechargementSynchronisation({
    required this.pourcentage, super.key,
  });

  final double pourcentage;

  @override
  Widget build(final BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: AppEspacements.petit),
    child: Align(
      alignment: Alignment.bottomCenter,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            Text(
              'Chargement ...',
              style : AppPolices.normalTexte,
            ),
            Text(
              '${pourcentage.round()}%',
              style: AppPolices.normalTexte,
            ),
            SizedBox(
              width : MediaQuery.of(context).size.width * 0.9,
              child: LinearProgressIndicator(
                color: AppCouleurs.principale,
                value: pourcentage / 100,
                minHeight: 10,
                semanticsLabel: 'Progression du téléchargement',
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        ),
        ),
  );

}
