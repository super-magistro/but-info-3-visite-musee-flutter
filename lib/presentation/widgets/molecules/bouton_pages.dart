import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class BoutonPages extends StatelessWidget {

  const BoutonPages({
    required this.icone,
    required this.chemin,
    required this.couleurIcone,
    required this.taille,
    Key? key,
  }) : super(key: key);
  final IconData icone;
  final String chemin;
  final Color couleurIcone;
  final double taille;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      child: Icon(
        icone,
        size: taille.sp,
        color: couleurIcone,
      ),
      onTap: () {
        Navigator.pushNamedAndRemoveUntil(
          context,
          chemin,
          (route) => false,
        );
      },
    );
  }
}
