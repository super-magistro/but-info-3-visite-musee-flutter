import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/actualite.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';
import 'package:visite_musee/presentation/widgets/organismes/popup_details_actu.dart';

class ActualiteCarte extends StatelessWidget {
  const ActualiteCarte({
    required this.actualite,
    required this.index,
    super.key,
  });

  final Actualite actualite;
  final int index;

  @override
  Widget build(final BuildContext context) => GestureDetector(
        onTap: () async {
          await showDialog<String>(
            context: context,
            builder: (final BuildContext context) => PopupDetailsActu(
              actualite: actualite,
            ),
          );
        },
        child: Container(
          width: 85.w,
          decoration: BoxDecoration(
            color: AppCouleurs.actuCarrousel,
            borderRadius: AppDecoration.normalRadius,
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: Device.screenType == ScreenType.tablet ? 13.h : 11.h,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: actualite.imagesNoms[0] == null
                        ? const AssetImage('assets/utils/pas_d_image.png')
                        : ImageStockage(actualite.imagesNoms[0]!),
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(
                      Colors.grey[500]!,
                      BlendMode.modulate,
                    ),
                  ),
                  borderRadius: AppDecoration.normalRadius,
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  left: 4.w,
                  top: 2.w,
                  right: 2.w,
                  bottom: 2.w,
                ),
                child: SizedBox(
                  width: Device.screenType == ScreenType.tablet ? 58.w : 50.w,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        actualite.nom!,
                        style: AppPolices.titre2.copyWith(fontSize: 17.sp),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        actualite.description!,
                        style: AppPolices.corpsDeTexte,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
