class MediaSynchro {
  final String? signature;

  String get nom => url.split('/').last;

  final String url;

  MediaSynchro({required this.url, this.signature});
}
