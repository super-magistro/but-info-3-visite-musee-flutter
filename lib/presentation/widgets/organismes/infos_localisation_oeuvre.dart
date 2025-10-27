import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/oeuvre_parcours.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/oeuvre_apercu.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';
import 'package:visite_musee/presentation/widgets/molecules/localisation_oeuvre_texte.dart';
import 'package:visite_musee/presentation/widgets/molecules/titre_gras.dart';

class InfosLocalisationOeuvre extends StatelessWidget {

  const InfosLocalisationOeuvre({
    required this.nbOeuvresParcours,
    required this.oeuvre,
    required this.indexOeuvreActuelle,
    final Key? key,
  }) : super(key: key);
  final String nbOeuvresParcours;
  final OeuvreParcours oeuvre;
  final String indexOeuvreActuelle;

  @override
  Widget build(final BuildContext context) => Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.only(right: AppEspacements.normal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TitreGras(
                texte: oeuvre.oeuvre!.nom,
                retourALaLigne: true,
              ),
              SizedBox(
                height: AppEspacements.normal,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    OeuvreApercu(
                      image: oeuvre.oeuvre!.imagePrincipale.nom,
                      ombres: true,
                    ),
                    SizedBox(
                      width: AppEspacements.petit,
                    ),
                    Row(
                      children: [
                        Image(
                          image: const AssetImage('assets/icons/icon_flag.png'),
                          color: AppCouleurs.blanc,
                          width: 18.sp,
                        ),
                        SizedBox(
                          width: AppEspacements.petit,
                        ),
                        Texte(contenu: '$indexOeuvreActuelle/$nbOeuvresParcours', taille: AppPolices.normalTexte,),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: AppEspacements.normal,
              ),
              LocalisationOeuvreTexte(
                imageLocalisation: oeuvre.oeuvre!.imageLocalisation!,
                localisation: oeuvre.oeuvre!.localisation!,
                niveau: oeuvre.oeuvre!.salle!.decoupe!.niveau,
                salle: oeuvre.oeuvre!.salle!.nom,
              ),
            ],
          ),
        ),
      ],
    );
}
