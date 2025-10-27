import 'dart:ui';

import 'package:visite_musee/presentation/cubit/audio/audio_cubit.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/audio_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class ConversationElementAudioMessage extends ElementDeConversation {
  const ConversationElementAudioMessage({
    required this.audio,
    required this.audioCubit,
    required this.couleur,
    this.auteur,
    this.theme = ConversationTheme.SOMBRE,
  });

  final String audio;
  final String? auteur;
  final Color couleur;
  final AudioCubit audioCubit;
  final ConversationTheme theme;

  @override
  ElementDeConversationWidget getWidget({
    final ConversationTheme theme = ConversationTheme.SOMBRE,
  }) =>
      AudioMessage(
        auteur: auteur,
        audioCubit: audioCubit,
        audio: audio,
        couleur: couleur,
        theme: theme,
      );
}
