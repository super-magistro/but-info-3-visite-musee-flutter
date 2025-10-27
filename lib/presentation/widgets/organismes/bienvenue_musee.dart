import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/musee.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class BienvenueMusee extends StatelessWidget {
  const BienvenueMusee({
    required this.musee,
    super.key,
  });

  final Musee musee;

  @override
  Widget build(final BuildContext context) => Container(
        padding: EdgeInsets.only(
          top: Device.screenType == ScreenType.tablet ? 2.h : 0.h,
        ),
        child: Row(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.only(top: 1.2.h, right: 0.5.w),
              child: CircleAvatar(
                backgroundImage: ImageStockage(
                  getIt<PublicationCubit>().musee?.urlAvatar ?? '',
                ),
                radius: 8.w,
              ),
            ),
            Flexible(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.only(
                      top: 1.2.w,
                      bottom: 1.2.w,
                      left: 1.2.w,
                      right: 1.6.w,
                    ),
                    child: Image(
                      image: const AssetImage('assets/icons/icon_quote.png'),
                      color: AppCouleurs.principale,
                      width: 3.1.w,
                    ),
                  ),
                  Flexible(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 1.2.h, top: 3.1.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Texte(
                            contenu: 'Bienvenue au',
                            taille: AppPolices.titre3.copyWith(fontSize: 19.sp),
                          ),
                          SizedBox(
                            child: Texte(
                              contenu: musee.nom,
                              taille: AppPolices.grandTitre,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.menu,
                color: AppCouleurs.blanc,
                size: 8.w,
              ),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ],
        ),
      );
}
