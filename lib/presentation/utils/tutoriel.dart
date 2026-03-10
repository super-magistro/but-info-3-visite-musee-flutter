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
  Widget build(BuildContext context) {
    final currentTarget = targetList[currentIndex];
    final key = currentTarget.key;

    final etape = currentTarget.value;
    final titre = etape.titre;
    final text = etape.description;

    final renderBox = key.currentContext?.findRenderObject() as RenderBox?;
    final screenHeight = MediaQuery.of(context).size.height;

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
                    constraints: BoxConstraints(maxHeight: screenHeight * 0.7),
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
    final double paddingFromHole = isTablet ? 36.0 : 22.0;

    // --- CALCUL DE LA HAUTEUR MAXIMALE DISPONIBLE ---
    // On laisse une marge de sécurité de 40px pour ne pas coller aux bords de l'écran
    final double maxHeight = isTopHalf
        ? (screenHeight - rect.bottom - paddingFromHole - 40)
        : (rect.top - paddingFromHole - 40);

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
              top: isTopHalf ? rect.bottom + paddingFromHole : null,
              bottom: isTopHalf
                  ? null
                  : (screenHeight - rect.top) + paddingFromHole,
              left: 20,
              right: 20,
              child: ConstrainedBox(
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
