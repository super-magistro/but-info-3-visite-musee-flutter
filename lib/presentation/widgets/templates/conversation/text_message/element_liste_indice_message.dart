import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

import '../../../../../domain/models/indice.dart';
import '../../../molecules/Liste_indices.dart';

class ConversationElementListeIndicesMessage extends ElementDeConversation {
  final Map<Indice, bool> indices;
  const ConversationElementListeIndicesMessage({
    super.temporisation = 500,
    super.estUnELementBloquant = false,
    required this.indices,
  });

  @override
  ElementDeConversationWidget getWidget({
    ConversationTheme theme = ConversationTheme.SOMBRE,
  }) =>
      ListeIndices(indices: indices);
}
