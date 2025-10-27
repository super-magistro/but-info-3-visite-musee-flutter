import 'package:flutter/material.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/presentation/widgets/molecules/barre_boutons.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_audio.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_zoom_image.dart';

class BarreBoutonsDetailOeuvre extends StatelessWidget {
  const BarreBoutonsDetailOeuvre({required this.oeuvre});

  final Oeuvre oeuvre;

  @override
  Widget build(final BuildContext context) => BarreBoutons(listeBoutons: [
        if (oeuvre.audios.isNotEmpty) BoutonAudio(oeuvre: oeuvre),
        BoutonZoomImage(oeuvre: oeuvre)
      ]);
}
