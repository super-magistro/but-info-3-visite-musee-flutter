import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class TitreGras extends StatelessWidget {
  const TitreGras({
    required this.texte,
    super.key,
    this.couleurTexte = AppCouleurs.blanc,
    this.retourALaLigne = false,
  });

  final String texte;
  final Color couleurTexte;
  final bool retourALaLigne;

  @override
  Widget build(final BuildContext context) => Column(
        crossAxisAlignment: retourALaLigne
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: <Widget>[
          if (retourALaLigne)
            Texte(
              contenu: texte,
              taille: AppPolices.titre1.copyWith(
                color: couleurTexte,
              ),
            )
          else
            Text(
              texte,
              style: AppPolices.titre1
                  .copyWith(color: couleurTexte, fontSize: 23.sp),
              textAlign: TextAlign.center,
            ),
        ],
      );
}
