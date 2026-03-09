import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';

class LogoParcours extends StatelessWidget {
  const LogoParcours({
    super.key,
  });

  @override
  Widget build(final BuildContext context) =>
      BlocBuilder<ParcoursCubit, ParcoursState>(
        builder:
            (final BuildContext context, final ParcoursState parcoursState) =>
                DecoratedBox(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: ImageStockage(parcoursState.parcours!.imageParcours),
              fit: BoxFit.fill,
            ),
            borderRadius: BorderRadius.circular(40),
          ),
          child: SizedBox(
            width: Device.screenType == ScreenType.tablet ? 70 : 45,
            height: Device.screenType == ScreenType.tablet ? 70 : 45,
          ),
        ),
      );
}
