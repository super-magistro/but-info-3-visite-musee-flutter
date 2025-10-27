
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/presentation/cubit/scanMusee/scan_cubit.dart';
import 'package:visite_musee/presentation/pages/pages_info_oeuvre/page_detail_oeuvre.dart';
import 'package:visite_musee/presentation/widgets/molecules/popup.dart';
import 'package:visite_musee/presentation/widgets/organismes/contenu_popup_aucune_oeuvre.dart';

class PageInfoOeuvreHorsParcours extends StatefulWidget {
  const PageInfoOeuvreHorsParcours({super.key});

  @override
  State<PageInfoOeuvreHorsParcours> createState() =>
      _PageInfoOeuvreHorsParcoursState();
}

class _PageInfoOeuvreHorsParcoursState
    extends State<PageInfoOeuvreHorsParcours> {
  @override
  Widget build(final BuildContext context) => BlocBuilder<ScanCubit, ScanState>(
        bloc: BlocProvider.of<ScanCubit>(context),
        builder: (final BuildContext context, final ScanState state) {
          if (state is ScanInitiale) {
            return Container();
          } else if (state is ScanChargement) {
            return const CircularProgressIndicator();
          } else if (state is ScanTrouve) {
            final Oeuvre oeuvre = state.oeuvre;

            return PageDetailOeuvre(
              oeuvre: oeuvre,
              dansParcours: false,
            );
          } else {
            return const Popup(
              assetName: 'assets/icons/icon_ampoule.png',
              body: ContenuPopupAucuneOeuvre(
              ),
            );
          }
        },
      );
}
