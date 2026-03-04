import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class noteCarteParcours extends StatelessWidget {
  const noteCarteParcours({
    required this.note,
    required this.nbNotation,
  });

  final int note;
  final int nbNotation;

  String get etoiles {
    int noteAjustee = note.clamp(0, 5);

    String pleines = '★' * noteAjustee;
    String vides = '☆' * (5 - noteAjustee);

    return '$pleines$vides';
  }

  @override
  Widget build(final BuildContext context) => Padding(
    padding: EdgeInsets.only(
      bottom: AppEspacements.tresPetit,
    ),
    child: Text(
      "$etoiles ($nbNotation)",
      style: AppPolices.corpsDeTexte,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
  );
}
