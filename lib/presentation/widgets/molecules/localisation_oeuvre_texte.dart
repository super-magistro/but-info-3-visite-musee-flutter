import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';
import 'package:visite_musee/presentation/widgets/molecules/image_modale.dart';

class LocalisationOeuvreTexte extends StatelessWidget {
  const LocalisationOeuvreTexte({
    required this.localisation,
    required this.niveau,
    required this.salle,
    required this.imageLocalisation,
    Key? key,
  }) : super(key: key);
  final String localisation;
  final String niveau;
  final String salle;
  final String imageLocalisation;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.8,
              ),
              child: Texte(
                contenu: 'Comment me trouver ?',
                taille: AppPolices.titre3,
              ),
            ),
            SizedBox(
              width: AppEspacements.normal,
            ),
            GestureDetector(
              onTap: () async {
                await showDialog<Widget>(
                  context: context,
                  builder: (_) => ImageModale(image: imageLocalisation),
                );
              },
              child: Icon(
                Icons.info_outline_rounded,
                color: AppCouleurs.blanc,
                size: 21.sp,
              ),
            )
          ],
        ),
        Texte(
          contenu: localisation,
          taille: AppPolices.petitTexte,
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: AppEspacements.petit),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Image(
                    image: const AssetImage('assets/icons/icon_floors.png'),
                    color: AppCouleurs.blanc,
                    width: 22.sp,
                  ),
                  SizedBox(
                    width: AppEspacements.petit,
                  ),
                  Text(
                    'Niveau $niveau',
                    textAlign: TextAlign.center,
                    style: AppPolices.normalTexte,
                  ),
                ],
              ),
              Row(
                children: [
                  Image(
                    image: const AssetImage('assets/icons/icon_map.png'),
                    color: AppCouleurs.blanc,
                    width: 22.sp,
                  ),
                  SizedBox(
                    width: AppEspacements.petit,
                  ),
                  Text(
                    salle,
                    textAlign: TextAlign.center,
                    style: AppPolices.normalTexte,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
