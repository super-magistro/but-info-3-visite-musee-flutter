import 'package:flutter/cupertino.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/actualite.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/molecules/actualite_carte.dart';

class ActualiteCarrousel extends StatelessWidget {
  const ActualiteCarrousel({
    required this.actualites,
    super.key,
  });

  final List<Actualite> actualites;

  @override
  Widget build(final BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (actualites.isNotEmpty)
            SizedBox(
              height: Device.screenType == ScreenType.tablet ? 13.h : 11.h,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.all(0.4.w),
                itemCount: actualites.length,
                itemBuilder: (final BuildContext context, final int index) =>
                    Padding(
                  padding: EdgeInsets.only(right: 3.w),
                  child: ActualiteCarte(
                    index: index,
                    actualite: actualites[index],
                  ),
                ),
              ),
            )
          else
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Aucune actualité récente',
                style: AppPolices.petitTexte,
              ),
            ),
        ],
      );
}
