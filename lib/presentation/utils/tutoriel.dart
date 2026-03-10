import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/widgets/atomes/bouton.dart';
import 'package:visite_musee/presentation/widgets/atomes/icone.dart';
import 'package:visite_musee/utils/text_formatter.dart';

import '../styles/polices.dart';

class Tutoriel {
  static void show({
    required BuildContext context,
    required Map<GlobalKey, TutorielEtape> targets,
    VoidCallback? onFinish,
  }) {
    if (targets.isEmpty) return;

    final OverlayState overlayState = Overlay.of(context);
    OverlayEntry? overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => _TutorielOverlayWidget(
        targets: targets,
        onClose: () {
          overlayEntry?.remove();
          if (onFinish != null) onFinish();
        },
      ),
    );

    overlayState.insert(overlayEntry);
  }
}

class _TutorielOverlayWidget extends StatefulWidget {
  final Map<GlobalKey, TutorielEtape> targets;
  final VoidCallback onClose;

  const _TutorielOverlayWidget({
    required this.targets,
    required this.onClose,
  });

  @override
  State<_TutorielOverlayWidget> createState() => _TutorielOverlayWidgetState();
}

class _TutorielOverlayWidgetState extends State<_TutorielOverlayWidget>
    with SingleTickerProviderStateMixin {
  int currentIndex = 0;

  List<MapEntry<GlobalKey, TutorielEtape>> get targetList =>
      widget.targets.entries.toList();

  late AnimationController _animationController;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (targetList.isNotEmpty) {
        targetList[currentIndex].value.onStepReached?.call();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _nextTarget() async {
    if (currentIndex < targetList.length - 1) {
      setState(() {
        currentIndex++;
      });
      targetList[currentIndex].value.onStepReached?.call();
    } else {
      await _animationController.reverse();
      widget.onClose();
    }
  }

  Future<void> _skip() async {
    await _animationController.reverse();
    widget.onClose();
  }

  @override
  @override
  Widget build(BuildContext context) {
    final currentTarget = targetList[currentIndex];
    final key = currentTarget.key;

    final etape = currentTarget.value;
    final titre = etape.titre;
    final text = etape.description;

    final renderBox = key.currentContext?.findRenderObject() as RenderBox?;
    final screenHeight = MediaQuery.of(context).size.height;

    // --- CAS OÙ L'ÉLÉMENT N'EST PAS TROUVÉ ---
    if (renderBox == null) {
      return FadeTransition(
        opacity: _opacityAnimation,
        child: Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              Container(color: Colors.black.withOpacity(0.85)),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: screenHeight * 0.8),
                    // 80% de l'écran max
                    child: _TutorielTooltip(
                      titre: titre,
                      text: text,
                      currentIndex: currentIndex,
                      totalSteps: targetList.length,
                      onNext: _nextTarget,
                      onSkip: _skip,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final size = renderBox.size;
    final position = renderBox.localToGlobal(Offset.zero);
    const double paddingHole = 8.0;

    final rect = Rect.fromLTWH(
      position.dx - paddingHole,
      position.dy - paddingHole,
      size.width + paddingHole * 2,
      size.height + paddingHole * 2,
    );

    final isTopHalf = position.dy < screenHeight * 0.45;
    final isTablet = Device.screenType == ScreenType.tablet;

    // On garde un petit padding visuel de base pour quand ça rentre bien
    final double paddingFromHole = isTablet ? 36.0 : 22.0;

    // Marge de sécurité avec les bords de l'écran (haut et bas)
    const double safetyMargin = 40.0;

    // --- NOUVEAU CALCUL ---
    // Au lieu de limiter la bulle pour qu'elle ne touche pas le trou,
    // on fixe sa position de départ (top ou bottom) près du trou,
    // mais on lui permet de grandir jusqu'à couvrir une grande partie de l'écran si nécessaire.

    // Si on est en haut (isTopHalf = true), on attache le HAUT de la bulle sous le trou.
    // La hauteur maximale sera l'espace entre le dessous du trou et le bas de l'écran.
    // MAIS, si le trou est très bas et qu'on manque de place, on limite simplement à la taille de l'écran.

    double maxHeight = screenHeight - (safetyMargin * 2);

    // On utilise un `Align` dans l'`AnimatedPositioned` pour gérer le débordement.
    double? topPosition;
    double? bottomPosition;

    if (isTopHalf) {
      // Le trou est en haut, on met la bulle en dessous.
      // Au lieu de la forcer à rester sous le trou si elle est trop grande,
      // on la positionne en se basant sur le bas de l'écran.
      topPosition = rect.bottom + paddingFromHole;

      // Si l'espace restant sous le trou est trop petit (< 30% de l'écran),
      // on détache le 'top' et on attache la bulle au bas de l'écran pour qu'elle puisse remonter sur le trou.
      if ((screenHeight - topPosition) < screenHeight * 0.3) {
        topPosition = null;
        bottomPosition = safetyMargin; // On l'attache en bas
      }
    } else {
      // Le trou est en bas, on met la bulle au-dessus.
      bottomPosition = (screenHeight - rect.top) + paddingFromHole;

      // Même logique : si l'espace restant au-dessus du trou est trop petit,
      // on l'attache en haut pour qu'elle puisse descendre sur le trou.
      if ((screenHeight - bottomPosition) < screenHeight * 0.3) {
        bottomPosition = null;
        topPosition = safetyMargin; // On l'attache en haut
      }
    }

    return FadeTransition(
      opacity: _opacityAnimation,
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            CustomPaint(
              size: Size.infinite,
              painter: _HolePainter(rect: rect),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              // Utilisation des positions calculées intelligemment
              top: topPosition,
              bottom: bottomPosition,
              left: 20,
              right: 20,
              child: ConstrainedBox(
                // La bulle a le droit de prendre jusqu'à l'écran entier (moins les marges)
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: _TutorielTooltip(
                  titre: titre,
                  text: text,
                  currentIndex: currentIndex,
                  totalSteps: targetList.length,
                  onNext: _nextTarget,
                  onSkip: _skip,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HolePainter extends CustomPainter {
  final Rect rect;

  _HolePainter({required this.rect});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.75)
      ..style = PaintingStyle.fill;

    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(Offset.zero & size, paint);

    final holePaint = Paint()..blendMode = BlendMode.clear;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(16)),
      holePaint,
    );

    final borderPaint = Paint()
      ..color = AppCouleurs.principale
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(16)),
      borderPaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HolePainter oldDelegate) {
    return oldDelegate.rect != rect;
  }
}

class _TutorielTooltip extends StatelessWidget {
  final String titre;
  final String text;
  final int currentIndex;
  final int totalSteps;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  const _TutorielTooltip({
    required this.titre,
    required this.text,
    required this.currentIndex,
    required this.totalSteps,
    required this.onNext,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final bool isTablet = Device.screenType == ScreenType.tablet;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppCouleurs.actuCarrousel,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppCouleurs.principale, width: 4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // TITRE (Toujours visible)
              Row(
                children: [
                  Expanded(
                    child: TextFormatter.formatterTexte(
                      titre,
                      AppCouleurs.blanc,
                      baseStyle: AppPolices.titre1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // CONTENU SCROLLABLE (Si la maxHeight du parent est atteinte)
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: isTablet ? 50 : 20,
                        backgroundImage: const AssetImage(
                            'assets/identite_musee/avatar.png'),
                      ),
                      SizedBox(width: AppEspacements.moyenGrand),
                      Expanded(
                        child: TextFormatter.formatterTexte(
                          text,
                          AppCouleurs.blanc,
                          baseStyle: AppPolices.paragrapheTexte,
                        ),
                      )
                    ],
                  ),
                ),
              ),

              SizedBox(
                  height: isTablet
                      ? AppEspacements.moyenGrand
                      : AppEspacements.normal),

              // PAGINATION MOBILE
              if (!isTablet && totalSteps > 1) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    totalSteps,
                    (index) => Container(
                      width: index == currentIndex ? 10 : 5,
                      height: index == currentIndex ? 10 : 5,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: index == currentIndex
                            ? AppCouleurs.principale
                            : Colors.white24,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: AppEspacements.normal),
              ],

              // BOUTONS (Toujours visibles en bas)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (totalSteps > 1 && isTablet) ...[
                    ...List.generate(
                      totalSteps,
                      (index) => Container(
                        width: index == currentIndex ? 20 : 10,
                        height: index == currentIndex ? 20 : 10,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: index == currentIndex
                              ? AppCouleurs.principale
                              : Colors.white24,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const Spacer(),
                  ],
                  Bouton(
                    onPressed: onSkip,
                    texte: "Passer",
                    largeur: isTablet ? 110 : 70,
                    couleur: AppCouleurs.gris,
                  ),
                  const SizedBox(width: 12),
                  Bouton(
                    onPressed: onNext,
                    texte:
                        currentIndex == totalSteps - 1 ? "Terminer" : "Suivant",
                    largeur: isTablet ? 140 : 75,
                  )
                ],
              ),
            ],
          ),
        ),
        // L'AMPOULE
        Positioned(
          top: -16,
          right: -16,
          child: Icone(
            assetName: 'assets/icons/icon_ampoule.png',
            radius: isTablet ? 25.sp : 28.sp,
            margin: 8.0,
          ),
        ),
      ],
    );
  }
}

class TutorielEtape {
  final String titre;
  final String description;
  final VoidCallback? onStepReached;

  const TutorielEtape({
    required this.titre,
    required this.description,
    this.onStepReached,
  });
}
