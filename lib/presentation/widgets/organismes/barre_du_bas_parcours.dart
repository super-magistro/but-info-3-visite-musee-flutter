import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:sliding_up_panel/sliding_up_panel.dart';
import 'package:visite_musee/presentation/cubit/app/app_cubit.dart';
import 'package:visite_musee/presentation/cubit/app/app_state.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/atomes/blinking_opacity.dart';
import 'package:visite_musee/presentation/widgets/molecules/au_programme.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_scan.dart';
import 'package:visite_musee/presentation/widgets/organismes/menu_bas.dart';
import 'package:visite_musee/presentation/widgets/organismes/popup_info.dart';
import 'package:visite_musee/presentation/widgets/organismes/popup_plan.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/pages/camera_screen.dart';

class BarreDuBasParcours extends StatefulWidget {
  final GlobalKey scanKey;
  final Widget body;
  final void Function()? onPanelClose;

  // Paramètre ajouté pour transmettre le nom
  final String nomParcours;

  const BarreDuBasParcours({
    required this.scanKey,
    required this.body,
    required this.nomParcours, // Requis
    super.key,
    this.onPanelClose,
  });

  @override
  State<BarreDuBasParcours> createState() => _BarreDuBasParcoursState();
}

class _BarreDuBasParcoursState extends State<BarreDuBasParcours>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  final Image flecheHaut = const Image(
    image: AssetImage('assets/icons/icon_up.png'),
    color: AppCouleurs.blanc,
  );

  final Image flecheBas = const Image(
    image: AssetImage('assets/icons/icon_down.png'),
    color: AppCouleurs.blanc,
  );
  late Image flecheVisible;

  bool assombrirConversation = false;
  bool autoriserFermeturePanneau = false;

  late final PanelController _panelController;
  Color couleurAssombrissement = Colors.transparent;

  Future<void> _togglePanel() async {
    if (_panelController.isAttached) {
      if (_panelController.isPanelClosed) {
        await _panelController.open();
      } else {
        await _panelController.close();
      }
    }
  }

  late Conversation conversation;

  @override
  void initState() {
    super.initState();
    flecheVisible = flecheHaut;
    _panelController = PanelController();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _animation = Tween<double>(begin: 0, end: 23).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _animationController
      ..addStatusListener((final AnimationStatus status) {
        if (status == AnimationStatus.completed) {
          _animationController.reverse();
        } else if (status == AnimationStatus.dismissed) {
          _animationController.forward();
        }
      })
      ..forward();

    conversation = BlocProvider.of<AppCubit>(context)
        .getTutoAuProgrammeConversation(_panelController.close, context);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final bool premiereOeuvrePasse =
        BlocProvider.of<ParcoursCubit>(context).state.oeuvreActuelle! >= 1;

    return BlocBuilder<AppCubit, AppState>(
      builder: (final BuildContext context, final AppState appState) {
        final bool lancerTutoriel =
            !appState.tutoAuProgrammeFini && premiereOeuvrePasse;
        return SlidingUpPanel(
          body: widget.body,
          header: Container(
            padding: EdgeInsets.only(
              top: AppEspacements.petit,
              right: AppEspacements.espacementLateralPage,
              left: AppEspacements.espacementLateralPage,
            ),
            width: 100.w,
            child: Stack(
              children: <Widget>[
                AnimatedBuilder(
                  animation: _animation,
                  builder: (final BuildContext context, final Widget? child) =>
                      Transform.translate(
                        offset: Offset(
                          0,
                          lancerTutoriel && _panelController.isPanelClosed
                              ? _animation.value
                              : 0,
                        ),
                        child: child,
                      ),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: GestureDetector(
                      onTap: _togglePanel,
                      child: Container(
                        margin: EdgeInsets.only(left: 5.w),
                        width: 30.sp,
                        height: 22.sp,
                        decoration: BoxDecoration(
                          color: AppCouleurs.menu,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(100),
                            topRight: Radius.circular(100),
                          ),
                        ),
                        child: Stack(
                          children: <Widget>[
                            Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: SizedBox(
                                  width: 18.sp,
                                  child: flecheVisible,
                                ),
                              ),
                            ),
                            if (lancerTutoriel && _panelController.isAttached)
                              GestureDetector(
                                onVerticalDragStart:
                                _panelController.isPanelOpen
                                    ? (final _) {}
                                    : null,
                                onTap:
                                _panelController.isPanelOpen ? () {} : null,
                                child: Container(
                                  width: 100.w,
                                  height: 100.h,
                                  decoration: BoxDecoration(
                                    color: couleurAssombrissement,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(100),
                                      topRight: Radius.circular(100),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                BlocBuilder<ParcoursCubit, ParcoursState>(
                  builder: (
                      final BuildContext context,
                      final ParcoursState parcoursState,
                      ) {
                    if (parcoursState is ParcoursEnCoursState &&
                        (!lancerTutoriel)) {
                      return Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // --- BOUTON CAMERA ---
                            Padding(
                              padding: EdgeInsets.only(right: 3.w, top: 25),

                              child: SizedBox(
                                width: 12.w,
                                height: 12.w,
                                child: FloatingActionButton(
                                  elevation: 0,
                                  focusElevation: 0,
                                  hoverElevation: 0,
                                  highlightElevation: 0,
                                  disabledElevation: 0,
                                  heroTag: 'btn_plan_barre',
                                  backgroundColor: Colors.transparent,
                                  mini: true,
                                  child: Icon(Icons.map,
                                      color: Colors.white, size: 20),
                                  onPressed: () {
                                    showGeneralDialog(
                                        context: context,
                                        barrierDismissible: true,
                                        barrierLabel: '',
                                        barrierColor: Colors.black38,
                                        transitionDuration:
                                            Duration(milliseconds: 500),
                                        transitionBuilder:
                                            (ctx, anim1, anim2, child) =>
                                                BackdropFilter(
                                                  filter: ImageFilter.blur(
                                                      sigmaX: 4 * anim1.value,
                                                      sigmaY: 4 * anim1.value),
                                                  child: FadeTransition(
                                                    child: child,
                                                    opacity: anim1,
                                                  ),
                                                ),
                                        pageBuilder: (ctx, anim1, anim2) =>
                                            PopUpPlan());
                                  },
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(right: 3.w, top: 25),
                              child: SizedBox(
                                width: 12.w,
                                height: 12.w,
                                child: FloatingActionButton(
                                  elevation: 0,
                                  focusElevation: 0,
                                  hoverElevation: 0,
                                  highlightElevation: 0,
                                  disabledElevation: 0,
                                  heroTag: 'btn_camera_souvenir_barre',
                                  backgroundColor: Colors.transparent,
                                  mini: true,
                                  child: const Icon(Icons.camera_alt,
                                      color: Colors.white, size: 20),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => const CameraScreen(
                                          frameAssetPath: null,
                                          nomParcours: "MonParcours",
                                          nomMusee: "Museum-Histoire-naturelle-La-Rochelle",
                                        ),
                                      ),
                                   );
                                  },
                                ),
                              ),
                            ),
                            // --- BOUTON SCAN ---
                            BlinkingOpacity(
                              key: UniqueKey(),
                              isEnabled: parcoursState.faireClignoterBoutonScan,
                              child: Visibility(
                                visible: true,
                                maintainSize: true,
                                maintainAnimation: true,
                                maintainState: true,
                                child: BoutonScan(
                                  keyTuto: widget.scanKey,
                                  onTap: () {
                                    BlocProvider.of<ParcoursCubit>(context)
                                        .toggleFaireClignoterBoutonScan();
                                  },
                                  indexOngletActif: OngletsApp.aucun,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ],
            ),
          ),
          backdropOpacity: 0.75,
          backdropEnabled: true,
          backdropTapClosesPanel: !autoriserFermeturePanneau,
          onPanelSlide: (final double position) {
            setState(() {
              couleurAssombrissement =
                  Colors.black.withValues(alpha: 0.45 * position);
            });
          },
          controller: _panelController,
          boxShadow: const <BoxShadow>[],
          color: Colors.transparent,
          maxHeight: 65.h,
          minHeight: lancerTutoriel ? 12.h : 10.h,
          onPanelClosed: () {
            widget.onPanelClose?.call();
            setState(() {
              flecheVisible = flecheHaut;
              assombrirConversation = false;
              autoriserFermeturePanneau = false;
              if (lancerTutoriel) {
                autoriserFermeturePanneau = false;
              }
            });
          },
          onPanelOpened: () {
            setState(() {
              flecheVisible = flecheBas;
              assombrirConversation = true;

              if (lancerTutoriel) {
                autoriserFermeturePanneau = true;
              }
            });
          },
          panel: Stack(
            children: <Widget>[
              Align(
                child: AnimatedBuilder(
                  animation: _animation,
                  builder: (final BuildContext context, final Widget? child) =>
                      Transform.translate(
                        offset: Offset(
                          0,
                          lancerTutoriel && _panelController.isPanelClosed
                              ? _animation.value
                              : 0,
                        ),
                        child: child,
                      ),
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: <Widget>[
                      Padding(
                        padding: EdgeInsets.only(top: AppEspacements.grand),
                        child: SizedBox(
                          width: 100.w,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppCouleurs.menu,
                              borderRadius: AppDecoration.hautGrandRadius,
                            ),
                            child: Stack(
                              children: <Widget>[
                                Padding(
                                  padding: EdgeInsets.all(AppEspacements.petit),
                                  child: AuProgramme(
                                      togglePanel: _togglePanel,
                                      paddingTitre: EdgeInsets.only(left: 5.w)
                                  ),
                                ),
                                if (lancerTutoriel)
                                  Container(
                                    width: 100.w,
                                    height: 100.h,
                                    decoration: BoxDecoration(
                                      color: couleurAssombrissement,
                                      borderRadius:
                                      AppDecoration.hautGrandRadius,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (lancerTutoriel && _panelController.isAttached) ...<Widget>[
                GestureDetector(
                  onVerticalDragStart:
                  _panelController.isPanelOpen ? (final _) {} : null,
                  child: Container(
                    width: 100.w,
                    height: 100.h,
                    color: Colors.transparent,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  child: PopupInfo(
                    body: conversation,
                    iconAlignment: MainAxisAlignment.end,
                    hauteur:
                    Device.screenType == ScreenType.tablet ? 65.sp : 70.sp,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}