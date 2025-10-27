import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/section_page_accueil.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class CreditPhoto extends StatelessWidget {
  const CreditPhoto({
    required this.credits,
    super.key,
  });

  final String credits;

  @override
  Widget build(final BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionPageAccueil(
            texte: 'Crédits Photographiques',
            iconPrimaire: 'assets/icons/icon_star.png',
            iconSecondaire: 'assets/icons/icon_road.png',
            iconSecondairePaddingtop: 30,
          ),
          Texte(
            contenu: credits,
            taille: AppPolices.petitTexte,
          ),
        ],
      );
}
