import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/bouton_conversation.dart';
import 'package:visite_musee/utils/text_formatter.dart';

class ModaleFinDeParcours extends StatelessWidget {
  const ModaleFinDeParcours({
    required this.nomParcours,
    required this.parcoursSuggere,
    required this.context,
    required this.changerDeParcours,
    super.key,
  });

  Future<void> ouvrirModale() async {
    await showDialog<String>(
      context: context,
      builder: (final BuildContext context) => ModaleFinDeParcours(
        nomParcours: nomParcours,
        parcoursSuggere: parcoursSuggere,
        changerDeParcours: changerDeParcours,
        context: context,
      ),
    );
  }

  final VoidCallback changerDeParcours;
  final String nomParcours;
  final Parcours? parcoursSuggere;
  final BuildContext context;

  @override
  Widget build(final BuildContext context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2.w),
        ),
        title: Text('Terminer le parcours', style: AppPolices.titre2),
        content: TextFormatter.formatterTexte(
          "Tu as fini le parcours **$nomParcours**. Tu peux maintenant aller sur la page d'accueil pour découvrir un autre parcours.${(parcoursSuggere != null) ? " Cependant, je te suggère d'aller jeter un œil au parcours **${parcoursSuggere!.titre}**." : ""}",
          AppCouleurs.blanc,
        ),
        actions: <Widget>[
          BoutonsConversation(
            boutons: <BoutonPourConversation>[
              BoutonPourConversation(
                'Rester sur ce parcours',
                () => Navigator.pop(context, 'Annuler'),
                AppCouleurs.gris!,
              ),
              BoutonPourConversation(
                "Aller à l'accueil",
                () async {
                  BlocProvider.of<ParcoursCubit>(context)
                      .reinitialiserParcours();
                  await Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/page_accueil',
                    (final Route<dynamic> route) => false,
                  );
                },
                AppCouleurs.gris!,
              ),
              BoutonPourConversation(
                'Voir le parcours suggéré',
                changerDeParcours,
                AppCouleurs.principale,
              ),
            ],
          ),
        ],
      );
}
