import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppCouleurs {
  static const Color noir = Color(0xFF1C1C1C);

  static const Color noirFonce = Color(0xFF000000);

  static const Color gris = Color(0xFF424242);

  static Color menu = const Color(0xFF292929);

  static Color actuCarrousel = const Color(0xFF323232);

  static Color? grisTresClair = const Color(0xFFD3D3D3);
  static Color get principale {
    final couleur = dotenv.env['COULEUR_MUSEE'];

    if (couleur == null || couleur.length < 7) {
      return const Color(0xFF5EAFFF); // fallback color
    }

    return Color(int.parse('0xFF${couleur.substring(1)}'));
  }

  static const Color blanc = Colors.white;

  static const Color blancFonce = Color(0xFFD2D2D2);

  static const Color bleu = Color(0xFF5EAFFF);
}
