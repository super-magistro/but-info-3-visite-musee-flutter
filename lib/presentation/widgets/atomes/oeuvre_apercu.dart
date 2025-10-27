import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';

class OeuvreApercu extends StatelessWidget {

  const OeuvreApercu({
    required this.image,
    Key? key,
    this.estTablette = false,
    this.ombres = false,
  }) : super(key: key);
  final bool estTablette;
  final String image;
  final bool ombres;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: estTablette ? 56.w : 50.w,
      width: estTablette ? 56.w : 50.w,
      child: Container(
        height: estTablette ? 56.w : 80.w,
        width: estTablette ? 56.w : 80.w,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: ImageStockage(image),
            fit: BoxFit.cover,
          ),
          borderRadius: AppDecoration.normalRadius,
          boxShadow: ombres
              ? [
                  const BoxShadow(
                      color: AppCouleurs.noir,
                      blurRadius: 15,
                      spreadRadius: 10,),
                ]
              : [],
        ),
      ),
    );
  }
}
