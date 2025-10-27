import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/filtre.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/icone.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';
import 'package:visite_musee/presentation/widgets/atomes/section_page_accueil.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';
import 'package:visite_musee/presentation/widgets/molecules/tutoriel_visite_libre.dart';

class BandeauExplicationVisiteLibre extends StatelessWidget {
  const BandeauExplicationVisiteLibre({
    required this.imageVisiteLibre,
    super.key,
  });

  final String imageVisiteLibre;

  @override
  Widget build(final BuildContext context) => Column(
        children: <Widget>[
          const SectionPageAccueil(
            texte: 'Explore le musée',
            iconPrimaire: 'assets/icons/icon_compass.png',
            iconSecondaire: 'assets/icons/icon_stars.png',
            iconSecondairePaddingbottom: 15,
          ),
          Padding(
            padding: EdgeInsets.only(
              top: AppEspacements.petit,
            ),
            child: GestureDetector(
              onTap: () async {
                await openTutorial(context);
              },
              child: Container(
                padding: EdgeInsets.all(
                  AppEspacements.normal,
                ),
                decoration: BoxDecoration(
                  image: DecorationImage(
                    colorFilter: AppFiltresSombre.fort,
                    image: ImageStockage(
                      imageVisiteLibre,
                    ),
                    fit: BoxFit.cover,
                  ),
                  borderRadius: AppDecoration.normalRadius,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Padding(
                            padding: EdgeInsets.only(
                              top: AppEspacements.moyenGrand,
                              bottom: AppEspacements.tresPetit,
                            ),
                            child: Texte(
                              contenu: 'Visite libre',
                              taille: AppPolices.titre2,
                            ),
                          ),
                          Texte(
                            contenu:
                                'Tu peux visiter librement le musée et si tu vois une œuvre qui te plaît, scanne-la !',
                            taille: AppPolices.corpsDeTexte,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: AppEspacements.grand),
                    const Opacity(
                      opacity: 0.7,
                      child: Icone(
                        assetName: 'assets/icons/icon_scan.png',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );

  Future<void> openTutorial(final BuildContext context) async {
    await Navigator.of(context, rootNavigator: true).push(
      DialogRoute<TutorielVisiteLibre>(
        context: context,
        builder: (final BuildContext context) => const TutorielVisiteLibre(),
      ),
    );
  }
}
