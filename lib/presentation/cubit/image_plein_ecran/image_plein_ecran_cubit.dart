import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/presentation/cubit/image_plein_ecran/image_plein_ecran_state.dart';

class ImagePleinEcranCubit extends Cubit<ImagePleinEcranState> {
  ImagePleinEcranCubit()
      : super(
          const ImagePleinEcranState(overlayApparait: true),
        );

  void updateOverlayApparait({required final bool overlayApparait}) {
    emit(
      ImagePleinEcranState(
        overlayApparait: overlayApparait,
      ),
    );
  }
}
