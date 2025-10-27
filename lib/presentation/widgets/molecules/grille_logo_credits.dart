import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class GrilleLogoCredits extends StatelessWidget {
  const GrilleLogoCredits({
    required this.logos,
    super.key,
  });

  final Map<String, String> logos;

  @override
  Widget build(final BuildContext context) => GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: AppEspacements.tresGrand,
          crossAxisSpacing: AppEspacements.espacementGrille,
        ),
        physics: const NeverScrollableScrollPhysics(),
        itemBuilder: (final BuildContext context, final int index) {
          {
            final String cheminImage = logos.keys.elementAt(index);
            final String legende = logos[cheminImage]!;
            return Column(
              children: <Widget>[
                Image(
                  image: AssetImage(cheminImage),
                  width: 40.sp,
                  height: 40.sp,
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: AppEspacements.tresPetit),
                    child: Texte(
                      contenu: legende,
                      taille: AppPolices.creditTexte,
                      alignement: TextAlign.center,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ),
              ],
            );
          }
        },
        itemCount: logos.length,
      );
}
