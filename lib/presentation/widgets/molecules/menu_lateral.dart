import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/bouton_menu_lateral.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class MenuLateral extends StatelessWidget {
  const MenuLateral({
    super.key,
  });

  @override
  Widget build(final BuildContext context) => Drawer(
        backgroundColor: AppCouleurs.noir,
        child: Padding(
          padding: const EdgeInsets.only(top: 50),
          child: ListView(
            padding: EdgeInsets.zero,
            children: <Widget>[
              Center(
                child: Texte(
                  contenu: 'Menu',
                  taille: AppPolices.titre3enGras,
                ),
              ),
              const Padding(padding: EdgeInsets.only(top: 50)),
              const BoutonMenuLateral(
                texte: 'Crédits',
                iconPrimaire: 'assets/icons/icon_credit.png',
                iconSecondaire: 'assets/icons/icon_road.png',
                iconSecondairePaddingtop: 30,
                chemin: '/credits',
              ),
            ],
          ),
        ),
      );
}
