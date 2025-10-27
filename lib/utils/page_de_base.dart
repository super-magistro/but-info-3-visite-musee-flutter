import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/organismes/menu_bas.dart';

class PageDeBase extends StatelessWidget {
  const PageDeBase({
    required this.children,
    this.sansMarge = false,
    this.sansMenu = false,
    this.safeAreaBottom = false,
    this.safeAreaTop = false,
    this.numeroOnglet = 0,
    super.key,
  });

  final List<Widget> children;
  final bool sansMarge;
  final bool sansMenu;
  final int numeroOnglet;

  final bool safeAreaBottom;
  final bool safeAreaTop;

  @override
  Widget build(final BuildContext context) => Scaffold(
        backgroundColor: AppCouleurs.noir,
        body: SafeArea(
          bottom: safeAreaBottom,
          top: safeAreaTop,
          child: Stack(
            children: <Widget>[
              if (!sansMenu)
                MenuBas(
                  indexOngletActif: numeroOnglet,
                )
              else
                Container(),
              Padding(
                padding: EdgeInsets.only(
                  left: sansMarge ? 0 : AppEspacements.moyenGrand,
                  right: sansMarge ? 0 : AppEspacements.moyenGrand,
                  top: sansMarge ? 0 : AppEspacements.moyenGrand,
                ),
                child: Stack(
                  children: children,
                ),
              ),
            ],
          ),
        ),
      );
}
