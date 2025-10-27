import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';

class Spinner extends StatelessWidget {
  const Spinner({super.key});

  @override
  Widget build(final BuildContext context) =>
      Center(child: CircularProgressIndicator(color: AppCouleurs.principale));
}
