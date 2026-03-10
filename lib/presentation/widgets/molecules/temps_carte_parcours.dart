import 'package:flutter/material.dart';

import '../../styles/espacements.dart';
import '../../styles/polices.dart';

class TempsCarteParcours extends StatelessWidget {
  const TempsCarteParcours({
    required this.tempsMinutes,
    super.key,
  });

  final int? tempsMinutes;

  String _formatterTemps(int minutes) {
    final heures = minutes ~/ 60;
    final resteMinutes = minutes % 60;

    if (heures > 0) {
      return "${heures}h${resteMinutes > 0 ? resteMinutes.toString().padLeft(2, '0') : ""}";
    }
    return "${minutes} min";
  }

  @override
  Widget build(BuildContext context) {
    if (tempsMinutes == null) {
      return Padding(
        padding: EdgeInsets.only(bottom: AppEspacements.tresPetit),
        child: Text(
          "-",
          style: AppPolices.corpsDeTexte.copyWith(color: Colors.white70),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(
        bottom: AppEspacements.tresPetit,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.access_time,
            color: Colors.white,
            size: 16,
          ),
          const SizedBox(width: 4),
          Text(
            _formatterTemps(tempsMinutes!),
            style: AppPolices.corpsDeTexte,
          ),
        ],
      ),
    );
  }
}
