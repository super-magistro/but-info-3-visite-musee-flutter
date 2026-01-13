import 'package:flutter/material.dart';

import '../../styles/couleurs.dart';
import '../../styles/polices.dart';

class PopUpPlan extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
        backgroundColor: AppCouleurs.noir,
        contentPadding: EdgeInsets.all(10.0),
        children: <Widget>[
          Row(mainAxisAlignment: MainAxisAlignment.end, children: <Widget>[
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Icon(Icons.close, size: AppPolices.grandTitre.fontSize),
            )
          ]),
        ]);
  }
}
