import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/cubit/app/app_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/filtre.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';

import '../../../domain/models/parcours.dart';
import '../../../domain/models/parcours_scenarise.dart';
import '../../../domain/viewmodels/infos_carte_parcours_viewmodel.dart';
import '../../../routes/app_router.dart';

class GrilleOeuvreNavigationConversation extends StatefulWidget {
  const GrilleOeuvreNavigationConversation({
    required this.togglePanel,
    super.key,
  });

  final void Function() togglePanel;

  @override
  State<GrilleOeuvreNavigationConversation> createState() =>
      _GrilleOeuvreNavigationConversationState();
}

class _GrilleOeuvreNavigationConversationState
    extends State<GrilleOeuvreNavigationConversation> {
  @override
  Widget build(final BuildContext context) =>
      BlocBuilder<ParcoursCubit, ParcoursState>(
        builder:
            (final BuildContext context, final ParcoursState parcoursState) {
          if (parcoursState is! ParcoursEnCoursState) {
            return const SizedBox();
          }

          return GridView.builder(
            padding: EdgeInsets.zero,
            itemCount: parcoursState.parcours.listeOeuvres.length,
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              crossAxisSpacing: 3.w,
              mainAxisSpacing: 3.w,
              maxCrossAxisExtent: 20.w,
            ),
            itemBuilder: (final BuildContext context, final int index) {
              final bool colorFilterCondition =
                  ((index != (parcoursState.oeuvreActuelle as num) &&
                              parcoursState.oeuvresVues[index] == false) ||
                          parcoursState.oeuvresVues[index] == false) &&
                      index != parcoursState.oeuvreActuelle;

              return GestureDetector(
                onTap: () async {
                  if (index == parcoursState.oeuvreActuelle) {
                    widget.togglePanel();
                  } else {
                    BlocProvider.of<AppCubit>(context)
                        .utilisateurAFiniTutoAuProgramme();
                    widget.togglePanel();

                    context.read<ParcoursCubit>().allerOeuvrePrecise(index);

                    await Navigator
                        .pushNamed(
                      context,
                      '/page_oeuvre_conversation',
                      arguments: PageDetailParcoursArguments(
                        context.read<ParcoursCubit>().state.parcours!.isScenarise
                            ? InfosCarteParcours.fromScenarise(context.read<ParcoursCubit>().state.parcours! as ParcoursScenarise)
                            : InfosCarteParcours.fromParcours(context.read<ParcoursCubit>().state.parcours!as Parcours),
                        false,
                        context.read<ParcoursCubit>().state.parcours!.isScenarise,
                      ),
                    );
                  }
                  if (parcoursState.oeuvresVues[index] ?? false) {
                    await Navigator.pushNamed(
                      context,
                      '/page_info_oeuvre_dans_parcours',
                    );
                  }
                },
                child: Stack(
                  children: <Widget>[
                    Container(
                      width:
                          Device.screenType == ScreenType.tablet ? 20.h : 10.h,
                      height:
                          Device.screenType == ScreenType.tablet ? 20.h : 10.h,
                      decoration: BoxDecoration(
                        border: index == parcoursState.oeuvreActuelle
                            ? Border.all(
                                color: AppCouleurs.principale,
                                width: 3,
                              )
                            : null,
                        image: DecorationImage(
                          // Griser la case ?
                          colorFilter: colorFilterCondition
                              ? AppFiltresSombre.fort
                              : null,
                          image: ImageStockage(
                            parcoursState.parcours.listeOeuvres[index].oeuvre!
                                .imagePrincipale.nom,
                          ),
                          fit: BoxFit.cover,
                        ),
                        borderRadius: AppDecoration.normalRadius,
                      ),
                    ),
                    if (parcoursState.oeuvresVues[index] ?? false)
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                          padding: EdgeInsets.all(
                            Device.screenType == ScreenType.tablet ? 20.0 : 7.0,
                          ),
                          child: Container(
                            width: AppEspacements.moyenGrand,
                            height: AppEspacements.moyenGrand,
                            decoration: BoxDecoration(
                              color: AppCouleurs.principale,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check,
                              size: AppEspacements.normal,
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(),
                  ],
                ),
              );
            },
          );
        },
      );
}
