import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/details_parcours.dart';
import 'package:visite_musee/presentation/widgets/molecules/indicateur_nombre_oeuvre.dart';
import 'package:visite_musee/presentation/widgets/molecules/tag.dart';
import 'package:visite_musee/presentation/widgets/organismes/info_parcours_scenarise.dart';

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
  Widget build(BuildContext context) {
    final double paddingValue = Device.screenType == ScreenType.tablet
        ? AppEspacements.petit
        : AppEspacements.normal;

    return GestureDetector(
      onTap: onClick,
      child: Container(
        key: const Key('carte-parcours-moment'),
        width: 95.w,
        height: 95.w,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: AppDecoration.normalRadius,
          image: DecorationImage(
            image: ImageStockage(infos.imagePath),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withValues(alpha: 0.6),
              BlendMode.darken,
            ),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.only(
            top: paddingValue,
            left: AppEspacements.normal,
            right: AppEspacements.normal,
            bottom: AppEspacements.normal,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const Spacer(),
              if (isParcoursScenarise) _buildTagsList(),
              SizedBox(height: AppEspacements.petit),
              _buildFooterDetails(),
            ],
          ),
        ),
      ),
    );
  }

  /// Ligne supérieure : [Tag optionnel] | [Note] | [Indicateur Oeuvres]
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tag à gauche (si non scénarisé)
        if (!isParcoursScenarise && tags.isNotEmpty)
          Flexible(
            flex: 2,
            child: Tag(nom: tags[0]),
          ),

        if (isParcoursScenarise)
          Expanded(
            flex: 1,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppEspacements.petit),
              child: infoParcoursScenarise(
                note: infos.note,
                nbNotation: infos.nbNote,
                temps: infos.temps,
              ),
            ),
          ),

        // Indicateur à droite
        IndicateurNombreOeuvre(
          nbOeuvre: infos.nombreEtapesOuOeuvres,
        ),
      ],
    );
  }

  /// Liste horizontale des tags (pour les parcours scénarisés)
  Widget _buildTagsList() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics:
          const NeverScrollableScrollPhysics(), // On laisse l'ellipsis gérer
      child: Row(
        children: tags
            .map((t) => Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Tag(nom: t),
                ))
            .toList(),
      ),
    );
  }

  /// Détails textuels en bas de carte
  Widget _buildFooterDetails() {
    return DetailsParcours(
      description: infos.descriptionCourte,
      nbMaxLigne: 3,
      duree: int.tryParse(infos.duree ?? '0') ?? 0,
      nbOeuvres: infos.nombreEtapesOuOeuvres,
      nomParcours: infos.titre,
    );
  }
}
