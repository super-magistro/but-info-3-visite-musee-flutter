import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:visite_musee/presentation/cubit/audioAnecdote/audio_anecdote_state.dart';

class AudioAnecdoteCubit extends Cubit<AudioAnecdoteState> {
  AudioAnecdoteCubit() : super(AudioAnecdoteState());

  void ajouterAudioPlayer(final AudioPlayer audioPlayer) {
    final List<AudioPlayer> listelecteurs =
        List<AudioPlayer>.from(state.listeAudioPlayer)..add(audioPlayer);
    emit(AudioAnecdoteState(listeAudioPlayer: listelecteurs));
  }

  Future<void> pauseChaqueAudioPlayer() async {
    final List<AudioPlayer> listelecteurs =
        List<AudioPlayer>.from(state.listeAudioPlayer);
    for (final AudioPlayer element in listelecteurs) {
      await element.pause();
    }
    emit(AudioAnecdoteState(listeAudioPlayer: listelecteurs));
  }

  Future<void> supprimerChaqueAudioPlayer() async {
    if (state.listeAudioPlayer.isNotEmpty) {
      await pauseChaqueAudioPlayer();
      emit(AudioAnecdoteState(listeAudioPlayer: <AudioPlayer>[]));
    }
  }
}
