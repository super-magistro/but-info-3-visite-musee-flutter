import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/widgets/molecules/popup.dart';
import 'package:visite_musee/presentation/widgets/organismes/contenu_popup_quitter_parcours.dart';

class BoutonQuitterParcours extends StatelessWidget {
  final Key? keyTuto;
  final VoidCallback? onTap;
  const BoutonQuitterParcours({
    this.keyTuto,
    this.onTap,
    super.key,
    this.haveBackground = false,
  });
  final bool haveBackground;

  @override
  Widget build(final BuildContext context) => GestureDetector(
        key: keyTuto,
        onTap: () async {
          await showDialog<String>(
            context: context,
            builder: (final BuildContext context) => Popup(
              assetName: 'assets/icons/icon_exit.png',
              body: ContenuPopupQuitterParcours(
                nomParcours: BlocProvider.of<ParcoursCubit>(context)
                    .state
                    .parcours!
                    .titre,
              ),
            ),
          );
        },
        child: !haveBackground
            ? Image(
                image: const AssetImage('assets/icons/icon_exit.png'),
                color: AppCouleurs.blanc,
                width: 22.sp,
              )
            : Container(
                width: 15.w,
                height: 15.w,
                decoration: BoxDecoration(
                  color: Colors.grey[900],
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: Image.asset('assets/icons/icon_exit.png'),
                ),
              ),
      );
}
