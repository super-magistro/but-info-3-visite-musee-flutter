import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';

class BoutonIconeSurCercle extends StatelessWidget {
  const BoutonIconeSurCercle({
    required this.onTap,
    required this.couleurFond,
    this.margin,
    this.icone,
    this.image,
    super.key,
    this.radius,
  });

  final Color couleurFond;
  final double? radius;
  final double? margin;
  final VoidCallback onTap;
  final IconData? icone;

  final Image? image;

  @override
  Widget build(final BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: radius ??
              ((Device.screenType == ScreenType.tablet) ? 30.sp : 33.sp),
          decoration: BoxDecoration(
            color: AppCouleurs.principale,
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: EdgeInsets.all(margin ?? 14),
            child: icone != null
                ? Icon(
                    icone,
                    color: Colors.white,
                    size: 20.sp,
                  )
                : Image(
                    image: image!.image,
                    color: Colors.white,
                    fit: BoxFit.fitHeight,
                  ),
          ),
        ),
      );
}
