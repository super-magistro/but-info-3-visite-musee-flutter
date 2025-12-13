import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/atomes/vertical_space.dart';
import 'package:visite_musee/presentation/widgets/molecules/menu_lateral.dart';
import 'package:visite_musee/presentation/widgets/organismes/bandeau_explication_visite_libre.dart';
import 'package:visite_musee/presentation/widgets/organismes/bienvenue_musee.dart';
import 'package:visite_musee/presentation/widgets/organismes/grille_parcours.dart';
import 'package:visite_musee/presentation/widgets/organismes/menu_bas.dart';
import 'package:visite_musee/presentation/widgets/atomes/reponse.dart';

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

  @override
  void initState() {
    super.initState();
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
                          Response(imageUrl: 'assets/data/images/0b992a24c22a642789d307bc7c3ca705.png', borderColor: Colors.red),
                          const VerticalSpace(),
                          GrilleParcours(
                            parcours: widget.musee.contenuFr.parcours,
                            parcoursMoment:
                                widget.musee.contenuFr.parcoursMoment,
                            musee: widget.musee,
                            parcoursScenarises: widget
                                .musee.contenuScenarise?.parcoursScenarises,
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
