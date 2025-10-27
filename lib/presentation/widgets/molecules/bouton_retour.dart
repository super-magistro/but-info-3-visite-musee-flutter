import 'package:flutter/cupertino.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';

class BoutonRetour extends StatelessWidget {
  BoutonRetour({
    required this.onTap,
    this.alignement,
    super.key,
  });

  final VoidCallback onTap;
  final Alignment? alignement;

  final double tailleBouton =
      Device.screenType == ScreenType.tablet ? 22.sp : 25.sp;

  @override
  Widget build(final BuildContext context) => Align(
        alignment: alignement ?? Alignment.topLeft,
        child: GestureDetector(
          onTap: onTap,
          child: ClipOval(
            child: DecoratedBox(
              decoration: BoxDecoration(
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppCouleurs.noir.withOpacity(0.5),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Image(
                image: const AssetImage(
                  'assets/icons/icon_arrow.png',
                ),
                color: AppCouleurs.blanc,
                width: tailleBouton,
              ),
            ),
          ),
        ),
      );
}
