import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/widgets/atomes/icone.dart';

class PopupInfo extends StatelessWidget {
  const PopupInfo({
    required Widget this.body,
    required double this.hauteur,
    this.iconAlignment = MainAxisAlignment.center,
    super.key,
  });

  final Widget body;
  final double hauteur;
  final MainAxisAlignment iconAlignment;

  @override
  Widget build(final BuildContext context) => SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            GestureDetector(
              onVerticalDragStart: (final _) {},
              child: SizedBox(
                width: Device.screenType == ScreenType.tablet ? 95.w : 100.w,
                height: hauteur,
                child: Stack(
                  alignment: AlignmentDirectional.topCenter,
                  children: <Widget>[
                    Container(
                      height: hauteur,
                      margin: EdgeInsets.only(
                          top: 20.sp, right: 20.sp, left: 20.sp),
                      padding: EdgeInsets.only(top: 30.sp),
                      decoration: BoxDecoration(
                        color: AppCouleurs.menu,
                        borderRadius: AppDecoration.normalRadius,
                        border: Border.all(
                          color: AppCouleurs.gris,
                          width: 2,
                        ),
                      ),
                      child: body,
                    ),
                    Row(
                      mainAxisAlignment: iconAlignment,
                      children: <Widget>[
                        Icone(
                          radius: 30.sp,
                          margin: 13.sp,
                          assetName: 'assets/icons/icon_ampoule.png',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
}
