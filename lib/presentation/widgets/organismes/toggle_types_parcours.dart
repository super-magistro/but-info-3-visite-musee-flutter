import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/parcoursScenarise/parcoursScenarise_cubit.dart';
import '../../cubit/publicationCubit/publication_cubit.dart';
import '../../styles/couleurs.dart';
import '../../styles/polices.dart';

class ToggleTypesParcours extends StatelessWidget {
  final bool isParcoursScenarisesSelected;
  final bool isDeviceTablet;

  const ToggleTypesParcours({
    required this.isParcoursScenarisesSelected,
    required this.isDeviceTablet,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final widthPerButton = isDeviceTablet
            ? (constraints.maxWidth / 2.5)
            : (constraints.maxWidth / 2) - 2;
        return Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: AppCouleurs.principale,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(50.0),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(50.0),
            child: ToggleButtons(
              constraints: BoxConstraints.expand(
                width: widthPerButton,
              ),
              fillColor: Colors.transparent,
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              renderBorder: false,
              color: Colors.white60,
              // Texte non-sélectionn&
              selectedColor: Colors.white,
              // Texte sélectionné
              isSelected: [
                !isParcoursScenarisesSelected,
                isParcoursScenarisesSelected,
              ],
              onPressed: (int index) {
                index == 0
                    ? context
                        .read<ParcoursScenariseCubit>()
                        .selectParcoursScenarises(false)
                    : context
                        .read<ParcoursScenariseCubit>()
                        .selectParcoursScenarises(true);
                context.read<PublicationCubit>().chargerNotesScenarisees();
              },
              children: <Widget>[
                Container(
                    // C'est ici qu'on crée l'espace (le gap)
                    margin: const EdgeInsets.all(4.0),
                    decoration: BoxDecoration(
                      color: !isParcoursScenarisesSelected
                          ? AppCouleurs.principale
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(50.0),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Classiques',
                      style: !isParcoursScenarisesSelected
                          ? AppPolices.titre3
                              .copyWith(fontWeight: FontWeight.bold)
                          : AppPolices.titre3.copyWith(color: Colors.white60),
                    )),
                Container(
                    margin: const EdgeInsets.all(4.0),
                    padding: const EdgeInsets.all(8.0),
                    decoration: BoxDecoration(
                      color: isParcoursScenarisesSelected
                          ? AppCouleurs.principale
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(50.0),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'Avec énigmes',
                      style: isParcoursScenarisesSelected
                          ? AppPolices.titre3
                              .copyWith(fontWeight: FontWeight.bold)
                          : AppPolices.titre3.copyWith(color: Colors.white60),
                    )),
              ],
            ),
          ),
        );
      },
    );
  }
}
