import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/presentation/cubit/bool_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/anecdotes_de_l_avatar.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_scan.dart';
import 'package:visite_musee/presentation/widgets/organismes/conversation_detail_oeuvre_parcours.dart';
import 'package:visite_musee/presentation/widgets/organismes/conversation_detail_oeuvre_scan.dart';
import 'package:visite_musee/presentation/widgets/organismes/conversation_detail_oeuvre_visite_libre.dart';
import 'package:visite_musee/presentation/widgets/organismes/en_quelques_mots.dart';

class ContenuDetailOeuvre extends StatelessWidget {
  ContenuDetailOeuvre(
      {required this.oeuvre,
      required this.dansParcours,
      required this.dansGrilleOeuvres,
      super.key});

  final Oeuvre oeuvre;
  final bool dansParcours;
  final bool dansGrilleOeuvres;

  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(final BuildContext context) {
    final BoolCubit afficherScanCubit = BoolCubit(false);

    Future<void> scrollVersLeBas() async {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }


    return BlocProvider(
      create: (final BuildContext context) => afficherScanCubit,
      child: SingleChildScrollView(
        controller: _scrollController,
        child: Stack(
          children: <Widget>[
            Column(
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.only(
                    top: 20,
                    left: AppEspacements.espacementLateralPage,
                    right: AppEspacements.espacementLateralPage,
                  ),
                  child: EnQuelquesMots(
                    oeuvre: oeuvre,
                    parcours: context.read<ParcoursCubit>().state
                            is ParcoursEnCoursState
                        ? (context.read<ParcoursCubit>().state
                                as ParcoursEnCoursState)
                            .parcours
                        : null,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    top: 40,
                    left: AppEspacements.espacementLateralPage,
                    right: AppEspacements.espacementLateralPage,
                  ),
                  child: const TitreAnecdotesDeLAvatar(),
                ),
                if (dansGrilleOeuvres)
                  ConversationDetailOeuvreVisiteLibre(
                    oeuvre: oeuvre,
                    afficherBoutonScan: () async {
                      afficherScanCubit.toggle();
                      await scrollVersLeBas();
                      },
                  ),
                if (!dansGrilleOeuvres && !dansParcours)
                  ConversationDetailOeuvreScan(
                    oeuvre: oeuvre,
                  ),
                if (dansParcours)
                  ConversationDetailOeuvreParcours(oeuvre: oeuvre),
                Padding(padding: EdgeInsets.all(20.sp)),
              ],
            ),
            BlocBuilder<BoolCubit, bool>(
              builder: (final BuildContext context,
                  final bool boutonScanEstAffiche) {
                if (boutonScanEstAffiche) {
                  return const Positioned(
                    bottom: 30,
                    right: 30,
                    child: BoutonScan(
                      indexOngletActif: 1,
                      popRoute: true,
                    ),
                  );
                }
                return const SizedBox();
              },
            ),
          ],
        ),
      ),
    );
  }
}
