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
  static const double _opaciteFondNoir = 0.6;

  // --- ÉTAT ---
  bool _estOuvert = false;

  @override
  void didUpdateWidget(covariant OverlayRecompense oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.estVisible && oldWidget.estVisible) {
      setState(() => _estOuvert = false);
    }
  }

  void _gererInteraction() {
    if (!_estOuvert) {
      setState(() => _estOuvert = true);
    } else {
      widget.onFermer();
    }
  }

  void _ouvrirImagePleinEcran() {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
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
            if (widget.estVisible) _buildOverlayContenu(context), // On passe le context
          ],
        );
      },
    );
  }

  Widget _buildArrierePlanFloute(double sigma) {
    return IgnorePointer(
      ignoring: widget.estVisible,
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: widget.child,
      ),
    );
  }

  Widget _buildOverlayContenu(BuildContext context) {
    // Récupération des dimensions de l'écran
    final size = MediaQuery.of(context).size;
    final double screenHeight = size.height;
    final double screenWidth = size.width;

    // Calcul dynamique de la taille de l'imageue.
    final double tailleImage = (screenWidth * 0.65).clamp(200.0, 400.0);

    return Positioned.fill(
      child: GestureDetector(
        onTap: _gererInteraction,
        behavior: HitTestBehavior.opaque,
        child: Container(
          color: Colors.black.withValues(alpha: _opaciteFondNoir),
          padding: const EdgeInsets.symmetric(horizontal: 20),

          // Ajout du Center et SingleChildScrollView pour éviter l'overflow
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTitreAvecContour(),

                  // Espacement dynamique
                  SizedBox(height: screenHeight * 0.03),

                  _buildSousTitreExplicatif(),

                  SizedBox(height: screenHeight * 0.05),

                  _buildImageCentraleAvecHalo(tailleImage), // On passe la taille calculée

                  SizedBox(height: screenHeight * 0.06),

                  _buildInstructionBasDePage(),
                ],
              ),
            ),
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
  
  Widget _buildImageCentraleAvecHalo(double tailleImage) {
    return Container(
      height: tailleImage,
      width: tailleImage,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: _opaciteFondNoir),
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