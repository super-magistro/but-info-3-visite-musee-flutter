import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/oeuvre_parcours.dart';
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
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_reponses.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_indice_message.dart';
import 'dart:convert';


// Assurez-vous d'importer votre widget de grille
import 'package:visite_musee/presentation/widgets/organismes/Responses_list.dart';


class FinParcoursConversation extends StatefulWidget {
  const FinParcoursConversation({
    required this.nomParcours,
    required this.parcoursSuggere,
    required this.context,
    this.onResultatEnigme, // Nouveau callback
    super.key,
  });

  final String nomParcours;
  final Parcours? parcoursSuggere;
  final BuildContext context;
  final Function(bool aGagne)? onResultatEnigme;

  Future<void> changerDeParcours(final BuildContext context) async {
    if (getIt<PublicationCubit>().musee != null) {
      BlocProvider.of<ParcoursCubit>(context).reinitialiserParcours();
      BlocProvider.of<ParcoursCubit>(context).lancerParcours(
        parcoursSuggere!.id,
        getIt<PublicationCubit>().musee!,
        true
      );
    }
    await Navigator.pushNamedAndRemoveUntil(
      context,
      '/page_oeuvre_conversation',
          (final Route<dynamic> route) => false,
    );
  }

  List<BoutonPourConversation> boutonPourConversation({
    final Parcours? parcoursSuggere,
  }) {
    final List<BoutonPourConversation> res = <BoutonPourConversation>[];
    if (parcoursSuggere != null) {
      final BoutonPourConversation boutonDecouvrir = BoutonPourConversation(
        'Découvrir le parcours',
            () async {
          await changerDeParcours(context);
        },
        AppCouleurs.principale,
        AppCouleurs.blanc,
      );
      final BoutonPourConversation boutonAccueil = BoutonPourConversation(
        "Retour à l'accueil",
            () async {
          BlocProvider.of<ParcoursCubit>(context).reinitialiserParcours();
          await Navigator.pushNamedAndRemoveUntil(
            context,
            '/page_accueil',
                (final Route<dynamic> route) => false,
          );
        },
        AppCouleurs.gris,
        AppCouleurs.blanc,
      );
      res
        ..add(boutonAccueil)
        ..add(boutonDecouvrir);
    } else {
      final BoutonPourConversation boutonAccueilRose = BoutonPourConversation(
        "Retour à l'accueil",
            () async {
          BlocProvider.of<ParcoursCubit>(context).reinitialiserParcours();
          await Navigator.pushNamedAndRemoveUntil(
            context,
            '/page_accueil',
                (final Route<dynamic> route) => false,
          );
        },
        AppCouleurs.principale,
        AppCouleurs.blanc,
      );
      res.add(boutonAccueilRose);
    }
    return res;
  }

  @override
  State<FinParcoursConversation> createState() =>
      _FinParcoursConversationState();
}

class _FinParcoursConversationState extends State<FinParcoursConversation> {
  late ConversationCubit conversation;
  Map<String, dynamic>? _config; // Contiendra le JSON

  String? _selectedSuspectId;
  Set<String> _eliminatedSuspectsIds = {};
  bool _quizResolu = false;
  int _errorCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadConfiguration();
  }

  // Charger le JSON
  Future<void> _loadConfiguration() async {
    print("Chargement du JSON");
    final String response = await DefaultAssetBundle.of(context).loadString('assets/data/parcours-scenarises/parcours_dialogues.json');
    print("Finito");
    final data = await json.decode(response);

    setState(() {
      _config = data;
      _isLoading = false;
      _initialiserConversation();
    });
  }

  void _initialiserConversation() {
    final List<ElementDeConversation> elements = [];

    // On récupère la section spécifique du JSON
    final enigmeData = _config!['enigme_finale']; // AJOUT DE CETTE LIGNE

    // Utiliser enigmeData au lieu de _config
    for (var msg in enigmeData['introMessages']) {
      elements.add(ConversationElementTexteMessage(
        msg.replaceAll("{nomParcours}", widget.nomParcours),
        temporisation: 500,
      ));
    }

    elements.add(_buildQuizElement());

    conversation = ConversationCubit(
      theme: ConversationTheme.SOMBRE,
      elementsAAfficher: elements,
      avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',
    );
  }

  Color hexToColor(String code) {
    return Color(int.parse(code.substring(1, 7), radix: 16) + 0xFF000000);
  }

  ConversationElementResponsesList _buildQuizElement() {
    // Accès sécurisé à la section enigme_finale
    final enigmeData = _config!['enigme_finale'];

    final List<Map<String, dynamic>> suspects =
    List<Map<String, dynamic>>.from(enigmeData['suspects']).map((s) {
      return {
        'id': s['id'],
        'name': s['name'],
        'imagePath': s['imagePath'],
        // Conversion de la chaîne hexadécimale en objet Color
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
    if (_quizResolu) return;

    setState(() {
      // 1. Victoire
      if (suspectId == _config!['enigme_finale']['correctSuspectId']) {
        _quizResolu = true;
        _selectedSuspectId = suspectId;
        _ajouterSequenceFinale(isVictory: true);
      }
      // 2. Erreur
      else if (!_eliminatedSuspectsIds.contains(suspectId)) {
        _eliminatedSuspectsIds.add(suspectId);
        _errorCount++;

        if (_errorCount < _config!['enigme_finale']['maxErrors']) {
          _afficherIndice();
        } else {
          _quizResolu = true;
          _ajouterSequenceFinale(isVictory: false);
        }
      }
    });
  }

  void _afficherIndice() {
    conversation.supprimerDernierMessage();

    final indiceData = _config!['enigme_finale']['indices'][_errorCount - 1];

    conversation.ajouterElements([
      ConversationElementTexteMessage(indiceData['texte']),
      ConversationElementIndiceImageMessage(
        indiceData['image'],
        imageDeBase: indiceData['image'],
        auteur: "Wilson",
        legende: "Indice n°$_errorCount",
      ),
      _buildQuizElement() // On remet la grille
    ]);
  }

  void _ajouterSequenceFinale({required bool isVictory}) {
    final List<ElementDeConversation> elements = [];
    final String key = isVictory ? 'victoryMessages' : 'defeatMessages';

    // Accès via 'enigme_finale'
    for (var msg in _config!['enigme_finale'][key]) {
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
          'Voici quelques œuvres que tu pourrais y découvrir :',
        ),
        ConversationElementGallerie(
          widget.parcoursSuggere!.oeuvres
              .map(
                (final OeuvreParcours oeuvreParcours) =>
            oeuvreParcours.oeuvre!.imagePrincipale.nom,
          )
              .toList(),
        ),
      ]);
    }

    elements
      ..add(
        ConversationElementMultiBouton(
          estUnELementBloquant: false,
          widget.boutonPourConversation(
            parcoursSuggere: widget.parcoursSuggere,
          ),
        ),
      )
      ..add(ConversationElementEspacement(hauteur: 20.sp));
  }


  @override
  Widget build(final BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Container(
      padding: EdgeInsets.only(top: AppEspacements.moyenGrand),
      child: Conversation(
        conversationCubit: conversation,
        scrollable: true,
      ),
    );
  }
}