import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Pour rootBundle
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // Pour dotenv
import 'package:path_provider/path_provider.dart'; // Pour getApplicationDocumentsDirectory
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
import 'package:visite_musee/presentation/widgets/templates/conversation/text_message/element_text_message.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';
import '../../../domain/models/parcours_scenarise.dart';

class FinParcoursConversation extends StatefulWidget {
  const FinParcoursConversation({
    required this.nomParcours,
    required this.parcoursSuggere,
    required this.context,
    this.aGagne = true, // Paramètre ajouté pour savoir si victoire ou défaite
    this.onResultatEnigme,
    super.key,
  });

  final String nomParcours;
  final Parcours? parcoursSuggere;
  final BuildContext context;
  final bool aGagne;
  final Function(bool aGagne)? onResultatEnigme;

  @override
  State<FinParcoursConversation> createState() => _FinParcoursConversationState();
}

class _FinParcoursConversationState extends State<FinParcoursConversation> {
  late ConversationCubit conversation;
  Map<String, dynamic>? _config;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    final parcoursState = BlocProvider.of<ParcoursCubit>(widget.context).state;
    final bool estScenarise = parcoursState.parcours?.isScenarise ?? false;

    conversation = ConversationCubit(
      theme: ConversationTheme.SOMBRE,
      elementsAAfficher: estScenarise ? [] : _initialiserElementsClassiques(),
      avatarParDefaut: getIt<PublicationCubit>().musee?.urlAvatar ?? '',
    );

    if (estScenarise) {
      _loadConfiguration();
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadConfiguration() async {
    try {
      final parcoursState = BlocProvider.of<ParcoursCubit>(widget.context).state;
      final String idParcours = parcoursState.parcours?.idUnique.toString() ?? "";

      if (idParcours.isEmpty) return;

      String jsonString = "";

      // 1. On cherche d'abord le fichier téléchargé (publication.json) en local
      try {
        final directory = await getApplicationDocumentsDirectory();
        final file = File('${directory.path}/publication.json');

        if (await file.exists()) {
          jsonString = await file.readAsString();
        }
      } catch (e) {
        debugPrint("⚠️ Impossible de lire le fichier local : $e");
      }

      // 2. Si le fichier local n'existe pas ou est vide, on prend l'asset natif
      if (jsonString.isEmpty) {
        final slug = dotenv.env["SLUG_MUSEE"] ?? "default";
        jsonString = await rootBundle.loadString('assets/data/$slug.json');
      }

      // 3. On décode le JSON en Map
      final data = json.decode(jsonString);

      Map<String, dynamic>? enigmeTrouvee;

      // 4. On cherche l'énigme dans l'arborescence (comme pour la page quiz)
      final contenuFr = data['contenu']?['Fr'];

      if (contenuFr != null) {
        // A. On cherche d'abord dans les parcours classiques
        final listParcours = contenuFr['parcours'] as List<dynamic>? ?? [];
        for (var p in listParcours) {
          if (p['id'].toString() == idParcours || p['idUnique'].toString() == idParcours) {
            enigmeTrouvee = p['questions']?['enigme_finale'];
            break;
          }
        }

        // B. Si on ne l'a pas trouvé, on cherche dans les parcours scénarisés
        if (enigmeTrouvee == null) {
          final listScenarises = contenuFr['parcoursScenarise'] as List<dynamic>? ?? [];
          for (var p in listScenarises) {
            if (p['id'].toString() == idParcours || p['idUnique'].toString() == idParcours) {
              enigmeTrouvee = p['questions']?['enigme_finale'];
              break;
            }
          }
        }
      }

      if (mounted) {
        setState(() {
          _config = enigmeTrouvee;
          _isLoading = false;

          final vraisElements = _initialiserElementsScenarises();
          conversation.ajouterElements(vraisElements);
        });
      }
    } catch (e) {
      debugPrint("Erreur lors du chargement du JSON: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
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
    // 🚨 SÉCURITÉ : Si l'énigme n'est pas trouvée, on charge les textes classiques
    // pour éviter que l'utilisateur soit bloqué sur une page vide sans boutons
    if (_config == null) {
      return _initialiserElementsClassiques();
    }

    final List<ElementDeConversation> elements = [];

    // On sélectionne directement les messages de victoire ou de défaite selon le résultat du quiz
    final String key = widget.aGagne ? 'victoryMessages' : 'defeatMessages';
    final messages = _config![key];

    if (messages != null) {
      for (var msg in messages) {
        // On remplace {nomParcours} si la balise existe dans le texte
        String texteNettoye = msg.replaceAll("{nomParcours}", widget.nomParcours);
        elements.add(ConversationElementTexteMessage(texteNettoye, temporisation: 500));
      }
    } else {
      // Message par défaut si les clés victoryMessages ou defeatMessages n'existent pas
      elements.add(ConversationElementTexteMessage("Le parcours est terminé !", temporisation: 500));
    }

    if (widget.onResultatEnigme != null) {
      widget.onResultatEnigme!(widget.aGagne);
    }

    _ajouterSuggestionEtBoutons(elements);
    return elements;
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
      return Center(child: CircularProgressIndicator(color: AppCouleurs.principale));    }

    return Container(
      padding: EdgeInsets.only(top: AppEspacements.moyenGrand),
      child: Conversation(
        conversationCubit: conversation,
        scrollable: true,
      ),
    );
  }
}