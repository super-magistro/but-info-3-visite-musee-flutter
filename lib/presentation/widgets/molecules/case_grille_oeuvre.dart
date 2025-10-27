import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/presentation/pages/pages_info_oeuvre/page_detail_oeuvre.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class CaseGrilleOeuvre extends StatelessWidget {
  const CaseGrilleOeuvre({required this.oeuvre, super.key});

  final Oeuvre oeuvre;

  @override
  Widget build(final BuildContext context) => GestureDetector(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute<PageDetailOeuvre>(
              builder: (final BuildContext context) => PageDetailOeuvre(
                dansGrilleOeuvres: true,
                dansParcours: false,
                oeuvre: oeuvre,
              ),
            ),
          );
        },
        child: Stack(
          children: <Widget>[
            Container(
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: <Color>[
                    Colors.black,
                    Colors.black.withOpacity(0.4),
                    Colors.black.withOpacity(0.3),
                    Colors.black.withOpacity(0),
                    Colors.black.withOpacity(0),
                  ],
                ),
              ),
              decoration: BoxDecoration(
                borderRadius: AppDecoration.normalRadius,
                image: DecorationImage(
                  image: ImageStockage(oeuvre.imagePrincipale.nom),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(
                Device.screenType == ScreenType.tablet
                    ? AppEspacements.petit
                    : AppEspacements.normal,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Texte(
                      contenu: oeuvre.nom,
                      taille: AppPolices.titre2.copyWith(
                        fontSize: Device.screenType == ScreenType.tablet
                            ? 16.sp
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}
