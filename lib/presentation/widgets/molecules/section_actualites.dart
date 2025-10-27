import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/widgets/atomes/section_page_accueil.dart';

class SectionActualites extends StatelessWidget {
  const SectionActualites({
    required this.actualitesWidget,
    super.key,
  });

  final Widget actualitesWidget;

  @override
  Widget build(final BuildContext context) => Column(
        children: <Widget>[
          const SectionPageAccueil(
            texte: 'En ce moment au musée',
            iconPrimaire: 'assets/icons/icon_calendar.png',
            iconSecondaire: 'assets/icons/icon_highlight.png',
            iconSecondairePaddingbottom: 30,
          ),
          SizedBox(
            height: 2.h,
          ),
          actualitesWidget,
        ],
      );
}
