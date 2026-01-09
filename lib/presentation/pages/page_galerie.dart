import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../styles/couleurs.dart';
import '../styles/espacements.dart';
import '../widgets/atomes/vertical_space.dart';
import '../widgets/organismes/bienvenue_galerie.dart';
import '../widgets/organismes/menu_bas.dart';

class PageGalerie extends StatefulWidget {
  const PageGalerie({
    super.key,
  });

  @override
  State<PageGalerie> createState() => _PageGalerieState();
}

class _PageGalerieState extends State<PageGalerie> {

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(final BuildContext context) => Scaffold(
    backgroundColor: AppCouleurs.noir,
    body: SafeArea(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(
              bottom: 2.h,
            ),
            child: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppEspacements.espacementLateralPage,
                  ),
                  child: Column(
                    children: <Widget>[
                      BienvenueGalerie(),
                      const VerticalSpace(),
                      SizedBox(
                        height: MenuBas.height,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const MenuBas(
            indexOngletActif: OngletsApp.galerie,
          ),
        ],
      ),
    ),
  );
}