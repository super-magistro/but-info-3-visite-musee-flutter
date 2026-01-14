import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/presentation/cubit/galerie/galerie_cubit.dart';
import 'package:visite_musee/presentation/cubit/galerie/galerie_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/atomes/vertical_space.dart';
import 'package:visite_musee/presentation/widgets/molecules/bienvenue_galerie.dart';
import 'package:visite_musee/presentation/widgets/organismes/galerie.dart';
import 'package:visite_musee/presentation/widgets/organismes/menu_bas.dart';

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
  Widget build(final BuildContext context) {
    return BlocBuilder<GalerieCubit, GalerieState>(
        builder: (final BuildContext context, final GalerieState galerieState) {
          return Scaffold(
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
                                  switch (galerieState) {
                                    GalerieInitial() || GalerieChargement() => Center(
                                      child: CircularProgressIndicator(
                                          color: AppCouleurs.principale),
                                    ),
                                    GalerieDossierInexistant(chemin: final _) => const Center(
                                      child: Text(
                                        "Aucune photo trouvée.",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                    GalerieErreur(message: final msg) => Center(
                                      child: Text("Oups : $msg", style: const TextStyle(color: Colors.white)),
                                    ),
                                    GalerieChargee(albums: final albums) =>
                                    albums.isEmpty
                                        ? const Center(
                                        child: Text(
                                          "Aucune photo trouvée.",
                                          style: TextStyle(color: Colors.white),
                                        ))
                                        : Galerie(
                                      albums: albums,
                                    )
                                  },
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
                  )));
        });
  }
}