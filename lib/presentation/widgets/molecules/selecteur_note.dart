import 'package:flutter/material.dart';

class SelecteurNote extends StatelessWidget {
  final double note;
  final Function(double) onNoteChanged;

  const SelecteurNote({
    required this.note,
    required this.onNoteChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (details) => _handleTouch(context, details.localPosition),
      onPanUpdate: (details) => _handleTouch(context, details.localPosition),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (index) {
          double valeurEtoile = index + 1.0;
          IconData icon;
          if (note >= valeurEtoile) {
            icon = Icons.star;
          } else if (note >= valeurEtoile - 0.5) {
            icon = Icons.star_half;
          } else {
            icon = Icons.star_border;
          }
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.0),
            child: Icon(
              icon,
              color: Colors.white,
              size: 36,
            ),
          );
        }),
      ),
    );
  }

  void _handleTouch(BuildContext context, Offset localPosition) {
    final RenderBox box = context.findRenderObject() as RenderBox;
    final double width = box.size.width;
    final double relativeX = localPosition.dx.clamp(0.0, width);

    double rawNote = (relativeX / width) * 5;
    double roundedNote = (rawNote * 2).round() / 2;

    if (roundedNote < 0.5) roundedNote = 0.5;

    onNoteChanged(roundedNote);
  }
}
