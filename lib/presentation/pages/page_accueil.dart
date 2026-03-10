import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/presentation/cubit/indice/indice_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/atomes/vertical_space.dart';
import 'package:visite_musee/presentation/widgets/molecules/menu_lateral.dart';
import 'package:visite_musee/presentation/widgets/organismes/bandeau_explication_visite_libre.dart';
import 'package:visite_musee/presentation/widgets/organismes/bienvenue_musee.dart';
import 'package:visite_musee/presentation/widgets/organismes/grille_parcours.dart';
import 'package:visite_musee/presentation/widgets/organismes/menu_bas.dart';

class PageAccueil extends StatefulWidget {
  const PageAccueil({
    required this.musee,
    super.key,
  });

  final Musee musee;

  @override
  State<PageAccueil> createState() => _PageAccueilState();
}

class _PageAccueilState extends State<PageAccueil> {
  bool boutonScanClignote = false;
  final stopwatchParcours = Stopwatch();

  @override
  void initState() {
    super.initState();

    // --- NOUVEAU : VIDER LES INDICES À L'ARRIVÉE SUR L'ACCUEIL ---
    // On s'assure que le widget est bien monté avant d'appeler le context
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // ⚠️ Remplace "viderIndices" par le nom exact de la méthode dans ton IndiceCubit
      // qui remet la liste à zéro (ex: reset, reinitialiserIndices, clear...)
      context.read<IndiceCubit>().reset();
    });
  }

  @override
  Widget build(final BuildContext context) => Scaffold(
        backgroundColor: AppCouleurs.noir,
        endDrawer: const MenuLateral(),
        body: SafeArea(
          child: Stack(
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
                          BienvenueMusee(
                            musee: widget.musee,
                          ),
                          const VerticalSpace(),
                          BandeauExplicationVisiteLibre(
                            imageVisiteLibre: widget.musee.imageVisiteLibre,
                          ),
                          const VerticalSpace(),
                          GrilleParcours(
                            parcours: widget.musee.contenuFr.parcours,
                            parcoursMoment:
                                widget.musee.contenuFr.parcoursMoment,
                            musee: widget.musee,
                            parcoursScenarises:
                                widget.musee.contenuFr.parcoursScenarise,
                          ),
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
                indexOngletActif: OngletsApp.accueil,
              ),
            ],
          ),
        ),
      );
}
