import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/variables.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_icone_sur_cercle.dart';
import 'package:visite_musee/presentation/widgets/molecules/image_plein_ecran.dart';

class BoutonsActionOeuvre extends StatefulWidget {
  const BoutonsActionOeuvre({required this.oeuvre, super.key});

  final Oeuvre oeuvre;

  @override
  State<BoutonsActionOeuvre> createState() => _BoutonsActionOeuvreState();
}

class _BoutonsActionOeuvreState extends State<BoutonsActionOeuvre> {
  bool isPlaying = false;

  final AudioPlayer audioPlayer = AudioPlayer();

  @override
  void dispose() {
    unawaited(audioPlayer.dispose());
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) => Stack(
        children: <Widget>[
          if (widget.oeuvre.audios.isNotEmpty)
            Positioned(
              top: 10,
              right: 10.sp,
              child: BoutonIconeSurCercle(
                image: Image(
                  image: isPlaying
                      ? const AssetImage('assets/icons/icon_audio_off.png')
                      : const AssetImage('assets/icons/icon_audio.png'),
                  color: AppCouleurs.blanc,
                  width: 22.sp,
                ),
                couleurFond: AppCouleurs.blanc,
                onTap: () async {
                  if (isPlaying) {
                    setState(() {
                      isPlaying = false;
                    });
                    await audioPlayer.stop();
                  } else if (widget.oeuvre.audios.first.titre != null) {
                    setState(() {
                      isPlaying = true;
                    });
                    await audioPlayer.setFilePath(
                      path + widget.oeuvre.audios.first.titre!,
                    );
                    await audioPlayer.play();
                  }
                },
              ),
            ),
          Positioned(
            top: 10,
            right: -30.sp,
            child: BoutonIconeSurCercle(
              image: Image(
                image: const AssetImage('assets/icons/icon_zoom.png'),
                color: AppCouleurs.blanc,
                width: 20.sp,
              ),
              couleurFond: AppCouleurs.blanc,
              onTap: () async {
                await showDialog<Widget>(
                  barrierColor: AppCouleurs.noirFonce,
                  context: context,
                  builder: (final _) => ImagePleinEcran(
                    nomImage: widget.oeuvre.imageDeBase.nom,
                    auteur: widget.oeuvre.imageDeBase.auteur,
                    legende: widget.oeuvre.imageDeBase.legende,
                  ),
                );
              },
            ),
          ),
        ],
      );
}
