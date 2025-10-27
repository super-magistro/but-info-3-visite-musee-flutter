import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';

class TitreParcours extends StatelessWidget {
  const TitreParcours({
    super.key,
  });

  @override
  Widget build(final BuildContext context) =>
      BlocBuilder<ParcoursCubit, ParcoursState>(
        builder:
            (final BuildContext context, final ParcoursState parcoursState) =>
                Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppEspacements.normal,
          ),
          child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.5,
            child: Text(
              parcoursState.parcours!.titre,
              style: AppPolices.titre3.copyWith(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      );
}
