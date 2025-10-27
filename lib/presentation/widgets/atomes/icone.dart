import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';

class Icone extends StatelessWidget {
  const Icone({required this.assetName, this.radius, super.key, this.margin});

  final String assetName;
  final double? radius;
  final double? margin;
  @override
  Widget build(final BuildContext context) => Container(
        width: radius ??
            ((Device.screenType == ScreenType.tablet) ? 30.sp : 33.sp),
        height: radius ??
            ((Device.screenType == ScreenType.tablet) ? 30.sp : 33.sp),
        decoration: BoxDecoration(
          color: AppCouleurs.principale,
          shape: BoxShape.circle,
        ),
        child: Padding(
          padding: EdgeInsets.all(margin ?? 14),
          child: Image(
            image: AssetImage(assetName),
            color: AppCouleurs.blanc,
            fit: BoxFit.fitHeight,
          ),
        ),
      );
}
