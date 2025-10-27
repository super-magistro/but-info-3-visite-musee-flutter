import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/atomes/avatar.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

class ConversationListeItem extends StatelessWidget {
  const ConversationListeItem({
    required this.avatar,
    required this.child,
    this.messagePrendTouteLaLargeur = false,
    super.key,
  });

  final Widget child;
  final String? avatar;
  final bool messagePrendTouteLaLargeur;

  @override
  Widget build(final BuildContext context) => Padding(
        padding: EdgeInsets.only(left: AppEspacements.petit),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(
              flex: messagePrendTouteLaLargeur ? 0 : tailleAvatar,
              child:
                  avatar != null ? Avatar(avatar: avatar!) : const SizedBox(),
            ),
            Expanded(
              flex: messagePrendTouteLaLargeur ? 100 : tailleMessage,
              child: Padding(
                padding: EdgeInsets.only(
                  left: AppEspacements.petit,
                ),
                child: child,
              ),
            ),
          ],
        ),
      );
}
