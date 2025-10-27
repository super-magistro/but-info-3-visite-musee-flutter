import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';

class BarreBoutons extends StatelessWidget {
  final List<Widget> listeBoutons;

  const BarreBoutons({
    required this.listeBoutons,
    super.key,
  });

  @override
  Widget build(final BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppEspacements.normal,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: listeBoutons,
        ),
      );
}
