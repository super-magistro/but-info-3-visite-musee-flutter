import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/presentation/cubit/audio/audio_cubit.dart';
import 'package:visite_musee/presentation/cubit/audio/audio_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_icone_sur_cercle.dart';

class BoutonAudio extends StatelessWidget {
  const BoutonAudio({required this.oeuvre, super.key});

  final Oeuvre oeuvre;

  @override
  Widget build(final BuildContext context) => BlocProvider<AudioCubit>(
      create: (final BuildContext context) => AudioCubit(),
      child: BlocBuilder<AudioCubit, AudioState>(
        builder: (final BuildContext context, final AudioState audioState) {
          final AudioCubit audioCubit = BlocProvider.of<AudioCubit>(context);

          return BoutonIconeSurCercle(
            image: Image(
              image: (audioState is AudioEnCoursState && audioState.audioPlayer.playing)
                  ? const AssetImage('assets/icons/icon_audio_off.png')
                  : const AssetImage('assets/icons/icon_audio.png'),
              color: AppCouleurs.blanc,
              width: 22.sp,
            ),
            couleurFond: AppCouleurs.blanc,
            onTap: () async {
              if (audioState is AudioEnCoursState && audioState.audioPlayer.playing) {
                await audioCubit.pause();
              } else {
                await audioCubit.initialiserLecteur(oeuvre.audios.first.titre!, context);
                await audioCubit.lancerAudio(context);
              }
            },
          );
        },
      ),
    );
}
