import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/details_parcours.dart';
import 'package:visite_musee/presentation/widgets/molecules/indicateur_nombre_oeuvre.dart';
import 'package:visite_musee/presentation/widgets/molecules/tag.dart';

import '../../../domain/viewmodels/infos_carte_parcours_viewmodel.dart';
import '../atomes/image_stockage.dart';

class CarteParcoursDetaillee extends StatelessWidget {
  const CarteParcoursDetaillee({
    required this.infos,
    required this.couleurMusee,
    required this.onClick,
    super.key,
    required this.tags,
    required this.isParcoursScenarise,
  });

  final InfosCarteParcours infos;
  final List<String> tags;
  final Color couleurMusee;
  final VoidCallback onClick;
  final bool isParcoursScenarise;

  @override
  Widget build(final BuildContext context) => SizedBox(
        child: GestureDetector(
          onTap: onClick,
          child: Container(
            key: const Key('carte-parcours-moment'),
            width: 95.w,
            height: 95.w,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: AppDecoration.normalRadius,
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: AppDecoration.normalRadius,
                    child: FutureBuilder<String>(
                      future: infos.imagePath,
                      builder: (context, snapshot) {
                        if (snapshot.hasData && snapshot.data != null) {
                          return DecoratedBox(
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: ImageStockage(
                                  snapshot.data!,
                                ),
                                fit: BoxFit.cover,
                                colorFilter: ColorFilter.mode(
                                  Colors.black.withOpacity(0.6),
                                  BlendMode.darken,
                                ),
                              ),
                            ),
                          );
                        } else {
                          // Si chargement en cours ou erreur
                          return Container(color: Colors.grey.shade300);
                        }
                      },
                    ),
                  ),
                ),

                // 2. LE CONTENU TEXTUEL
                Padding(
                  padding: EdgeInsets.only(
                    top: Device.screenType == ScreenType.tablet
                        ? AppEspacements.petit
                        : AppEspacements.normal,
                    left: AppEspacements.normal,
                    right: AppEspacements.normal,
                    bottom: AppEspacements.normal,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            if (!isParcoursScenarise)
                              Flexible(
                                flex: 2,
                                child: Tag(
                                  nom: tags[0],
                                ),
                              ),
                            if (isParcoursScenarise)
                              Flexible(flex: 2, child: Container()),
                            Flexible(
                              child: IndicateurNombreOeuvre(
                                // On utilise les infos du ViewModel
                                nbOeuvre: infos.nombreEtapesOuOeuvres,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Spacer(),
                      if (isParcoursScenarise)
                        if (isParcoursScenarise)
                          SizedBox(
                            width: double.infinity,
                            child: Text.rich(
                              TextSpan(
                                children: tags.map((t) {
                                  return WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Padding(
                                      padding:
                                          const EdgeInsets.only(right: 8.0),
                                      child: Tag(
                                        nom: t,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                height: 1.2,
                              ),
                            ),
                          ),
                      SizedBox(height: AppEspacements.petit),
                      DetailsParcours(
                        description: infos.descriptionCourte,
                        nbMaxLigne: 3,
                        duree:
                            infos.duree == null ? 0 : int.parse(infos.duree!),
                        nbOeuvres: infos.nombreEtapesOuOeuvres,
                        nomParcours: infos.titre,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
