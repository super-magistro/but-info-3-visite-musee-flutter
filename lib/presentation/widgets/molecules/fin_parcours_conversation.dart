import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/parcours.dart';
import 'package:visite_musee/main.dart';
import 'package:visite_musee/presentation/cubit/conversation/conversation_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/publicationCubit/publication_cubit.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/bouton_pour_conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/bouton_message/element_multi_bouton_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/conversation.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_espacement.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_gallerie_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_reponses.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

import '../../../domain/models/enigme_finale.dart';
import '../../../domain/models/parcours_scenarise.dart';
import '../../cubit/indice/indice_cubit.dart';
import '../../cubit/indice/indice_state.dart';
import '../../cubit/parcoursScenarise/parcoursScenarise_cubit.dart';
import '../templates/conversation/text_message/element_indice_message.dart';
import '../templates/conversation/text_message/element_liste_indice_message.dart';

class FinParcoursConversation extends StatefulWidget {
  const FinParcoursConversation({
    required this.nomParcours,
    required this.parcoursSuggere,
    required this.context,
    this.onResultatEnigme,
    super.key,
  });

  final String nomParcours;
  final Parcours? parcoursSuggere;
  final BuildContext context;
  final Function(bool aGagne)? onResultatEnigme;

  @override
  State<FinParcoursConversation> createState() =>
      _FinParcoursConversationState();
}

class _FinParcoursConversationState extends State<FinParcoursConversation> {
  late ConversationCubit conversation;
  late IndiceState indiceState;
  EnigmeFinal? _enigme;

  String? _selectedSuspectId;
  final Set<String> _eliminatedSuspectsIds = {};
  bool _quizResolu = false;

  int _errorCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    final parcoursState = BlocProvider.of<ParcoursCubit>(widget.context).state;
    final bool estScenarise = parcoursState.parcours?.isScenarise ?? false;

    conversation = ConversationCubit(
      theme: ConversationTheme.SOMBRE,
      elementsAAfficher: [],
      avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',
    );

