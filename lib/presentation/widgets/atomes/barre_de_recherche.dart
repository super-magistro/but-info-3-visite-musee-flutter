import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/utils/text_formatter.dart';

class BarreDeRecherche extends StatefulWidget {
  const BarreDeRecherche({
    required this.collection,
    required this.onSearch,
    super.key,
  });

  final List<String> collection;
  final Function(List<String>) onSearch;

  @override
  State<BarreDeRecherche> createState() => _BarreDeRechercheState();
}

class _BarreDeRechercheState extends State<BarreDeRecherche> {
  final TextEditingController _tec = TextEditingController();

  @override
  void dispose() {
    _tec.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) => Stack(
        children: <Widget>[
          SizedBox(
            width: 90.w,
            height: 6.h,
            child: TextField(
              onChanged: rechercherOeuvre,
              onSubmitted: (final String value) {
                rechercherOeuvre(value);
                FocusScope.of(context).unfocus();
              },
              controller: _tec,
              keyboardType: TextInputType.text,
              cursorColor: AppCouleurs.blanc,
              decoration: InputDecoration(
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: AppCouleurs.blanc.withOpacity(0.7),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                hintStyle: AppPolices.petitTexte
                    .copyWith(color: AppCouleurs.blanc.withOpacity(0.7)),
                hintText: 'Rechercher une œuvre ...',
                hintMaxLines: 1,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 20,
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            child: IconButton(
              onPressed: () {
                final String recherche = _tec.text;
                rechercherOeuvre(recherche);
                // Ferme le clavier
                FocusScope.of(context).unfocus();
              },
              icon: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Image(
                  image: const AssetImage('assets/icons/icon_search.png'),
                  color: AppCouleurs.blanc.withOpacity(0.7),
                  width: Device.screenType == ScreenType.tablet ? 4.w : 6.w,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
          ),
        ],
      );

  void rechercherOeuvre(final String recherche) {
    recherche.toLowerCase();
    if (recherche.isNotEmpty) {
      final List<String> resultats = widget.collection
          .where(
            (final String element) => TextFormatter.removeDiacritics(
              element.toLowerCase(),
            ).contains(
              TextFormatter.removeDiacritics(recherche.toLowerCase()),
            ),
          )
          .toList();
      widget.onSearch(resultats);
    } else {
      widget.onSearch(widget.collection);
    }
  }
}
