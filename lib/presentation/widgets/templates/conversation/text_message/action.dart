import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';

class Action extends ElementDeConversationWidget {
  const Action({required this.action, super.key});

  final void Function() action;

  @override
  Widget build(final BuildContext context) {
    action();
    return Container();
  }
}
