import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/note_carte_parcours.dart';

import '../molecules/temps_carte_parcours.dart';

class infoParcoursScenarise extends StatelessWidget {
  const infoParcoursScenarise(
      {required this.note, required this.nbNotation, required this.temps});

  final double? note;
  final int? nbNotation;
  final int? temps;

  @override
  Widget build(final BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 50.w,
            padding: EdgeInsets.only(
              bottom: AppEspacements.tresPetit,
            ),
            child: noteCarteParcours(
              note: note,
              nbNotation: nbNotation,
            ),
          ),
          TempsCarteParcours(
            tempsMinutes: temps,
          ),
        ],
      );
}
