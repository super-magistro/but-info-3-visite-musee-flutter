import 'dart:async';

import 'package:flick_video_player/flick_video_player.dart';
import 'package:video_player/video_player.dart';

class VideoController {
  VideoController({
    required this.urlVideo,
  }) {
    flickManager = FlickManager(
      videoPlayerController: VideoPlayerController.networkUrl(
        Uri.parse(
          urlVideo,
        ),
      ),
      autoPlay: false,
    );
  }

  final String urlVideo;
  late FlickManager flickManager;

  void quitterVideo() {
    unawaited(flickManager.flickControlManager!.pause());
  }
}
