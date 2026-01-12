import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/image_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/text_message.dart';

import '../../../domain/models/indice.dart';
import '../../cubit/indice/indice_cubit.dart';
import '../../cubit/indice/indice_state.dart';
import '../atomes/indice_image.dart';

class ListeIndices extends ElementDeConversationWidget {
  ListeIndices({
    super.key,
    required,
    required this.indices,
  });

  final Map<Indice, bool> indices;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<IndiceCubit, IndiceState>(
      builder: (context, state) {
        final indices = state.listeIndices;

        /* storage of new dicovered clue and the old uncovered clues*/
        final nouvelIndice = state.dernierIndiceDecouvert;
        final anciensIndices = state.listeIndices.entries
            .where((e) => e.value == true && e.key != nouvelIndice)
            .toList();

        /* Checking how many clues are left to uncover + case where there are no clues */
        final int restants = state.nbIndices - anciensIndices.length;
        if (restants <= 0) return const SizedBox.shrink();

        final layout = _computeLayout(
          anciensIndices.map((e) => e.key).toList(),
        );
        return Align(
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /* Nouvel Indice */
              TextMessage(message: "Voici votre nouvel indice"),
              _buildIndice(
                MapEntry(nouvelIndice!, true),
              ),

              /* affichage des anciens indices*/
              if (anciensIndices.isNotEmpty) ...[
                const SizedBox(height: 12),
                TextMessage(
                  message: "Voici les indices déjà découverts",
                ),
                _buildOldIndices(anciensIndices, layout),
              ],
              if (anciensIndices.length != state.nbIndices)
                TextMessage(
                  message:
                      "Il vous reste $restants indice${restants > 1 ? 's' : ''} à retrouver",
                ),
              Container(
                width: 85.w,
                margin: EdgeInsets.only(left: 2.w, top: 1.h, bottom: 1.h),
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFD9D9D9),
                  borderRadius: BorderRadius.circular(35),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    restants,
                    (_) => const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: IndiceImage(
                        lienImage: 'cadeauIndiceferme.png',
                        decouvert: false,
                      ),
                    ),
                  ),
                ),
              )
            ],
          ),
        );
      },
    );
  }
}

Widget _buildOldIndices(
  List<MapEntry<Indice, bool>> indices,
  _IndiceLayout layout,
) {
  if (layout == _IndiceLayout.image) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: indices.map(_buildIndice).toList(),
    );
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: indices.map(_buildIndice).toList(),
  );
}

/* The indice */
Widget _buildIndice(MapEntry<Indice, bool> entry) {
  final indice = entry.key;
  final decouvert = entry.value;

  if (indice.type == IndiceType.image) {
    return Container(
        width: 85.w,
        margin: EdgeInsets.only(left: 2.w, top: 1.h, bottom: 1.h),
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: const Color(0xFFD9D9D9),
          borderRadius: BorderRadius.circular(35),
        ),
        child: Center(child: ImageMessage(image: indice.value)));
  }

  // text
  return Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 8),
    child: TextMessage(
      message: indice.value,
    ),
  );
}

enum _IndiceLayout { image, colonne }

_IndiceLayout _computeLayout(List<Indice> indices) {
  final hasText = indices.any((i) => i.type == IndiceType.text);
  return hasText ? _IndiceLayout.colonne : _IndiceLayout.image;
}
