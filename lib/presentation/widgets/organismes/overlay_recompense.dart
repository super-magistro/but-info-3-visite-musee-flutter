import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';
import 'package:visite_musee/presentation/widgets/molecules/modale_preview_image.dart';

class OverlayRecompense extends StatefulWidget {
  final Widget child;

  final bool estVisible;

  final String cheminIndice;

  final VoidCallback onFermer;

  const OverlayRecompense({
    super.key,
    required this.child,
    required this.estVisible,
    required this.cheminIndice,
    required this.onFermer,
  });

  @override
  State<OverlayRecompense> createState() => _OverlayRecompenseState();
}

class _OverlayRecompenseState extends State<OverlayRecompense> {
  // --- CONSTANTES UI ---
  static const Duration _dureeAnimation = Duration(milliseconds: 500);
  static const double _flouMax = 10.0;
  static const double _tailleImage = 280.0;
  static const double _opaciteFondNoir = 0.6;

  // --- ÉTAT ---
  bool _estOuvert = false;

  @override
  void didUpdateWidget(covariant OverlayRecompense oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Réinitialise l'état du cadeau si l'overlay vient de se fermer
    // pour que le prochain affichage montre à nouveau le cadeau fermé.
    if (!widget.estVisible && oldWidget.estVisible) {
      setState(() => _estOuvert = false);
    }
  }

  void _gererInteraction() {
    if (!_estOuvert) {
      setState(() => _estOuvert = true); // Ouvre le cadeau
    } else {
      widget.onFermer();
    }
  }

  void _ouvrirImagePleinEcran() {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false, // Important pour la transparence
        pageBuilder: (_, __, ___) => ModalePreviewImage(
          cheminImage: 'assets/data/images/${widget.cheminIndice}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: widget.estVisible ? _flouMax : 0.0),
      duration: _dureeAnimation,
      builder: (context, sigma, child) {
        return Stack(
          children: [
            _buildArrierePlanFloute(sigma),
            if (widget.estVisible) _buildOverlayContenu(),
          ],
        );
      },
    );
  }

  /// Construit l'arrière-plan qui devient flou progressivement
  Widget _buildArrierePlanFloute(double sigma) {
    return IgnorePointer(
      ignoring: widget.estVisible,
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: widget.child,
      ),
    );
  }

  /// Construit la couche supérieure sombre et interactive
  Widget _buildOverlayContenu() {
    return Positioned.fill(
      child: GestureDetector(
        onTap: _gererInteraction,
        behavior: HitTestBehavior.opaque,
        child: Container(
          color: Colors.black.withValues(alpha: _opaciteFondNoir),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildTitreAvecContour(),
              const SizedBox(height: 24),
              _buildSousTitreExplicatif(),
              const SizedBox(height: 40),
              _buildImageCentraleAvecHalo(),
              const SizedBox(height: 50),
              _buildInstructionBasDePage(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitreAvecContour() {
    final String texte = _estOuvert ? "Indice découvert !" : "Nouvel indice !";

    return Stack(
      alignment: Alignment.center,
      children: [
        Texte(
          contenu: texte,
          taille: AppPolices.EventZarafaStroke,
          alignement: TextAlign.center,
        ),
        Texte(
          contenu: texte,
          taille: AppPolices.EventZarafa,
          alignement: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSousTitreExplicatif() {
    return Texte(
      contenu: _estOuvert
          ? "Voici l'élément qui va t'aider à avancer."
          : "Nous t'offrons ce nouvel indice pour aiguiller ton enquête !",
      taille: AppPolices.paragrapheTexte.copyWith(
        color: Colors.white,
        fontSize: 16,
        height: 1.4,
      ),
      alignement: TextAlign.center,
    );
  }

  Widget _buildImageCentraleAvecHalo() {
    return Container(
      height: _tailleImage,
      width: _tailleImage,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: _opaciteFondNoir), // Correction compatibilité
            blurRadius: 80,
            spreadRadius: 10,
          ),
        ],
      ),
      child: AnimatedSwitcher(
        duration: _dureeAnimation,
        transitionBuilder: (Widget child, Animation<double> animation) {
          return ScaleTransition(scale: animation, child: child);
        },
        child: _estOuvert
            ? GestureDetector(
          // AU CLIC SUR L'INDICE -> OUVERTURE MODALE
          onTap: _ouvrirImagePleinEcran,
          child: Image.asset(
            'assets/data/images/${widget.cheminIndice}',
            key: const ValueKey('indice'),
            fit: BoxFit.contain,
          ),
        )
            : Image.asset(
          'assets/parcours_scenarises/calque_assets/gift.gif',
          key: const ValueKey('gift'),
          fit: BoxFit.contain,
          gaplessPlayback: true,
        ),
      ),
    );
  }

  Widget _buildInstructionBasDePage() {
    return Texte(
      contenu: _estOuvert ? "Appuie pour continuer" : "Appuie pour ouvrir",
      taille: AppPolices.paragrapheTexte.copyWith(
        color: Colors.white70,
        fontStyle: FontStyle.italic,
      ),
      alignement: TextAlign.center,
    );
  }
}