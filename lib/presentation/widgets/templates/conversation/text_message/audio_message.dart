import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/presentation/cubit/audio/audio_cubit.dart';
import 'package:visite_musee/presentation/cubit/audio/audio_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/styles/radius.dart';
import 'package:visite_musee/presentation/widgets/atomes/spinner.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class AudioMessage extends ElementDeConversationWidget {
  final String audio;
  final String? auteur;
  final ConversationTheme theme;
  final Color couleur;
  final AudioCubit audioCubit;

  const AudioMessage({
    required this.audio,
    required this.couleur,
    required this.audioCubit,
    this.auteur,
    super.key,
    this.theme = ConversationTheme.SOMBRE,
  });

  @override
  Widget build(final BuildContext context) {
    unawaited(
      audioCubit.initialiserLecteur(
        audio,
        context,
      ),
    );
    return BlocProvider<AudioCubit>(
      create: (final BuildContext context) => audioCubit,
      child: BlocBuilder<AudioCubit, AudioState>(
        builder: (final BuildContext context, final AudioState audioState) {
          if (audioState is AudioStateInitial) {
            return const Spinner();
          } else {
            return DecoratedBox(
              decoration: BoxDecoration(
                color: ConversationTheme.SOMBRE == theme
                    ? AppCouleurs.gris
                    : AppCouleurs.blanc,
                borderRadius: const BorderRadius.all(
                  AppRadius.messageRadius,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(AppEspacements.normal),
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        GestureDetector(
                          onTap: () async {
                            if (audioState is AudioEnCoursState) {
                              if (audioState.estFini()) {
                                await BlocProvider.of<AudioCubit>(context)
                                    .relancerDuDebut();
                              } else {
                                if (audioState.estEnLecture()) {
                                  await BlocProvider.of<AudioCubit>(
                                    context,
                                  ).pause();
                                } else {
                                  await BlocProvider.of<AudioCubit>(
                                    context,
                                  ).lancerAudio(context);
                                }
                              }
                            }
                          },
                          child: Icon(
                            (audioState is AudioEnCoursState)
                                ? audioState.estFini()
                                    ? Icons.replay
                                    : (audioState.estEnLecture()
                                        ? Icons.pause
                                        : Icons.play_arrow)
                                : Icons.error_outline,
                            color: AppCouleurs.blanc,
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: AppEspacements.normal,
                            ),
                            child: Material(
                              color: ConversationTheme.SOMBRE == theme
                                  ? AppCouleurs.gris
                                  : AppCouleurs.gris,
                              child: Slider(
                                value: (audioState as AudioEnCoursState)
                                    .progression,
                                thumbColor: AppCouleurs.blanc,
                                secondaryActiveColor: AppCouleurs.blanc,
                                activeColor: couleur,
                                inactiveColor: AppCouleurs.blanc,
                                onChangeStart: (
                                  final double value,
                                ) async {
                                  await BlocProvider.of<AudioCubit>(
                                    context,
                                  ).pause(
                                    relancerLectureApresChangementSlider:
                                        audioState.estEnLecture(),
                                  );
                                },
                                onChangeEnd: (final double value) async {
                                  if (audioState
                                      .relancerLectureApresChangementDuSlider) {
                                    await BlocProvider.of<AudioCubit>(
                                      context,
                                    ).lancerAudio(context);
                                  }
                                },
                                onChanged: (final double value) async {
                                  await audioState.audioPlayer.seek(
                                    Duration(
                                      seconds:
                                          ((audioState.audioPlayer.duration ??
                                                          Duration.zero)
                                                      .inSeconds *
                                                  value)
                                              .toInt(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (auteur != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          auteur!,
                          style: AppPolices.citation,
                        ),
                      ),
                  ],
                ),
              ),
            );
          }
        },
      ),
    );
  }
}
