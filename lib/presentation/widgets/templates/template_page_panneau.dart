import 'package:flutter/material.dart';
import 'package:visite_musee/domain/models/image_musee.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_retour.dart';
import 'package:visite_musee/presentation/widgets/molecules/panneau.dart';
import 'package:visite_musee/presentation/widgets/organismes/header_page_panneau.dart';
import 'package:visite_musee/utils/page_de_base.dart';

class TemplatePagePanneau extends StatelessWidget {
  const TemplatePagePanneau({
    required this.nomOeuvre,
    required this.contenu,
    required this.image,
    required this.onBackPressed,
    this.afficherBoutonRetour = true,
    this.dateOeuvre,
    this.auteurOeuvre,
    this.barreBoutons,
    super.key,
  });

  final String nomOeuvre;

  final String? dateOeuvre;
  final String? auteurOeuvre;
  final Widget contenu;
  final ImageMusee image;

  final void Function() onBackPressed;

  final bool afficherBoutonRetour;

  final Widget? barreBoutons;

  @override
  Widget build(final BuildContext context) => PageDeBase(
        sansMarge: true,
        sansMenu: true,
        children: <Widget>[
          HeaderPagePanneau(
            nomOeuvre: nomOeuvre,
            dateOeuvre: dateOeuvre,
            auteurOeuvre: auteurOeuvre,
            image: image,
          ),
          if (afficherBoutonRetour)
            SafeArea(
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: BoutonRetour(
                    onTap: onBackPressed,
                  ),
                ),
              ),
            ),
          Panneau(
            taillePanneau: 30,
            barreBoutons: barreBoutons,
            child: contenu,
          ),
        ],
      );
}
