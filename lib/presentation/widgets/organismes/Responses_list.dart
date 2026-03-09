import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';
import 'package:visite_musee/presentation/widgets/atomes/response_image.dart';

class ResponsesList extends ElementDeConversationWidget {
  final List<Map<String, dynamic>> suspectsData;
  final Function(String id) onSuspectSelected;
  final String? selectedSuspectId;
  final Set<String> eliminatedSuspectsIds;

  ResponsesList({
    super.key, // Garder super.key pour les bonnes pratiques
    required this.suspectsData,
    required this.onSuspectSelected,
    this.selectedSuspectId,
    required this.eliminatedSuspectsIds,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: suspectsData.map((suspect) {
        final String suspectId = suspect['id'];
        final bool isSelected = suspectId == selectedSuspectId;

        // NOUVEAU : Détermine si le suspect est éliminé
        final bool isEliminated = eliminatedSuspectsIds.contains(suspectId);

        Widget suspectWidget = Opacity(
          opacity: isSelected || !isEliminated ? 1.0 : 0.5,
          child: Response(
            imageUrl: suspect['imagePath'],
            borderColor: isEliminated ? Colors.grey : suspect['borderColor'],
            size: 120.0,
          ),
        );

        // Application du filtre de gris
        if (isEliminated) {
          suspectWidget = ColorFiltered(
            colorFilter: const ColorFilter.matrix(<double>[
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0, 0, 0, 1, 0,
            ]),
            child: suspectWidget,
          );
        }

        return GestureDetector(
          onTap: isEliminated ? null : () => onSuspectSelected(suspectId),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            transform: Matrix4.identity()
              ..scale(isSelected ? 1.05 : 1.0),
            transformAlignment: Alignment.center,
            child: suspectWidget,
          ),
        );
      }).toList(),
    );
  }
}