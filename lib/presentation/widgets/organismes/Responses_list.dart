import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/widgets/atomes/response_image.dart';

class ResponsesList extends StatelessWidget {
  final List<Map<String, dynamic>> suspectsData;
  final Function(String id) onSuspectSelected;
  final String? selectedSuspectId;
  final Set<String> eliminatedSuspectsIds;

  const ResponsesList({
    required this.suspectsData,
    required this.onSuspectSelected,
    this.selectedSuspectId,
    required this.eliminatedSuspectsIds, // NOUVEAU
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      // ... (votre configuration Wrap)
      children: suspectsData.map((suspect) {
        final String suspectId = suspect['id'];
        final bool isSelected = suspectId == selectedSuspectId;

        // NOUVEAU : Détermine si le suspect est éliminé
        final bool isEliminated = eliminatedSuspectsIds.contains(suspectId);

        Widget suspectWidget = Opacity(
          opacity: isSelected || !isEliminated ? 1.0 : 0.5, // Assombrir un peu si éliminé
          child: Response(
            imageUrl: suspect['imagePath'],
            // Utilisation d'une bordure grise si éliminé, sinon la couleur normale
            borderColor: isEliminated ? Colors.grey : suspect['borderColor'],
            size: 120.0,
          ),
        );

        // NOUVEAU : Application du filtre de gris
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
          onTap: isEliminated ? null : () => onSuspectSelected(suspectId), // Désactiver le clic si déjà éliminé
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            transform: Matrix4.identity() * (isSelected ? 1.05 : 1.0),
            transformAlignment: Alignment.center,
            child: suspectWidget, // Utilise le widget avec ou sans filtre de gris
          ),
        );
      }).toList(),
    );
  }
}