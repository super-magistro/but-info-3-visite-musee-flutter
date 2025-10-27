import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/styles/radius.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/bouton_pour_conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';

class BoutonsMessage extends ElementDeConversationWidget {
  final List<BoutonPourConversation> boutons;

  const BoutonsMessage({
    required this.boutons,
    super.key,
  }) : super(messagePrendTouteLaLargeur: true);

  @override
  Widget build(final BuildContext context) {
    final ScrollController scrollController = ScrollController();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        if (boutons.length >= 2 && Device.screenType == ScreenType.mobile)
          Column(
            children: <Widget>[
              SingleChildScrollView(
                controller: scrollController,
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: boutons
                      .map(
                        (final BoutonPourConversation bouton) => Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10.sp),
                          child: ElevatedButton(
                            onPressed: bouton.callback,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: bouton.couleur,
                              shape: const RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.all(AppRadius.boutonRadius),
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 10.sp,
                                horizontal: 3.sp,
                              ),
                              child: Texte(
                                contenu: bouton.texte,
                                taille: AppPolices.corpsDeTexte.copyWith(
                                  color: bouton.texteCouleur,
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          )
        else
          Wrap(
            alignment: WrapAlignment.end,
            runSpacing: 16,
            children: boutons
                .map(
                  (final BoutonPourConversation bouton) => Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10.sp),
                    child: ElevatedButton(
                      onPressed: bouton.callback,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: bouton.couleur,
                        shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.all(AppRadius.boutonRadius),
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 10.sp,
                          horizontal: Device.screenType == ScreenType.tablet
                              ? 10.sp
                              : 3.sp,
                        ),
                        child: Texte(
                          contenu: bouton.texte,
                          taille: AppPolices.corpsDeTexte.copyWith(
                            color: bouton.texteCouleur,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}
