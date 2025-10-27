import 'package:flutter/cupertino.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class NosCollections extends StatelessWidget {
  const NosCollections({
    super.key,
  });

  @override
  Widget build(final BuildContext context) => Padding(
        padding: EdgeInsets.only(
          top: 4.h,
        ),
        child: Row(
          children: <Widget>[
            Image(
              image: const AssetImage('assets/icons/icon_star.png'),
              color: AppCouleurs.principale,
              width: 7.5.w,
            ),
            SizedBox(
              width: AppEspacements.espacementIconeTitre,
            ),
            Texte(
              contenu: 'Nos collections',
              taille: AppPolices.grandTitre,
            ),
          ],
        ),
      );
}
