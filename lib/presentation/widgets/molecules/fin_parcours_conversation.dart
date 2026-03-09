import 'dart:convert';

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

import '../../../domain/models/parcours_scenarise.dart';
import '../../cubit/indice/indice_cubit.dart';
import '../../cubit/indice/indice_state.dart';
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
  Map<String, dynamic>? _config;

  String? _selectedSuspectId;
  final Set<String> _eliminatedSuspectsIds = {};
  bool _quizResolu = false;

  int _errorCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    // 1. Détermination du type de parcours
    final parcoursState = BlocProvider.of<ParcoursCubit>(widget.context).state;
    final bool estScenarise = parcoursState.parcours?.isScenarise ?? false;

    // 2. Initialisation du Cubit
    // Si scénarisé, on commence vide car on attend le JSON.
    // Si classique, on initialise tout de suite.
    conversation = ConversationCubit(
      theme: ConversationTheme.SOMBRE,
      elementsAAfficher: estScenarise ? [] : _initialiserElementsClassiques(),
      avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',
    );

    // 3. Chargement asynchrone des données si nécessaire
    if (estScenarise) {
      _loadConfiguration();
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadConfiguration() async {
    try {
      // 1. Récupérer l'ID du parcours actuel
      final parcoursState = BlocProvider.of<ParcoursCubit>(widget.context).state;
      final String? idParcours = parcoursState.parcours?.idUnique.toString();

      final String response = await DefaultAssetBundle.of(context).loadString(
          'assets/data/parcours-scenarises/parcours_dialogues.json');
      final data = await json.decode(response);

      if (mounted) {
        setState(() {
          final String enigmeKey = "enigme_finale_parcours_$idParcours";

          if (data.containsKey(enigmeKey)) {
            _config = data[enigmeKey];
          } else {
            _config = data['enigme_finale']; // Fallback
          }

          _isLoading = false;

          final vraisElements = _initialiserElementsScenarises();
          conversation.ajouterElements(vraisElements);
        });
      }
    } catch (e) {
      debugPrint("Erreur lors du chargement du JSON: $e");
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
    if (_config == null) return [];
    indiceState = context.read<IndiceCubit>().state;

    final List<ElementDeConversation> elements = [];

    // _config contient maintenant directement le contenu de "enigme_finale_parcours_X"
    final enigmeData = _config!;

    if (enigmeData['introMessages'] != null) {
      for (var msg in enigmeData['introMessages']) {
        elements.add(ConversationElementTexteMessage(
          msg.replaceAll("{nomParcours}", widget.nomParcours),
          temporisation: 500,
        ));
      }
    }

    elements.add(ConversationElementListeIndicesMessage(
      indices: indiceState.listeIndices,
      ConvFinale: true,
    ));

    elements.add(_buildQuizElement());
    return elements;
  }

  Color hexToColor(String code) {
    return Color(int.parse(code.substring(1, 7), radix: 16) + 0xFF000000);
  }

  ConversationElementResponsesList _buildQuizElement() {
    // CONFIGURATION CORRIGÉE : _config est déjà l'objet contenant 'suspects'
    final enigmeData = _config!;

    final List<Map<String, dynamic>> suspects =
    List<Map<String, dynamic>>.from(enigmeData['suspects']).map((s) {
      return {
        'id': s['id'],
        'name': s['name'],
        'imagePath': s['imagePath'],
        'borderColor': hexToColor(s['colorHex'] ?? "#FFFFFF"),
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
    if (_quizResolu || _config == null) return;

    final enigme = _config!;

    if (suspectId == enigme['correctSuspectId']) {
      // --- VICTOIRE ---
      setState(() {
        _quizResolu = true;
        _selectedSuspectId = suspectId;
      });
      conversation.supprimerDernierMessage();
      _ajouterSequenceFinale(isVictory: true);
    } else {
      // --- ERREUR ---
      if (!_eliminatedSuspectsIds.contains(suspectId)) {
        setState(() {
          _eliminatedSuspectsIds.add(suspectId);
          _errorCount++;
        });

        // On nettoie le quiz actuel avant d'afficher l'indice
        conversation.supprimerDernierMessage();

        if (_errorCount < (enigme['maxErrors'] ?? 3)) {
          _afficherIndice();
        } else {
          setState(() => _quizResolu = true);
          _ajouterSequenceFinale(isVictory: false);
        }
      }
    }
  }

  void _afficherIndice() {
    // On récupère les données de l'indice dans la liste "indices" de ton énigme
    final List<dynamic> listeIndices = _config!['indices'];
    final indiceData = listeIndices[_errorCount - 1];

    conversation.ajouterElements([
      // 1. Le texte de Wilson (ex: "Tu t'es trompé(e)... voici l'indice")
      ConversationElementTexteMessage(
        indiceData['texte'],
        temporisation: 500,
      ),
      // 2. L'image de l'indice
      ConversationElementIndiceImageMessage(
        indiceData['image'],
        imageDeBase: indiceData['image'],
        auteur: "Wilson",
        legende: "Indice n°$_errorCount",
      ),
      // 3. ON RE-GÉNÈRE LE QUIZ
      // Important : il contient maintenant les suspects éliminés grâce au setState
      _buildQuizElement()
    ]);
  }

  void _ajouterSequenceFinale({required bool isVictory}) {
    final List<ElementDeConversation> elements = [];
    final String key = isVictory ? 'victoryMessages' : 'defeatMessages';

    // CONFIGURATION CORRIGÉE
    final messages = _config![key];

    if (messages != null) {
      for (var msg in messages) {
        elements.add(ConversationElementTexteMessage(msg));
      }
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
