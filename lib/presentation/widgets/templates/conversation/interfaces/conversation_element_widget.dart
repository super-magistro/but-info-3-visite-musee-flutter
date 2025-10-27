import 'package:flutter/cupertino.dart';

abstract class ElementDeConversationWidget extends StatelessWidget {
  const ElementDeConversationWidget({
    this.messagePrendTouteLaLargeur = false,
    super.key,
  });

  final bool messagePrendTouteLaLargeur;

  @override
  Widget build(final BuildContext context);
}
