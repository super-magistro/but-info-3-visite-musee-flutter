import 'package:just_audio/just_audio.dart';

class AudioAnecdoteState{
  List<AudioPlayer> listeAudioPlayer;

  AudioAnecdoteState({this.listeAudioPlayer = const <AudioPlayer> []});

  AudioAnecdoteState.from(final AudioAnecdoteState state):
      listeAudioPlayer = state.listeAudioPlayer;
}
