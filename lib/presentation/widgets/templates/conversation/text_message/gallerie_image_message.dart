import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/molecules/liste_image_horizontale.dart';
import 'package:visite_musee/presentation/widgets/molecules/petite_grille_image.dart';
import 'package:visite_musee/presentation/widgets/templates/conversation/interfaces/conversation_element_widget.dart';

// ignore: must_be_immutable
class _GallerieImageMessage extends StatefulWidget {
  const _GallerieImageMessage({
    required this.images,
  });

  final List<String> images;

  @override
  State<_GallerieImageMessage> createState() => _GallerieImageMessageState();
}

class _GallerieImageMessageState extends State<_GallerieImageMessage> {
  bool affichageComplet = false;

  @override
  void initState() {
    super.initState();
    if (widget.images.length < 4) {
      affichageComplet = true;
    }
  }

  @override
  Widget build(final BuildContext context) => Row(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: () async {
                if (widget.images.length >= 4) {
                  setState(() {
                    affichageComplet = !affichageComplet;
                  });
                }
              },
              child: AnimatedContainer(
                duration: affichageComplet
                    ? const Duration(milliseconds: 300)
                    : Duration.zero,
                width: affichageComplet
                    ? _computeWidth(widget.images.length)
                    : 30.w,
                curve: Curves.easeIn,
                decoration: BoxDecoration(
                  color: AppCouleurs.gris,
                  borderRadius: AppDecoration.messageRadius,
                ),
                height: 30.w,
                child: Padding(
                  padding: EdgeInsets.all(AppEspacements.petit),
                  child: affichageComplet
                      ? ListeImageHorizontale(
                          images: widget.images,
                        )
                      : PetiteGrilleImage(
                          images: widget.images,
                        ),
                ),
              ),
            ),
          ),
        ],
      );
}

// ignore: must_be_immutable
class GallerieImageMessage extends ElementDeConversationWidget {
  const GallerieImageMessage({
    super.key,
    required this.images,
  });

  final List<String> images;

  @override
  Widget build(final BuildContext context) => _GallerieImageMessage(
        images: images,
      );
}

/* determine the size of the image gallery */
double _computeWidth(int count) {
  if (count >= 4) return 73.w;
  if (count == 3) return 73.w;
  if (count == 2) return 50.w;
  if (count == 1) return 30.w;
  return 73.w;
}
