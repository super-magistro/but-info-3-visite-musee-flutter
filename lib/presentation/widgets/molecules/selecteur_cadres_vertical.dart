import 'package:flutter/material.dart';

class SelecteurCadresVertical extends StatefulWidget {
  final List<String?> frames; // Contient "null" pour l'option sans cadre + les chemins des cadres
  final String? initialFrame;
  final ValueChanged<String?> onFrameSelected;

  const SelecteurCadresVertical({
    super.key,
    required this.frames,
    required this.initialFrame,
    required this.onFrameSelected,
  });

  @override
  State<SelecteurCadresVertical> createState() => _SelecteurCadresVerticalState();
}

class _SelecteurCadresVerticalState extends State<SelecteurCadresVertical> {
  late PageController _controller;

  @override
  void initState() {
    super.initState();
    // On cherche l'index du cadre de départ (0 si c'est "sans cadre")
    int initialIndex = widget.frames.indexOf(widget.initialFrame);
    if (initialIndex == -1) initialIndex = 0;

    // PageController avec viewportFraction pour réduire l'espace entre les pages si besoin
    _controller = PageController(initialPage: initialIndex, viewportFraction: 1.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Fonction utilitaire pour scroller via les flèches (optionnel mais cool si l'utilisateur clique dessus)
  void _animateToPage(int page) {
    if (page >= 0 && page < widget.frames.length) {
      _controller.animateToPage(
        page,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Hauteur totale du widget augmentée pour accueillir les flèches
    const double totalHeight = 110;
    const double frameSize = 60; // Taille de la miniature du cadre
    const double arrowSize = 24;

    return SizedBox(
      width: frameSize,
      height: totalHeight,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 1. FLÈCHE HAUT
          GestureDetector(
            onTap: () {
              final currentPage = _controller.page?.round() ?? 0;
              _animateToPage(currentPage - 1);
            },
            child: const Icon(
              Icons.keyboard_arrow_up_rounded,
              color: Colors.white70, // Couleur légèrement transparente pour pas trop distraire
              size: arrowSize,
            ),
          ),


          // 2. LA ZONE DE VISUALISATION (Cadre fixe autour du PageView)
          Container(
            width: frameSize,
            height: frameSize,
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(12),
              // NOUVEAU : Bordure fixe, fine et discrète (pas de jaune)
              border: Border.all(color: Colors.white24, width: 1.5),
            ),
            clipBehavior: Clip.hardEdge,
            child: PageView.builder(
              controller: _controller,
              scrollDirection: Axis.vertical,
              onPageChanged: (index) {
                widget.onFrameSelected(widget.frames[index]); // Notifie la caméra
              },
              itemCount: widget.frames.length,
              itemBuilder: (context, index) {
                final frame = widget.frames[index];

                if (frame == null) {
                  // Option "Sans cadre"
                  return const Center(
                    child: Icon(Icons.block, color: Colors.white70, size: 30),
                  );
                }

                // Miniature du cadre (Plus de bordure jaune ici)
                return Image.asset(
                  frame,
                  fit: BoxFit.cover,
                  // CacheWidth pour optimiser la mémoire des miniatures
                  cacheWidth: 150,
                );
              },
            ),
          ),

          // 3. FLÈCHE BAS
          GestureDetector(
            onTap: () {
              final currentPage = _controller.page?.round() ?? 0;
              _animateToPage(currentPage + 1);
            },
            child: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.white70,
              size: arrowSize,
            ),
          ),
        ],
      ),
    );
  }
}