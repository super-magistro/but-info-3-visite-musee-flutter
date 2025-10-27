import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';

class EspacementConversation extends ElementDeConversationWidget {
  const EspacementConversation({
    required this.taille,
    super.key,
  });

  final double taille;

  @override
  Widget build(final BuildContext context) => SizedBox(height: taille);
}
