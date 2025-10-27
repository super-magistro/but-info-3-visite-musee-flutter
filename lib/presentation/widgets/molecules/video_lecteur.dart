import 'package:flick_video_player/flick_video_player.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/utils/video_controller.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class VideoLecteur extends StatelessWidget {
  const VideoLecteur({
    required this.videoController,
    required this.couleurUI,
    this.legende,
    super.key,
  });

  final VideoController videoController;
  final String? legende;
  final Color couleurUI;

  @override
  Widget build(final BuildContext context) => Stack(
      children: <Widget>[
        Center(
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: FlickVideoPlayer(
              flickManager: videoController.flickManager,
              flickVideoWithControls: FlickVideoWithControls(
                controls: FlickPortraitControls(
                  progressBarSettings: FlickProgressBarSettings(
                    playedColor: couleurUI,
                    handleColor: couleurUI,
                  ),
                ),
              ),
            ),
          ),
        ),
          if(legende != null)
          Align(
            alignment: Alignment.bottomCenter,
            child: Texte(
              contenu: legende!,
              padding: EdgeInsets.only(bottom: 20.sp),
              taille: TextStyle(
                color: AppCouleurs.blanc,
                fontSize: 20.sp,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
      ],
    );
}
