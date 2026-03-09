import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/pages/pages_info_oeuvre/page_detail_oeuvre.dart';

class PageInfoOeuvreDansParcours extends StatefulWidget {
  const PageInfoOeuvreDansParcours({super.key});

  @override
  State<PageInfoOeuvreDansParcours> createState() =>
      _PageInfoOeuvreDansParcoursState();
}

class _PageInfoOeuvreDansParcoursState
    extends State<PageInfoOeuvreDansParcours> {
  @override
  Widget build(final BuildContext context) =>
      BlocBuilder<ParcoursCubit, ParcoursState>(
        buildWhen:
            (final ParcoursState previous, final ParcoursState current) =>
                previous != current,
        builder:
            (final BuildContext context, final ParcoursState parcoursState) {
          if (parcoursState is ParcoursEnCoursState) {
            final Oeuvre oeuvre = parcoursState
                .parcours.listeOeuvres[parcoursState.oeuvreActuelle].oeuvre!;

            final int tailleParcours =
                parcoursState.parcours.listeOeuvres.length;

            return PageDetailOeuvre(
              oeuvre: oeuvre,
              dansParcours: true,
            );
          } else {
            return const Text("Impossible d'afficher les infos sur l'oeuvre");
          }
        },
      );
}
