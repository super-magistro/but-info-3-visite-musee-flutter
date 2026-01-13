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
    required this.tags,
    required this.isParcoursScenarise,
    super.key,
  });

  final InfosCarteParcours infos;
  final List<String> tags;
  final Color couleurMusee;
  final VoidCallback onClick;
  final bool isParcoursScenarise;

  @override
  Widget build(final BuildContext context) => GestureDetector(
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
          // 1. IMAGE DE FOND AVEC OVERLAY SOMBRE
          Positioned.fill(
            child: ClipRRect(
              borderRadius: AppDecoration.normalRadius,
              child: FutureBuilder<String>(
                future: infos.imagePath,
                builder: (context, snapshot) {
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      image: snapshot.hasData
                          ? DecorationImage(
                        image: ImageStockage(snapshot.data!),
                        fit: BoxFit.cover,
                        colorFilter: ColorFilter.mode(
                          Colors.black.withOpacity(0.5),
                          BlendMode.darken,
                        ),
                      )
                          : null,
                      color: Colors.grey.shade800,
                    ),
                  );
                },
              ),
            ),
          ),

          // 2. CONTENU TEXTUEL ET BADGES
          Padding(
            padding: EdgeInsets.all(AppEspacements.normal),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Ligne du haut : Tag unique (si classique) et Compteur
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isParcoursScenarise && tags.isNotEmpty)
                      Tag(nom: tags[0])
                    else
                      const SizedBox.shrink(),
                    IndicateurNombreOeuvre(
                      nbOeuvre: infos.nombreEtapesOuOeuvres,
                    ),
                  ],
                ),

                const Spacer(),

                // Section des Tags (Scénarisés) : Enquête, Facile, Famille...
                if (isParcoursScenarise)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Wrap(
                      spacing: 8.0, // Espace entre les badges
                      runSpacing: 4.0, // Espace si retour à la ligne
                      children: tags.map((t) => Tag(nom: t)).toList(),
                    ),
                  ),

                // Titre, Description et Durée
                DetailsParcours(
                  description: infos.descriptionCourte,
                  nbMaxLigne: 2,
                  duree: infos.duree == null ? 0 : int.parse(infos.duree!),
                  nbOeuvres: infos.nombreEtapesOuOeuvres,
                  nomParcours: infos.titre,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}