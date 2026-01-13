import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';

class TextFormatter {
  static final double _messageFontSizeColor =
      Device.screenType == ScreenType.tablet ? 3.w : 4.w;

  static RichText formatterTexte(final String texte, final Color textcouleur) {
    List<InlineSpan> children = [];

    // Logo QR code
    if (texte.contains('_')) {
      final List<String> parts = texte.split('_');
      children.add(_formatMarkdown(parts[0], textcouleur));

      children.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Container(
          width: 5.w,
          height: 5.w,
          margin: EdgeInsets.symmetric(horizontal: 1.w),
          decoration: BoxDecoration(
            color: AppCouleurs.principale,
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: EdgeInsets.all(1.w),
            child: const Image(
              image: AssetImage('assets/icons/icon_scan.png'),
              color: AppCouleurs.blanc,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ));

      if (parts.length > 1) {
        children.add(_formatMarkdown(parts[1], textcouleur));
      }
    } else if (texte.contains('*:%')) {
      // Logo carte
      final List<String> parts = texte.split('*:%');
      children.add(_formatMarkdown(parts[0], textcouleur));

      children.add(WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 1.w),
          child: Icon(Icons.map, size: 5.w, color: AppCouleurs.blanc),
        ),
      ));

      if (parts.length > 1) {
        children.add(_formatMarkdown(parts[1], textcouleur));
      }
    } else {
      // Aucun symbole à remplacer
      children.add(_formatMarkdown(texte, textcouleur));
    }

    return RichText(
      text: TextSpan(children: children),
    );
  }

  // **
  static TextSpan _formatMarkdown(
    final String texte,
    final Color couleurtexte,
  ) {
    if (texte.contains('**')) {
      final List<String> piecesOfText = texte.split('**');
      final List<TextSpan> texteSpans = <TextSpan>[];
      for (int i = 0; i < piecesOfText.length; i++) {
        if (i.isOdd) {
          texteSpans.add(
            TextSpan(
              text: piecesOfText[i],
              style: AppPolices.petitTexte.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: _messageFontSizeColor,
                decorationThickness: 2,
                color: AppCouleurs.principale,
              ),
            ),
          );
        } else {
          texteSpans.add(
            TextSpan(
              text: piecesOfText[i],
              style: AppPolices.petitTexte.copyWith(color: couleurtexte),
            ),
          );
        }
      }
      return TextSpan(children: texteSpans);
    }
    return TextSpan(
      text: texte,
      style: AppPolices.petitTexte.copyWith(color: couleurtexte),
    );
  }

  static String removeDiacritics(final String texte) {
    const String withDia =
        'ÀÁÂÃÄÅàáâãäåÒÓÔÕÕÖØòóôõöøÈÉÊËèéêëðÇçÐÌÍÎÏìíîïÙÚÛÜùúûüÑñŠšŸÿýŽž';
    const String withoutDia =
        'AAAAAAaaaaaaOOOOOOOooooooEEEEeeeeeCcDIIIIiiiiUUUUuuuuNnSsYyyZz';

    String newTexte = texte;

    for (int i = 0; i < withDia.length; i++) {
      newTexte = newTexte.replaceAll(withDia[i], withoutDia[i]);
    }

    return newTexte;
  }
}
