import 'package:just_audio/just_audio.dart';

abstract class AudioState {}

class AudioStateInitial extends AudioState {}

class AudioEnCoursState extends AudioState {
  final AudioPlayer audioPlayer;
  final double progression;
  final ProcessingState etatAudio;
  final PlayerState etatLecteur;
  final Duration? duree;
  final Duration positionSlider;
  final bool relancerLectureApresChangementDuSlider;

  AudioEnCoursState( {
    required this.progression,
    required this.etatAudio,
    required this.etatLecteur,
    required this.positionSlider,
    required this.audioPlayer,
    this.relancerLectureApresChangementDuSlider = false,
    this.duree,
  });

  AudioEnCoursState copyWith({
    final AudioPlayer? audioPlayer,
    final double? progression,
    final ProcessingState? etatAudio,
    final PlayerState? etatLecteur,
    final Duration? duree,
    final Duration? positionSlider,
    final bool? relancerLectureApresChangementDuSlider,
  }) =>
      AudioEnCoursState(
        progression: progression ?? this.progression,
        etatAudio : etatAudio ?? this.etatAudio,
        etatLecteur : etatLecteur ?? this.etatLecteur,
        duree : duree ?? this.duree,
        positionSlider : positionSlider ?? this.positionSlider,
        audioPlayer: audioPlayer ?? this.audioPlayer,
        relancerLectureApresChangementDuSlider: relancerLectureApresChangementDuSlider ?? this.relancerLectureApresChangementDuSlider,
      );

  bool estFini() => etatAudio == ProcessingState.completed;

  bool estEnLecture() => audioPlayer.playing;
}
