import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class VerticalSpace extends StatelessWidget {
  const VerticalSpace({
    super.key,
  });

  @override
  Widget build(final BuildContext context) => SizedBox(
        height: Device.screenType == ScreenType.tablet ? 4.6.h : 2.5.h,
      );
}
