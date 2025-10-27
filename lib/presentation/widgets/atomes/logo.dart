import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';



class Logo extends StatelessWidget {

  const Logo({
    required this.lienLogo,
    required this.largeur,
    Key? key,
    this.alignement = Alignment.center,
  }) : super(key: key);
  final String lienLogo;
  final double largeur;
  final Alignment alignement;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppEspacements.tresPetit),
      child: Image(
        image: AssetImage(
          'assets/identite_musee/musee-logo.png'),
        key: const Key('logo_demarrage'),
        width: largeur,
      ),
    );
  }
}
