import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';

import '../../../domain/models/quizz.dart';

class ConversationState {
  List<ElementDeConversation> elementsAAfficher;

  List<ElementDeConversationWidget> elementsVisibles =
      <ElementDeConversationWidget>[];
  final Quiz? quizAouvrir;

  int nombreElementDejaVues = 0;

  List<String?> listeAvatars = <String?>[];

  bool afficherAttente = false;
  bool estUneListeImbriquee = false;
  bool unElementEstEnCoursDAffichage = false;

  ConversationState({
    required this.elementsAAfficher,
    this.elementsVisibles = const <ElementDeConversationWidget>[],
    this.nombreElementDejaVues = 0,
    this.listeAvatars = const <String?>[],
    this.afficherAttente = false,
    this.estUneListeImbriquee = false,
    this.quizAouvrir,
  });

  ConversationState copierAvec({
    final List<ElementDeConversation>? elementsAAfficher,
    final List<ElementDeConversationWidget>? elementsVisibles,
    final List<String?>? listeAvatars,
    final int? nombreElementDejaVues,
    final bool? afficherAttente,
    final bool? estUneListeImbriquee,
    final Quiz? quizAouvrir,
  }) =>
      ConversationState(
        elementsAAfficher: elementsAAfficher ?? this.elementsAAfficher,
        elementsVisibles: elementsVisibles ?? this.elementsVisibles,
        nombreElementDejaVues:
            nombreElementDejaVues ?? this.nombreElementDejaVues,
        listeAvatars: listeAvatars ?? this.listeAvatars,
        afficherAttente: afficherAttente ?? this.afficherAttente,
        quizAouvrir: quizAouvrir,
      );
}
