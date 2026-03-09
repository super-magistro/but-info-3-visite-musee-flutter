import 'package:flutter/material.dart';

// Importez les interfaces
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/element_de_conversation_interface.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/vars.dart';

// Importez votre Organisme/Widget d'affichage
import 'package:visite_musee/presentation/widgets/organismes/Responses_list.dart';


/// Un élément de conversation qui affiche la grille de choix de suspects.
class ConversationElementResponsesList extends ElementDeConversation {

  // Données de la grille de réponses
  final List<Map<String, dynamic>> suspectsData;
  final String? selectedSuspectId;
  final Set<String> eliminatedSuspectsIds;

  // Callback (méthode d'interaction)
  final ValueChanged<String> onSuspectSelected;

  // Nous retirons 'const' du constructeur ici car il utilise des variables
  // d'état non-constantes (selectedSuspectId, eliminatedSuspectsIds, onSuspectSelected).
  ConversationElementResponsesList({
    required this.suspectsData,
    required this.onSuspectSelected,
    required this.selectedSuspectId,
    required this.eliminatedSuspectsIds,

    // Utilisation des propriétés de la classe mère, comme vous le faites pour le message texte
    super.estUnELementBloquant = true, // DOIT être bloquant pour le quiz
    super.temporisation = 500,         // Apparaît immédiatement
    super.avatar,
    super.peutPorterUnAvatar = false, // La grille prend toute la largeur
  });

  /// Implémentation du contrat : retourne le widget Flutter
  @override
  ElementDeConversationWidget getWidget({
    final ConversationTheme theme = ConversationTheme.SOMBRE,
  }) {
    // Retourne le widget d'affichage, en utilisant le casting pour respecter le contrat.
    return ResponsesList(
      suspectsData: suspectsData,
      selectedSuspectId: selectedSuspectId,
      eliminatedSuspectsIds: eliminatedSuspectsIds,
      onSuspectSelected: onSuspectSelected,
    ) as ElementDeConversationWidget;
  }
}