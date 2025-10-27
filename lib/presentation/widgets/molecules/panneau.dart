import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/radius.dart';

class Panneau extends StatelessWidget {
  const Panneau({
    required this.child,
    super.key,
    this.taillePanneau = 40,
    this.barreBoutons,
  });

  // taille en pourcentage de la hauteur de l'écran
  final int taillePanneau;
  final Widget child;
  final Widget? barreBoutons;

  @override
  Widget build(final BuildContext context) {
    final double espacementBarreBouton = AppEspacements.moyenGrand;
    return Column(
      children: <Widget>[
        Flexible(
          flex: 10,
          child: Container(),
        ),
        Expanded(
          flex: taillePanneau,
          child: Stack(
            children: <Widget>[
              Padding(
                padding: EdgeInsets.only(top: espacementBarreBouton),
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppCouleurs.noir,
                    borderRadius: BorderRadius.vertical(
                      top: AppRadius.normalRadius,
                    ),
                  ),
                  height: double.infinity,
                  child: Padding(
                    padding: EdgeInsets.only(top: AppEspacements.normal),
                    child: child,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: barreBoutons != null
                    ? SizedBox(
                        height: espacementBarreBouton * 2,
                        child: barreBoutons,
                      )
                    : Container(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
