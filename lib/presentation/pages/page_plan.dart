import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:simple_speed_dial/simple_speed_dial.dart';
import 'package:visite_musee/domain/models/decoupe.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/domain/repository/oeuvre_repository.dart';
import 'package:visite_musee/presentation/cubit/decoupeCubit/changer_carte_cubit.dart';
import 'package:visite_musee/presentation/cubit/decoupeCubit/decoupe_cubit.dart';
import 'package:visite_musee/presentation/pages/page_erreur.dart';
import 'package:visite_musee/presentation/pages/pages_info_oeuvre/page_detail_oeuvre.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';
import 'package:visite_musee/presentation/widgets/atomes/spinner.dart';
import 'package:visite_musee/presentation/widgets/organismes/menu_bas.dart';

class PagePlan extends StatefulWidget {
  const PagePlan({super.key});

  @override
  State<PagePlan> createState() => _PagePlanState();
}

class _PagePlanState extends State<PagePlan> {
  double largeurContainer = 0;
  double ratio = 0;
  double hauteurImage = 0;
  double largeurImage = 0;
  double radOriginalOeuvreActuelle = 20.sp;
  double radOriginal1 = 18.sp;
  double radOriginal2 = 17.sp;
  double radOeuvreActuelle = 19.sp;
  double rad1 = 18.sp;
  double rad2 = 17.sp;
  double posX = 0;
  double posY = 0;
  Color? couleurContour = AppCouleurs.gris;

  final TransformationController _transformationController =
      TransformationController();

  double calculateY(final double y) => (hauteurImage * y) / 100;

  double calculateX(final double x) => (largeurContainer * x) / 100;

  Map<Decoupe, List<Oeuvre>> pairCartesEtOeuvresRecuperes =
      <Decoupe, List<Oeuvre>>{};
  final OeuvreRepository oeuvreRepository = OeuvreRepository();
  Map<String, List<Widget>> listeCartesOeuvresWidget = <String, List<Widget>>{};

  List<SpeedDialChild> creerSpeedDialChild(
    // numéro abrégé enfant (?)
    final List<Decoupe> listeDecoupe,
    final BuildContext context,
  ) {
    final List<SpeedDialChild> listeSpeedDialChild = <SpeedDialChild>[];

    for (final Decoupe decoupe in listeDecoupe) {
      listeSpeedDialChild.add(
        SpeedDialChild(
          backgroundColor: AppCouleurs.principale,
          child: Text(
            decoupe.niveau,
            style: AppPolices.speedDialTexte,
          ),
          label: decoupe.nom,
          onPressed: () async {
            context.read<ChangerCarteCubit>().changerCarte(
              <Decoupe, List<Oeuvre>>{
                decoupe: pairCartesEtOeuvresRecuperes[decoupe]!,
              },
            );
          },
        ),
      );
    }

    return listeSpeedDialChild;
  }

