import 'package:flutter/cupertino.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class AppDecoration {
  static BorderRadius normalRadius = BorderRadius.circular(20);

  static BorderRadius basGrandRadius = const BorderRadius.only(
    bottomLeft: Radius.circular(30),
    bottomRight: Radius.circular(30),
  );

  static BorderRadius hautGrandRadius = const BorderRadius.only(
    topLeft: Radius.circular(30),
    topRight: Radius.circular(30),
  );

  static BorderRadius boutonRadius = BorderRadius.circular(30);

  static double messageRadiusValue =
      Device.screenType == ScreenType.tablet ? 35 : 25;

  static BorderRadius messageRadius = BorderRadius.only(
    bottomRight: Radius.circular(messageRadiusValue),
    topRight: Radius.circular(messageRadiusValue),
    topLeft: Radius.circular(messageRadiusValue),
  );
}
