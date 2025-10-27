import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/radius.dart';
import 'package:visite_musee/presentation/utils/video_controller.dart';
import 'package:visite_musee/presentation/widgets/molecules/video_lecteur.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class VideoMessage extends ElementDeConversationWidget {
  const VideoMessage({
    required this.videoController,
    super.key,
    this.theme = ConversationTheme.SOMBRE,
  });

  final VideoController videoController;
  final ConversationTheme theme;

  @override
  Widget build(final BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            width: 2,
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.all(AppRadius.normalRadius),
          child: VideoLecteur(
            videoController: videoController,
            couleurUI: AppCouleurs.principale,
          ),
        ),
      );
}
