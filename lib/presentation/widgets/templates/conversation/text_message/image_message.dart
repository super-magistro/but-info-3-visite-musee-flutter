import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';
import 'package:visite_musee/presentation/widgets/molecules/image_plein_ecran.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';

// ignore: must_be_immutable
class ImageMessage extends ElementDeConversationWidget {
  const ImageMessage({
    required this.image,
    this.imageFocus,
    super.key,
    this.auteur,
    this.legende,
  });

  final String image;

  final String? imageFocus;

  final String? auteur;

  final String? legende;

  @override
  Widget build(final BuildContext context) {
    print("🛠️ DEBUG: Création du widget ImageMessage pour l'image: $image");
    return Row(

      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Align(
          alignment: Alignment.centerLeft,
          child: GestureDetector(
            onTap: () async {
              await showDialog<Widget>(
                context: context,
                barrierColor: AppCouleurs.noirFonce,
                builder: (final _) => ImagePleinEcran(
                  nomImage: imageFocus ?? image,
                  auteur: auteur,
                  legende: legende,
                ),
              );
            },
            child: Container(
              constraints: BoxConstraints(minWidth: 40.w, maxWidth: 40.w),
              height: 40.w,
              width: 40.w,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: ImageStockage(
                    image,
                  ),
                  fit: BoxFit.cover,
                ),
                borderRadius:
                BorderRadius.circular(AppDecoration.messageRadiusValue),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
