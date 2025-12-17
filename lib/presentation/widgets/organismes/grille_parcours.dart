import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/domain/models/parcours_scenarise.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/section_page_accueil.dart';
import 'package:visite_musee/presentation/widgets/molecules/section_parcours_page_accueil_tablette.dart';
import 'package:visite_musee/presentation/widgets/molecules/section_parcours_page_accueil_telephone.dart';

class GrilleParcours extends StatelessWidget {
  const GrilleParcours({
    required this.parcours,
    required this.parcoursMoment,
    required this.musee,
    this.parcoursScenarises,
    super.key,
  });

  final List<Parcours> parcours;
  final Parcours parcoursMoment;
  final Musee musee;
  final List<ParcoursScenarise>? parcoursScenarises;

  @override
  Widget build(final BuildContext context) {
    final List<Parcours> parcoursGrilleMobile = <Parcours>[];

    for (final Parcours unParcours in parcours) {
      if (unParcours.id != parcoursMoment.id) {
        parcoursGrilleMobile.add(unParcours);
      }
    }

    return Column(
      children: <Widget>[
        const SectionPageAccueil(
          texte: 'Je te guide',
          iconPrimaire: 'assets/icons/icon_star.png',
          iconSecondaire: 'assets/icons/icon_road.png',
          iconSecondairePaddingtop: 30,
        ),
        Padding(
          padding: EdgeInsets.only(
            bottom: AppEspacements.petit,
          ),
          child: SizedBox(
            width: 92.w,
            child: RichText(
              text: TextSpan(
                text:
                    "Je t'ai confectionné des parcours pour découvrir le musée avec moi.",
                style: AppPolices.corpsDeTexte,
              ),
            ),
          ),
        ),
        if (Device.screenType == ScreenType.tablet)
          SectionParcoursPageAccueilTablette(
            parcoursMoment: parcoursMoment,
            parcours: parcours,
            musee: musee,
            parcoursScenarises: parcoursScenarises,
          )
        else
          SectionParcoursPageAccueilTelephone(
            parcoursMoment: parcoursMoment,
            parcours: parcours,
            musee: musee,
            parcoursScenarises: parcoursScenarises,
          ),
      ],
    );
  }
}