    if (estScenarise) {
      _initEnigmeScenarisee();
    } else {
      conversation.ajouterElements(_initialiserElementsClassiques());
      setState(() => _isLoading = false);
    }
  }

  void _initEnigmeScenarisee() {
    final scenariseState = context.read<ParcoursScenariseCubit>().state;
    
    if (scenariseState.contenuParcours != null) {
      _enigme = scenariseState.contenuParcours!.enigmeFinal;
      _isLoading = false;
      final elements = _initialiserElementsScenarises();
      conversation.ajouterElements(elements);
    } else {
      // Fallback si pas de données scenarisées
      conversation.ajouterElements(_initialiserElementsClassiques());
      setState(() => _isLoading = false);
    }
  }

  List<ElementDeConversation> _initialiserElementsClassiques() {
    final List<ElementDeConversation> res = [
      ConversationElementTexteMessage(
        'Félicitations, tu as terminé le parcours **${widget.nomParcours}**',
        temporisation: 0,
      ),
      const ConversationElementTexteMessage(
        "J'espère que tu as apprécié cette visite. Tu peux maintenant retourner à l'accueil pour continuer à explorer le musée.",
        temporisation: 500,
      ),
    ];
    _ajouterSuggestionEtBoutons(res);
    return res;
  }

  List<ElementDeConversation> _initialiserElementsScenarises() {
    if (_enigme == null) return [];
    indiceState = context.read<IndiceCubit>().state;

    final List<ElementDeConversation> elements = [];

    for (var msg in _enigme!.introMessages) {
      elements.add(ConversationElementTexteMessage(
        msg.replaceAll("{nomParcours}", widget.nomParcours),
        temporisation: 500,
      ));
    }

    elements.add(ConversationElementListeIndicesMessage(
      indices: indiceState.listeIndices,
      ConvFinale: true,
    ));

    elements.add(_buildQuizElement());
    return elements;
  }

  Color hexToColor(String code) {
    if (code.startsWith('#')) {
      return Color(int.parse(code.substring(1, 7), radix: 16) + 0xFF000000);
    }
    return Colors.white;
  }

  ConversationElementResponsesList _buildQuizElement() {
    final List<Map<String, dynamic>> suspects = _enigme!.suspects.map((s) {
      return {
        'id': s.id,
        'name': s.name,
        'imagePath': s.imagePath,
        'borderColor': hexToColor(s.colorHex),
      };
    }).toList();

    return ConversationElementResponsesList(
      suspectsData: suspects,
      selectedSuspectId: _selectedSuspectId,
      eliminatedSuspectsIds: _eliminatedSuspectsIds,
      temporisation: 0,
      estUnELementBloquant: true,
      onSuspectSelected: (suspectId) => _handleSuspectSelection(suspectId),
    );
  }

  void _handleSuspectSelection(String suspectId) {
    if (_quizResolu || _enigme == null) return;

    if (suspectId == _enigme!.correctSuspectId) {
      setState(() {
        _quizResolu = true;
        _selectedSuspectId = suspectId;
      });
      conversation.supprimerDernierMessage();
      _ajouterSequenceFinale(isVictory: true);
    } else {
      if (!_eliminatedSuspectsIds.contains(suspectId)) {
        setState(() {
          _eliminatedSuspectsIds.add(suspectId);
          _errorCount++;
        });

        conversation.supprimerDernierMessage();

        if (_errorCount < _enigme!.maxErrors) {
          _afficherIndice();
        } else {
          setState(() => _quizResolu = true);
          _ajouterSequenceFinale(isVictory: false);
        }
      }
    }
  }

  void _afficherIndice() {
    if (_enigme == null || _enigme!.indicesBonus.isEmpty) return;
    
    // On boucle sur les indices si on a plus d'erreurs que d'indices prévus
    final index = (_errorCount - 1) % _enigme!.indicesBonus.length;
    final indice = _enigme!.indicesBonus[index];

    conversation.ajouterElements([
      const ConversationElementTexteMessage(
        "Ce n'est pas le bon coupable... Voici un nouvel indice pour t'aider :",
        temporisation: 500,
      ),
      if (indice.type.name == 'image')
        ConversationElementIndiceImageMessage(
          indice.value,
          imageDeBase: indice.value,
          auteur: "Wilson",
          legende: "Indice n°$_errorCount",
        )
      else
        ConversationElementTexteMessage(indice.value),
      _buildQuizElement()
    ]);
  }

  void _ajouterSequenceFinale({required bool isVictory}) {
    final List<ElementDeConversation> elements = [];
    final List<String> messages = isVictory ? _enigme!.victoryMessages : _enigme!.defeatMessages;

    for (var msg in messages) {
      elements.add(ConversationElementTexteMessage(msg));
    }

    if (widget.onResultatEnigme != null) {
      widget.onResultatEnigme!(isVictory);
    }

    _ajouterSuggestionEtBoutons(elements);
    conversation.ajouterElements(elements);
  }

  void _ajouterSuggestionEtBoutons(List<ElementDeConversation> elements) {
    if (widget.parcoursSuggere != null) {
      elements.addAll(<ElementDeConversation>[
        ConversationElementTexteMessage(
          "Cependant, je te suggère d'aller jeter un œil au parcours **${widget.parcoursSuggere?.titre}**.",
        ),
        ConversationElementTexteMessage(widget.parcoursSuggere!.description),
        const ConversationElementTexteMessage(
            'Voici quelques œuvres que tu pourrais y découvrir :'),
        ConversationElementGallerie(
          widget.parcoursSuggere!.listeOeuvres
              .where((e) => e.oeuvre != null)
              .map((e) => e.oeuvre!.imagePrincipale.nom)
              .toList(),
        ),
      ]);
    }

    elements.add(
      ConversationElementMultiBouton(
        estUnELementBloquant: false,
        _genererBoutonsFinaux(),
      ),
    );
    elements.add(ConversationElementEspacement(hauteur: 20.sp));
  }

  List<BoutonPourConversation> _genererBoutonsFinaux() {
    final List<BoutonPourConversation> boutons = [];

    boutons.add(BoutonPourConversation(
      "Retour à l'accueil",
      () => _quitterVersAccueil(),
      widget.parcoursSuggere == null
          ? AppCouleurs.principale
          : AppCouleurs.gris,
      AppCouleurs.blanc,
    ));

    if (widget.parcoursSuggere != null) {
      boutons.add(BoutonPourConversation(
        'Découvrir le parcours',
        () => _lancerNouveauParcours(),
        AppCouleurs.principale,
        AppCouleurs.blanc,
      ));
    }

    return boutons;
  }

  void _quitterVersAccueil() {
    BlocProvider.of<ParcoursCubit>(widget.context).reinitialiserParcours();
    Navigator.pushNamedAndRemoveUntil(
        widget.context, '/page_accueil', (route) => false);
  }

  void _lancerNouveauParcours() {
    if (widget.parcoursSuggere == null) return;
    final bool prochainEstScenarise =
        widget.parcoursSuggere is ParcoursScenarise;
    final cubit = BlocProvider.of<ParcoursCubit>(widget.context);

    cubit.reinitialiserParcours();
    cubit.lancerParcours(widget.parcoursSuggere!.idUnique,
        getIt<PublicationCubit>().musee!, prochainEstScenarise);

    Navigator.pushNamedAndRemoveUntil(
        widget.context, '/page_oeuvre_conversation', (route) => false);
  }

  @override
  Widget build(final BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Container(
      padding: EdgeInsets.only(top: AppEspacements.moyenGrand),
      child: Conversation(
        conversationCubit: conversation,
        scrollable: true,
      ),
    );
  }
}
