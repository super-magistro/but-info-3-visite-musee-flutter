import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';

class PopupMenu extends StatelessWidget {
  const PopupMenu({
    required Widget this.body,
    super.key,
  });

  final Widget body;

  @override
  Widget build(final BuildContext context) => SafeArea(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        GestureDetector(
          onVerticalDragStart: (final _) {},
          child: SizedBox(
            width: Device.screenType == ScreenType.tablet ? 95.w : 100.w,
            child: Stack(
              alignment: AlignmentDirectional.topCenter,
              children: <Widget>[
                Container(
                  margin: EdgeInsets.all(20.sp),
                  padding: EdgeInsets.all(20.sp),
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
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