  List<Widget> genererCarteEtOeuvres(
    final Map<Decoupe, List<Oeuvre>> paireActuelle,
  ) {
    // print(
    //     "* page_plan - genererCarteEtOeuvres() / pairActuelle : $paireActuelle");
    final List<Widget> listeCartesEtPointsW = <Widget>[
      SizedBox(
        height: hauteurImage,
        width: largeurContainer,
        child: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: ImageStockage(paireActuelle.keys.first.carte.titre),
            ),
          ),
        ),
      ),
    ];

    paireActuelle[paireActuelle.keys.first]?.forEach((final Oeuvre oeuvre) {
      if (oeuvre.coordonnees != null) {
        posX = calculateX(double.parse(oeuvre.coordonnees!.x));
        posY = calculateY(double.parse(oeuvre.coordonnees!.y));
        listeCartesEtPointsW.add(
          Positioned(
            top: posY - 10,
            left: posX - 10,
            child: CircleAvatar(
              backgroundColor: AppCouleurs.principale,
              radius: rad1,
              child: GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute<PageDetailOeuvre>(
                      builder: (final BuildContext context) => PageDetailOeuvre(
                        dansParcours: false,
                        oeuvre: oeuvre,
                        dansGrilleOeuvres: true,
                      ),
                    ),
                  );
                },
                child: CircleAvatar(
                  radius: rad2,
                  backgroundImage: ImageStockage(oeuvre.imagePrincipale.nom),
                ),
              ),
            ),
          ),
        );
      }
    });

    return listeCartesEtPointsW;
  }

  Future<void> getHauteurLargeurImage() async {
    const Image image =
        Image(image: AssetImage('assets/images_temporaires/map.jpg'));
    final Completer<ui.Image> completer = Completer<ui.Image>();
    image.image.resolve(ImageConfiguration.empty).addListener(
      ImageStreamListener((final ImageInfo image, final bool _) {
        completer.complete(image.image);
      }),
    );
    final ui.Image info = await completer.future;

    final int largeur = info.width;
    final int hauteur = info.height;

    ratio = hauteur / largeur;
    hauteurImage = largeurContainer * ratio;
  }

  bool enAttente = true;

  @override
  void initState() {
    super.initState();
    unawaited(
      avantAffichageCarte().then(
        (final void _) => setState(() {
          enAttente = false;
        }),
      ),
    );
  }

  Future<void> avantAffichageCarte() async {
    await context.read<DecoupeCubit>().decoupeTrouvee();
    await getHauteurLargeurImage();
  }

  @override
  Widget build(final BuildContext context) {
    largeurContainer = MediaQuery.of(context).size.width;

    return enAttente
        ? const Scaffold(
            body: SafeArea(
            child: Stack(
              children: <Widget>[
                Spinner(),
                MenuBas(
                  indexOngletActif: OngletsApp.plan,
                ),
              ],
            ),
          ))
        : BlocBuilder<DecoupeCubit, DecoupeState>(
            builder: (final BuildContext context, final DecoupeState state) {
              pairCartesEtOeuvresRecuperes =
                  context.read<DecoupeCubit>().paireDecoupeListeOeuvre;
              final List<Decoupe> listeDecoupe =
                  pairCartesEtOeuvresRecuperes.keys.toList();

              if (state is DecoupeChargement) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              } else if (state is DecoupeCharge) {
                return BlocProvider<ChangerCarteCubit>(
                  create: (final BuildContext context) => ChangerCarteCubit(
                    CarteInitial(
                      context
                          .read<DecoupeCubit>()
                          .paireDecoupeListeOeuvreDefault,
                    ),
                  ),
                  child: BlocBuilder<ChangerCarteCubit, CarteState>(
                    builder:
                        (final BuildContext context, final CarteState state) {
                      Map<Decoupe, List<Oeuvre>> paireActuelle =
                          <Decoupe, List<Oeuvre>>{};
                      String niveauActuelle = '';

                      if (state is CarteInitial) {
                        paireActuelle = state.paireDefaut;
                        niveauActuelle = state.paireDefaut.keys.first.niveau;
                      } else if (state is CarteChangee) {
                        paireActuelle = state.paireActuelle;
                        niveauActuelle = state.paireActuelle.keys.first.niveau;
                      }
                      // print(
                      //     "* page_plan - build() / paireActuelle : $paireActuelle");
                      const Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.end,
                          ),
                        ],
                      );
                      return Scaffold(
                        backgroundColor: AppCouleurs.noir,
                        body: SafeArea(
                          child: Stack(
                            children: <Widget>[
                              InteractiveViewer(
                                transformationController:
                                    _transformationController,
                                onInteractionUpdate:
                                    (final ScaleUpdateDetails details) {
                                  final double correctScaleValue =
                                      _transformationController.value
                                          .getMaxScaleOnAxis();

                                  radOeuvreActuelle =
                                      radOriginalOeuvreActuelle /
                                          (correctScaleValue - 0.5.sp);
                                  rad1 = radOriginal1 /
                                      (correctScaleValue - 0.5.sp);
                                  rad2 = radOriginal2 /
                                      (correctScaleValue - 0.5.sp);
                                  if (correctScaleValue == 1.0) {
                                    radOeuvreActuelle =
                                        radOriginalOeuvreActuelle;
                                    rad1 = radOriginal1;
                                    rad2 = radOriginal2;
                                  }
                                },
                                onInteractionEnd:
                                    (final ScaleEndDetails details) {},
                                maxScale: 4,
                                minScale: 1,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Stack(
                                      children:
                                          genererCarteEtOeuvres(paireActuelle),
                                    ),
                                  ],
                                ),
                              ),
                              const MenuBas(
                                indexOngletActif: OngletsApp.plan,
                              ),
                            ],
                          ),
                        ),
                        floatingActionButtonLocation:
                            FloatingActionButtonLocation.endTop,
                        floatingActionButton: SpeedDial(
                          openBackgroundColor: AppCouleurs.principale,
                          closedBackgroundColor: AppCouleurs.principale,
                          speedDialChildren:
                              creerSpeedDialChild(listeDecoupe, context),
                          labelsStyle: const TextStyle(color: AppCouleurs.noir),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                niveauActuelle,
                                style: AppPolices.petitTexte
                                    .copyWith(height: 3.sp),
                              ),
                              Image(
                                image: const AssetImage(
                                  'assets/icons/icon_floors.png',
                                ),
                                color: AppCouleurs.blanc,
                                height: 17.sp,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              } else {
                return const PageErreur(
                  title: 'Carte non disponible',
                  message: "La carte n'est pas disponible pour le moment.",
                  indexOngletActif: OngletsApp.plan,
                );
              }
            },
          );
  }
}
