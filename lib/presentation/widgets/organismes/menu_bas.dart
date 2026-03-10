import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/cubit/app/app_cubit.dart';
import 'package:visite_musee/presentation/cubit/app/app_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_menu.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_scan.dart';

class OngletsApp {
  static const int aucun = -1;
  static const int accueil = 0;
  static const int oeuvres = 1;
  static const int plan = 4;
  static const int galerie = 5;
}

// Le widget du menu bas doit être positionné obligatoirement
// dans un stack faisant toute la page
class MenuBas extends StatefulWidget {
  const MenuBas({
    required this.indexOngletActif,
    super.key,
  });

  final int indexOngletActif;
  static final double height = 61 + 18.w;

  @override
  State<MenuBas> createState() => _MenuBasState();
}

class _MenuBasState extends State<MenuBas> {
  @override
  Widget build(final BuildContext context) {
    final double tailleBoutonMenu =
        Device.screenType == ScreenType.tablet ? 15.sp : 18.sp;
    return Positioned(
      left: 2.w,
      bottom: 2.h,
      child: SizedBox(
        height: MenuBas.height,
        width: 100.w,
        child: Stack(
          children: <Widget>[
            Positioned(
              left: 0.8.w,
              bottom: 0.h,
              child: Container(
                width: 94.w,
                height: 34.sp,
                padding: EdgeInsets.symmetric(vertical: 15.sp, horizontal: 4.w),
                decoration: BoxDecoration(
                  color: AppCouleurs.menu,
                  borderRadius: AppDecoration.normalRadius,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    BoutonMenu(
                      chemin: '/page_accueil',
                      image: 'assets/icons/icon_home.png',
                      taille: tailleBoutonMenu,
                      texte: 'Accueil',
                      indexOngletActif: widget.indexOngletActif,
                      indexActif: OngletsApp.accueil,
                      fonctionnel: true,
                    ),
                    BoutonMenu(
                      chemin: '/page_liste_oeuvres',
                      image: 'assets/icons/icon_star.png',
                      taille: tailleBoutonMenu,
                      texte: 'œuvres',
                      indexOngletActif: widget.indexOngletActif,
                      indexActif: OngletsApp.oeuvres,
                      fonctionnel: true,
                    ),
                    BoutonMenu(
                      chemin: '/page_quiz_final',
                      image: 'assets/icons/icon_map.png',
                      taille: tailleBoutonMenu,
                      texte: 'Carte',
                      indexOngletActif: widget.indexOngletActif,
                      indexActif: OngletsApp.plan,
                      fonctionnel: true,
                    ),
                    BoutonMenu(
                      chemin: '/galerie',
                      image: 'assets/icons/icon_gallery.png',
                      taille: tailleBoutonMenu,
                      texte: 'Galerie',
                      indexOngletActif: widget.indexOngletActif,
                      indexActif: OngletsApp.galerie,
                      fonctionnel: true,
                    ),
                    SizedBox(
                      width:
                          Device.screenType == ScreenType.tablet ? 14.w : 18.w,
                      height:
                          Device.screenType == ScreenType.tablet ? 14.w : 18.w,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: Device.screenType == ScreenType.tablet ? 78.5.w : 74.7.w,
              bottom: 0,
              child: BlocBuilder<AppCubit, AppState>(
                builder: (final BuildContext context, final AppState state) =>
                    BoutonScan(
                  radius: 34.sp,
                  indexOngletActif: widget.indexOngletActif,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
