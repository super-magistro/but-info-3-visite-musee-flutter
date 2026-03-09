import 'package:flutter/cupertino.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/models/oeuvre_parcours.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/domain/viewmodels/parcours_interface.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';

class EnQuelquesMots extends StatelessWidget {
  // ignore: prefer_const_constructors_in_immutables
  EnQuelquesMots({required this.oeuvre, super.key, this.parcours});

  final Oeuvre oeuvre;
  final ParcoursInterface? parcours;
  late final String descriptionOeuvre;

  void loadDescriptionOeuvre() {
    if (parcours != null) {
      final List<OeuvreParcours> oeuvreDansLeParcoursListe =
          parcours!.listeOeuvres
              .where(
                (final OeuvreParcours oeuvreParcours) =>
                    oeuvreParcours.oeuvreId == oeuvre.id,
              )
              .toList();

      if (oeuvreDansLeParcoursListe.isEmpty) {
        descriptionOeuvre = oeuvre.description;
        return;
      }

      final OeuvreParcours oeuvreDansLeParcours =
          oeuvreDansLeParcoursListe.first;

      if (oeuvreDansLeParcours.personnalisation.description != null) {
        descriptionOeuvre = oeuvreDansLeParcours.personnalisation.description!;
      } else {
        descriptionOeuvre = oeuvre.description;
      }
    } else {
      descriptionOeuvre = oeuvre.description;
    }
  }

  @override
  Widget build(final BuildContext context) {
    loadDescriptionOeuvre();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        FittedBox(
          fit: BoxFit.fitWidth,
          child: Row(
            children: <Widget>[
              Text('En quelques mots', style: AppPolices.titre2),
              SizedBox(
                width: AppEspacements.espacementIconeTitre,
              ),
              Padding(
                padding: EdgeInsets.only(bottom: AppEspacements.normal),
                child: Image(
                  image: const AssetImage('assets/icons/icon_highlight.png'),
                  color: AppCouleurs.principale,
                  width: Device.screenType == ScreenType.tablet ? 5.w : 7.w,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 8.px,
        ),
        Text(
          descriptionOeuvre,
          style: AppPolices.corpsDeTexte,
        ),
      ],
    );
  }
}
