import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:photo_view/photo_view.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/cubit/image_plein_ecran/image_plein_ecran_cubit.dart';
import 'package:visite_musee/presentation/cubit/image_plein_ecran/image_plein_ecran_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';
import 'package:visite_musee/presentation/widgets/molecules/overlay_image_plein_ecran.dart';

class ImagePleinEcran extends StatelessWidget {
  const ImagePleinEcran({
    required this.nomImage,
    this.auteur,
    this.legende,
    super.key,
  });

  final String nomImage;
  final String? auteur;
  final String? legende;

  @override
  Widget build(final BuildContext context) =>
      BlocProvider<ImagePleinEcranCubit>(
        create: (final BuildContext context) => ImagePleinEcranCubit(),
        child: BlocBuilder<ImagePleinEcranCubit, ImagePleinEcranState>(
          builder: (
            final BuildContext context,
            final ImagePleinEcranState imagePleinEcranState,
          ) =>
              Scaffold(
            body: GestureDetector(
              onTap: () {
                BlocProvider.of<ImagePleinEcranCubit>(context)
                    .updateOverlayApparait(
                  overlayApparait: !imagePleinEcranState.overlayApparait,
                );
              },
              child: Stack(
                children: <Widget>[
                  Container(
                    color: AppCouleurs.noir,
                    width: 100.w,
                    height: 100.h,
                    child: PhotoView(
                      initialScale: PhotoViewComputedScale.contained,
                      imageProvider: ImageStockage(nomImage),
                      backgroundDecoration:
                          const BoxDecoration(color: AppCouleurs.noirFonce),
                    ),
                  ),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 300),
                    opacity: imagePleinEcranState.overlayApparait ? 1 : 0,
                    child: OverlayImagePleinEcran(
                      visible: imagePleinEcranState.overlayApparait,
                      nomImage: nomImage,
                      auteur: auteur,
                      legende: legende,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
