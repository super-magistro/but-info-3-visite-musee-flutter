import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_icone_sur_cercle.dart';
import 'package:visite_musee/presentation/widgets/molecules/image_plein_ecran.dart';

class BoutonZoomImage extends StatelessWidget {
  const BoutonZoomImage({required this.oeuvre, super.key});

  final Oeuvre oeuvre;

  @override
  Widget build(final BuildContext context) => BoutonIconeSurCercle(
        image: Image(
          image: const AssetImage('assets/icons/icon_zoom.png'),
          color: AppCouleurs.blanc,
          width: 20.sp,
        ),
        couleurFond: AppCouleurs.blanc,
        onTap: () async {
          await showDialog<Widget>(
            barrierColor: AppCouleurs.noirFonce,
            context: context,
            builder: (final _) => ImagePleinEcran(
              nomImage: oeuvre.imageDeBase.nom,
              auteur: oeuvre.imageDeBase.auteur,
              legende: oeuvre.imageDeBase.legende,
            ),
          );
        },
      );
}
