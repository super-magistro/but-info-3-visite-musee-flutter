import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/atomes/barre_de_recherche.dart';
import 'package:visite_musee/presentation/widgets/molecules/case_grille_oeuvre.dart';
import 'package:visite_musee/presentation/widgets/molecules/nos_collections.dart';
import 'package:visite_musee/presentation/widgets/organismes/menu_bas.dart';

class PageListeOeuvres extends StatefulWidget {
  const PageListeOeuvres({
    required this.musee,
    super.key,
  });

  final Musee musee;

  @override
  State<PageListeOeuvres> createState() => _PageListeOeuvresState();
}

class _PageListeOeuvresState extends State<PageListeOeuvres> {
  List<Oeuvre> oeuvresFiltrees = <Oeuvre>[];

  @override
  void initState() {
    super.initState();
    // Le reverse permet d'afficher les immanquables en premier pour le moment
    oeuvresFiltrees = widget.musee.contenuFr.oeuvres.reversed.toList();
  }

  @override
  Widget build(final BuildContext context) => Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: AppCouleurs.noir,
        body: SizedBox(
          height: 100.h,
          child: SafeArea(
            child: Stack(
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppEspacements.espacementLateralPage,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      children: <Widget>[
                        const NosCollections(),
                        SizedBox(
                          height: AppEspacements.normal,
                        ),
                        BarreDeRecherche(
                          collection: widget.musee.contenuFr.oeuvres
                              .map(
                                (final Oeuvre oeuvre) => oeuvre.nom,
                              )
                              .toList(),
                          onSearch: (final List<String> resultats) {
                            setState(() {
                              oeuvresFiltrees = widget.musee.contenuFr.oeuvres
                                  .where(
                                    (final Oeuvre oeuvre) => resultats.contains(
                                      oeuvre.nom,
                                    ),
                                  )
                                  .toList();
                            });
                          },
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            top: AppEspacements.normal,
                            bottom: MenuBas.height,
                          ),
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount:
                                  Device.screenType == ScreenType.tablet
                                      ? 3
                                      : 2,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                            itemCount: oeuvresFiltrees.length,
                            shrinkWrap: true,
                            itemBuilder: (
                              final BuildContext context,
                              final int index,
                            ) =>
                                CaseGrilleOeuvre(
                              oeuvre: oeuvresFiltrees[index],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const MenuBas(
                  indexOngletActif: OngletsApp.oeuvres,
                ),
              ],
            ),
          ),
        ),
      );
}
