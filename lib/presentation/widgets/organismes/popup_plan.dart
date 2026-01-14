import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

import '../../../domain/models/oeuvre.dart';
import '../../cubit/parcours/parcours_cubit.dart';
import '../../styles/couleurs.dart';
import '../../styles/polices.dart';
import '../atomes/image_stockage.dart';
import '../atomes/texte.dart';

class PopUpPlan extends StatefulWidget {
  @override
  State<PopUpPlan> createState() => _PopUpPlanState();
}

class _PopUpPlanState extends State<PopUpPlan> {
  // On stocke le futur pour éviter de le recréer à chaque rebuild
  late Future<ui.Image> _imageFuture;

  @override
  void initState() {
    super.initState();
    final oe = context.read<ParcoursCubit>().getOeuvreActuelle()!;
    _imageFuture = _getImageDimensions(oe.salle!.decoupe!.carte.titre);
  }

  Future<ui.Image> _getImageDimensions(String path) async {
    final Completer<ui.Image> completer = Completer();
    ImageStockage(path).resolve(const ImageConfiguration()).addListener(
      ImageStreamListener((ImageInfo info, bool _) {
        if (!completer.isCompleted) completer.complete(info.image);
      }),
    );
    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    final Oeuvre prochaineOeuvre =
        context.read<ParcoursCubit>().getOeuvreActuelle()!;

    return SimpleDialog(
      backgroundColor: AppCouleurs.noir,
      contentPadding: const EdgeInsets.all(16.0),
      children: [
        SizedBox(
          width: 95.w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(mainAxisAlignment: MainAxisAlignment.end, children: <Widget>[
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.close,
                      size: AppPolices.grandTitre.fontSize,
                      color: AppCouleurs.blanc),
                ),
              ]),
              const SizedBox(height: 10),
              Texte(
                contenu: "La prochaine oeuvre se trouve ici :",
                taille: AppPolices.titre3,
                alignement: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                "${prochaineOeuvre.salle!.decoupe!.nom.split('-').first} - Salle ${prochaineOeuvre.salle!.nom.split('-').first}",
                style: TextStyle(
                  color: AppCouleurs.principale,
                  fontSize: AppPolices.titre2.fontSize,
                  fontWeight: AppPolices.titre2.fontWeight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              _buildPlan(prochaineOeuvre),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildPlan(Oeuvre prochaineOeuvre) {
    final String imagePlan = prochaineOeuvre.salle!.decoupe!.carte.titre;

    return FutureBuilder<ui.Image>(
      future: _imageFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SizedBox(
            height: 200,
            child: Center(
                child:
                    CircularProgressIndicator(color: AppCouleurs.principale)),
          );
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final double largeurDialog = constraints.maxWidth;
            final double ratio = snapshot.data!.height / snapshot.data!.width;
            final double hauteurImage = largeurDialog * ratio;

            final double posX =
                (largeurDialog * double.parse(prochaineOeuvre.coordonnees!.x)) /
                    100;
            final double posY =
                (hauteurImage * double.parse(prochaineOeuvre.coordonnees!.y)) /
                    100;

            return Container(
              height: hauteurImage,
              width: largeurDialog,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppCouleurs.gris, width: 0.5),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image(
                        image: ImageStockage(imagePlan),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: posY - 14.sp,
                    left: posX - 14.sp,
                    child: _buildPointOeuvre(prochaineOeuvre),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPointOeuvre(Oeuvre oeuvre) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppCouleurs.principale,
        shape: BoxShape.circle,
      ),
      child: CircleAvatar(
        radius: 14.sp,
        backgroundColor: AppCouleurs.blanc,
        child: CircleAvatar(
          radius: 12.sp,
          backgroundImage: ImageStockage(oeuvre.imagePrincipale.nom),
        ),
      ),
    );
  }
}
