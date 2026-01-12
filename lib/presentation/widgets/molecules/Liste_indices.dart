import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';

import '../../../domain/models/indice.dart';
import '../../cubit/indice/indice_cubit.dart';
import '../../cubit/indice/indice_state.dart';
import '../atomes/indice_image.dart';

class ListeIndices extends ElementDeConversationWidget {
  const ListeIndices({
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

        return Container(
          margin: const EdgeInsets.fromLTRB(50, 10, 0, 0),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in indices.entries)
                if (entry.key.type == IndiceType.image)
                  IndiceImage(
                    lienImage: entry.key.value,
                    decouvert: entry.value,
                  )
                else
                  (/*
                    texte: entry.key.value,
                    decouvert: entry.value,*/
                      Text("inidice hihihihihih")),
            ],
          ),
        );
      },
    );
  }
}
