import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';
import 'package:visite_musee/presentation/widgets/molecules/grille_oeuvre_navigation_conversation.dart';

class AuProgramme extends StatelessWidget {
  const AuProgramme({
    required this.togglePanel,
    this.paddingTitre,
    super.key,
  });

  final void Function() togglePanel;

  // Permet de décaler le titre (ex: EdgeInsets.only(left: 15.w))
  final EdgeInsetsGeometry? paddingTitre;

  @override
  Widget build(final BuildContext context) {
    final double largeurContenuPanneau = 90.w;
    return BlocBuilder<ParcoursCubit, ParcoursState>(
      builder: (final BuildContext context, final ParcoursState parcoursState) {
        final int oeuvresVues =
            (parcoursState as ParcoursEnCoursState).nombreOeuvresVues();
        final int oeuvresTotales = parcoursState.parcours.listeOeuvres.length;
        return Column(
          children: <Widget>[
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: paddingTitre ?? EdgeInsets.zero,
                child: Texte(
                  contenu: 'AU PROGRAMME',
                  taille: AppPolices.paragrapheTexte,
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.only(
                top: AppEspacements.moyenGrand,
                bottom: AppEspacements.moyenGrand,
              ),
              width: largeurContenuPanneau,
              child: Row(
                children: <Widget>[
                  Texte(
                    contenu: '$oeuvresVues sur $oeuvresTotales oeuvres',
                    taille: AppPolices.paragrapheTexte,
                  ),
                ],
              ),
            ),
            SizedBox(
              width: largeurContenuPanneau,
              child: GrilleOeuvreNavigationConversation(
                togglePanel: togglePanel,
              ),
            ),
          ],
        );
      },
    );
  }
}
