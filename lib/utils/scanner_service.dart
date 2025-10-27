import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:visite_musee/domain/models/oeuvre_parcours.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/cubit/scanMusee/scan_cubit.dart';

class ScannerService {
  final MobileScannerController controller = MobileScannerController();
  final TextEditingController tec = TextEditingController();

  Future<void> validerScanQRCodeOeuvre(
    final BarcodeCapture barcode,
    final ParcoursState parcoursState,
    final BuildContext context,
  ) async {
    final List<dynamic> rawList = barcode.barcodes
        .map((final Barcode barcode) => barcode.rawValue)
        .toList();
    final String rawValue = rawList.first;
    late String oeuvreID;
    if (rawValue.startsWith('https://') ||
        rawValue.startsWith('http://')) {
      final String url = rawValue;
      oeuvreID = url.split('/').last;
    } else {
      final Map<String, dynamic> decoded =
          jsonDecode(rawValue);
      oeuvreID = decoded['oeuvreID'];
    }
    await getIt<ScanCubit>().oeuvreTrouvee(oeuvreID);
    controller.dispose();
    await _allerVersOeuvre(parcoursState, oeuvreID, context);
  }

  Future<void> validerSaisieNumeroOeuvre(
    final ParcoursState parcoursState,
    final BuildContext context,
  ) async {
    final String oeuvreID = tec.text.toUpperCase();

    await getIt<ScanCubit>().oeuvreTrouvee(oeuvreID);

    await _allerVersOeuvre(parcoursState, oeuvreID, context);
  }

  Future<void> _allerVersOeuvre(
    final ParcoursState parcoursState,
    final String oeuvreID,
    final BuildContext context,
  ) async {
    if (parcoursState is ParcoursEnCoursState) {
      final bool oeuvreEstDansParcours = parcoursState.parcours.oeuvres
          .any((final OeuvreParcours oeuvre) => oeuvre.oeuvre!.id == oeuvreID);

      if (oeuvreEstDansParcours) {
        await _oeuvreDansParcours(parcoursState, oeuvreID, context);
      } else {
        await _oeuvreHorsParcours(context);
      }
    } else {
      await _oeuvreHorsParcours(context);
    }
  }

  Future<void> _oeuvreHorsParcours(final BuildContext context) async {
    unawaited(
      Navigator.popAndPushNamed(
        context,
        '/page_info_oeuvre_hors_parcours',
      ),
    );
  }

  Future<void> _oeuvreDansParcours(
    final ParcoursEnCoursState parcoursState,
    final String oeuvreID,
    final BuildContext context,
  ) async {
    int position = -1;

    final List<OeuvreParcours> oeuvres = parcoursState.parcours.oeuvres;

    final OeuvreParcours oeuvre = oeuvres.firstWhere(
      (final OeuvreParcours oeuvre) => oeuvre.oeuvre!.id == oeuvreID,
    );
    position = oeuvre.position;

    unawaited(
      Navigator.popAndPushNamed(
        context,
        '/page_oeuvre_conversation',
      ),
    );

    BlocProvider.of<ParcoursCubit>(context)
      ..allerOeuvrePrecise(position)
      ..validerOeuvreVue(position);

    unawaited(
      Navigator.pushNamed(
        context,
        '/page_info_oeuvre_dans_parcours',
      ),
    );
  }
}
