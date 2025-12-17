import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/presentation/cubit/audioAnecdote/audio_anecdote_cubit.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_quitter_parcours.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_retour.dart';

class ArrierePlanDetailsOeuvre extends StatefulWidget {
  const ArrierePlanDetailsOeuvre({
    required this.ratioEcranPourTitre,
    required this.oeuvre,
    required this.tailleImageDuHaut,
    required this.tailleMinimalePanneau,
    required this.tailleMaximalePanneau,
    required this.taillePanneau,
    required this.dansParcours,
    super.key,
  });

  final num ratioEcranPourTitre;
  final Oeuvre oeuvre;
  final double tailleImageDuHaut;
  final double tailleMinimalePanneau;
  final double tailleMaximalePanneau;
  final double taillePanneau;
  final bool dansParcours;

  @override
  State<ArrierePlanDetailsOeuvre> createState() =>
      _ArrierePlanDetailsOeuvreState();
}

class _ArrierePlanDetailsOeuvreState extends State<ArrierePlanDetailsOeuvre> {
  GlobalKey exit = GlobalKey();
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(final BuildContext context) {
    final double tailleExtensionPanneau =
        widget.tailleMaximalePanneau - widget.tailleMinimalePanneau;
    return Stack(
      children: <Widget>[
        Container(
          height: widget.tailleImageDuHaut,
          decoration: BoxDecoration(
            image: DecorationImage(
              colorFilter: ColorFilter.mode(
                Colors.grey[400]!,
                BlendMode.modulate,
              ),
              image: ImageStockage(widget.oeuvre.imagePrincipale.nom),
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: AppEspacements.normal,
                right: AppEspacements.normal,
                bottom: AppEspacements.moyenGrand,
                top: AppEspacements.petit,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: BoutonRetour(
                          onTap: () async {
                            await BlocProvider.of<AudioAnecdoteCubit>(context)
                                .supprimerChaqueAudioPlayer();
                            Navigator.pop(context);
                          },
                        ),
                      ),
                      if (widget.dansParcours) const BoutonQuitterParcours(),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          //Media query pour obtenir la taille de l'ecran
          top: MediaQuery.of(context).size.height * widget.ratioEcranPourTitre -
              //On soustrait la taille du panneau pour obtenir la position du titre
              widget.tailleMinimalePanneau -
              //On soustrait taillePanneau(qui est le % d'ouverture du panneau) * par la taille de l'extension du panneaué
              (widget.taillePanneau * tailleExtensionPanneau),
          child: Stack(
            children: <Widget>[
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: AppEspacements.espacementLateralPage,
                ),
                child: FittedBox(
                  alignment: Alignment.centerLeft,
                  fit: BoxFit.scaleDown,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    // Alignement à gauche
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.9,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            widget.oeuvre.nom,
                            style: AppPolices.titre4enGras,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      if (widget.oeuvre.date != null)
                        Column(
                          children: <Widget>[
                            SizedBox(
                              width: AppEspacements.normal,
                            ),
                            Texte(
                              contenu: widget.oeuvre.date!,
                              taille: AppPolices.titre3,
                            ),
                            SizedBox(
                              height: AppEspacements.normal,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
