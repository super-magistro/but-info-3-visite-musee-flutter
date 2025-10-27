import 'package:flutter/material.dart';
import 'package:jumping_dot/jumping_dot.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';

class AttenteAvatar extends StatelessWidget {
  const AttenteAvatar({super.key});

  @override
  Widget build(final BuildContext context) => Row(
        children: <Widget>[
          Padding(
            padding: EdgeInsets.all(AppEspacements.normal),
            child: JumpingDots(
              color: Colors.white,
              radius: Device.screenType == ScreenType.mobile ? 8 : 14,
              animationDuration: const Duration(milliseconds: 250),
            ),
          ),
        ],
      );
}
