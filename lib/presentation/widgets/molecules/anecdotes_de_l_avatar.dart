import 'package:flutter/cupertino.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class TitreAnecdotesDeLAvatar extends StatelessWidget {
  const TitreAnecdotesDeLAvatar({
    super.key,
  });

  @override
  Widget build(final BuildContext context) {
    final String nomAvatar = getIt<PublicationCubit>().musee?.nomAvatar ?? '';
    return Row(
      children: <Widget>[
        Texte(
          contenu: 'Les histoires de $nomAvatar',
          taille: AppPolices.titre2,
        ),
        SizedBox(
          width: AppEspacements.espacementIconeTitre,
        ),
        Padding(
          padding: EdgeInsets.only(bottom: AppEspacements.normal),
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.rotationY(3.14),
            child: Image(
              image: const AssetImage('assets/icons/icon_quote.png'),
              color: AppCouleurs.principale,
              width: Device.screenType == ScreenType.tablet ? 2.w : 3.w,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
      ],
    );
  }
}
