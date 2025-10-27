import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/radius.dart';

class Popup extends StatelessWidget {
  const Popup({
    required this.body,
    this.assetName,
    this.hauteur,
    this.iconAlignment = MainAxisAlignment.center,
    super.key,
  });

  final Widget body;
  final double? hauteur;
  final String? assetName;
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
                      width: 100.w,
                      margin: EdgeInsets.only(
                        top: 20.sp,
                        right: 20.sp,
                        left: 20.sp,
                      ),
                      padding: EdgeInsets.only(top: 20.sp),
                      decoration: BoxDecoration(
                        color: AppCouleurs.noir,
                        borderRadius:
                            const BorderRadius.all(AppRadius.normalRadius),
                        border: Border.all(
                          color: AppCouleurs.gris,
                          width: 2,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: SingleChildScrollView(
                          padding: EdgeInsets.only(
                            left: 10.sp,
                            right: 10.sp,
                          ),
                          child: body,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: iconAlignment,
                      children: <Widget>[
                        Container(
                          width: 10.w,
                          height: 10.w,
                          decoration: BoxDecoration(
                            color: AppCouleurs.principale,
                            shape: BoxShape.circle,
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(2.w),
                            child: assetName != null
                                ? Image.asset(assetName!)
                                :  ColoredBox(color: AppCouleurs.principale),
                          ),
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
