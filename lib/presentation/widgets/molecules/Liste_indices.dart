import 'package:flutter/material.dart';

import '../../styles/couleurs.dart';
import '../../styles/espacements.dart';
import '../atomes/indice_image.dart';
import '../templates/conversation/vars.dart';
import 'image_plein_ecran.dart';

class ListeIndices extends StatelessWidget {
  const ListeIndices({
    super.key,
    required this.indices,
  });

  final Map<String, bool> indices;
  final ConversationTheme theme = ConversationTheme.SOMBRE;

  @override
  Widget build(final BuildContext context) {
    return Container(
      //A enlever selon dans quoi la liste d'indice sera appelé
      margin: EdgeInsets.fromLTRB(50, 10, 0, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme == ConversationTheme.SOMBRE ? sombre : claire,
          borderRadius: const BorderRadius.only(
            bottomRight: Radius.circular(25),
            topRight: Radius.circular(25),
            topLeft: Radius.circular(25),
          ),
        ),
        /*ça padd */
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppEspacements.normal,
            vertical: AppEspacements.petit,
          ),
          child: Wrap(
            spacing: AppEspacements.petit,
            runSpacing: AppEspacements.petit,
            children: [
              for (final entry in indices.entries)
                GestureDetector(
                  onTap: () async {
                    await showDialog(
                      context: context,
                      barrierColor: AppCouleurs.noirFonce,
                      builder: (_) => ImagePleinEcran(
                        nomImage: entry.key,
                        auteur: "",
                        legende: "",
                      ),
                    );
                  },
                  child: IndiceImage(
                    lienImage: entry.key,
                    decouvert: entry.value,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
  /* bulle de message si j'ai bien compris */
}
