import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:visite_musee/presentation/cubit/audio/audio_state.dart';
import 'package:visite_musee/presentation/cubit/audioAnecdote/audio_anecdote_cubit.dart';
import 'package:visite_musee/presentation/styles/variables.dart';

class AudioCubit extends Cubit<AudioState> {
  AudioCubit() : super(AudioStateInitial());

  Future<void> initialiserLecteur(final String urlAudio, final BuildContext context) async {
    final AudioPlayer lecteurAudio = AudioPlayer();
    await lecteurAudio.setFilePath(path + urlAudio);
    BlocProvider.of<AudioAnecdoteCubit>(context).ajouterAudioPlayer(lecteurAudio);

    _mettreAJourSlider(lecteurAudio);
    _estAudioFinie(lecteurAudio);

    emit(
      AudioEnCoursState(
        progression: 0,
        etatAudio: lecteurAudio.processingState,
        etatLecteur: lecteurAudio.playerState,
        positionSlider: Duration.zero,
        audioPlayer: lecteurAudio,
      ),
    );
  }

  void _estAudioFinie(final AudioPlayer lecteurAudio) {
    lecteurAudio.processingStateStream
        .listen((final ProcessingState processingState) {
      emit((state as AudioEnCoursState).copyWith(etatAudio: processingState));
    });
  }

  void _mettreAJourSlider(final AudioPlayer lecteurAudio) {
    lecteurAudio.positionStream.listen((final Duration position) {
      final AudioEnCoursState audioState = state as AudioEnCoursState;
      emit(
        audioState.copyWith(
          progression: lecteurAudio.position.inMilliseconds /
              lecteurAudio.duration!.inMilliseconds,
          positionSlider: position,
        ),
      );
    });
  }

  Future<void> relancerDuDebut() async {
    final AudioEnCoursState audioState = state as AudioEnCoursState;
    unawaited(audioState.audioPlayer.seek(Duration.zero));
    emit(
      audioState.copyWith(
        progression: 0,
        positionSlider: Duration.zero,
      ),
    );
    await audioState.audioPlayer.play();
  }

  Future<void> lancerAudio(final BuildContext context) async {
    await BlocProvider.of<AudioAnecdoteCubit>(context).pauseChaqueAudioPlayer();
    final AudioEnCoursState audioState = state as AudioEnCoursState;
    unawaited(audioState.audioPlayer.play());
    emit(
      audioState.copyWith(
        etatLecteur: audioState.audioPlayer.playerState,
      ),
    );
  }

  Future<void> pause({
    final bool relancerLectureApresChangementSlider = false,
  }) async {
    final AudioEnCoursState audioState = state as AudioEnCoursState;
    unawaited(audioState.audioPlayer.pause());
    emit(
      audioState.copyWith(
        etatLecteur: audioState.audioPlayer.playerState,
        relancerLectureApresChangementDuSlider:
            relancerLectureApresChangementSlider,
      ),
    );
  }

  Future<void> detruireAudio() async {
    if (state is AudioEnCoursState) {
      final AudioEnCoursState audioState = state as AudioEnCoursState;
      await audioState.audioPlayer.dispose();
      emit(AudioStateInitial());
    }
  }
}
