import 'package:flutter/cupertino.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';

class BoutonActionConversation extends StatelessWidget {
  const BoutonActionConversation(
      {required this.texte,
        required this.onTap,
        required this.messageFontSize,
        Key? key,
      this.icon,})
      : super(key: key);
  final String texte;
  final VoidCallback onTap;
  final Image? icon;
  final double messageFontSize;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppCouleurs.principale,
          borderRadius: AppDecoration.normalRadius,
        ),
        child: Padding(
          padding: EdgeInsets.all(1.5.w),
          child: Row(
            children: [
              Texte(contenu: texte, taille: AppPolices.petitTexte.copyWith(fontSize: messageFontSize),),
              if (icon == null) Container() else icon!
            ],
          ),
        ),
      ),
    );
  }
}
//bouton appelé nulle part