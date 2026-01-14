import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

import '../../../../../domain/models/indice.dart';
import '../../../molecules/Liste_indices.dart';
import '../../../molecules/liste_indice_finale.dart';

class ConversationElementListeIndicesMessage extends ElementDeConversation {
  final Map<Indice, bool> indices;
  final bool ConvFinale;

  const ConversationElementListeIndicesMessage({
    super.temporisation = 500,
    super.estUnELementBloquant = false,
    this.ConvFinale = false,
    required this.indices,
  });

  @override
  ElementDeConversationWidget getWidget({
    ConversationTheme theme = ConversationTheme.SOMBRE,
  }) {
    if (ConvFinale) {
      return ListeIndiceFinale(indices: indices);
    } else {
      return ListeIndices(indices: indices);
    }
  }
}
