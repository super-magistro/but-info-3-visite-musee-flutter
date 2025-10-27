import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/domain/models/actualite.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/image_stockage.dart';

class PopupDetailsActu extends StatelessWidget {
  const PopupDetailsActu({required this.actualite, super.key});

  final Actualite actualite;

  @override
  Widget build(final BuildContext context) => AlertDialog(
        backgroundColor: AppCouleurs.actuCarrousel,
        shape: RoundedRectangleBorder(
          borderRadius: AppDecoration.normalRadius,
        ),
        title:
            Text(actualite.nom ?? 'Aucun nom', style: AppPolices.titre3enGras),
        content: SingleChildScrollView(
          child: Column(
            children: <Widget>[
              if (actualite.imagesNoms.isEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Aucune image disponible',
                    style: AppPolices.paragrapheTexte,
                  ),
                )
              else
                SizedBox(
                  height: 15.h,
                  width: 100.w,
                  child: SizedBox(
                    height:
                        Device.screenType == ScreenType.tablet ? 13.h : 11.h,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.all(0.4.w),
                      itemCount: actualite.imagesNoms.length,
                      itemBuilder:
                          (final BuildContext context, final int index) =>
                              Padding(
                        padding: EdgeInsets.only(right: 3.w),
                        child: actualite.imagesNoms[index] != null
                            ? GestureDetector(
                                onTap: () async {
                                  await showDialog<Widget>(
                                    context: context,
                                    builder: (final _) => Dialog(
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(5.w),
                                      ),
                                      child: Stack(
                                        children: <Widget>[
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(5.w),
                                            child: InteractiveViewer(
                                              minScale: 1,
                                              maxScale: 4,
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  image: DecorationImage(
                                                    image: ImageStockage(
                                                      actualite
                                                          .imagesNoms[index]!,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            right: 3.w,
                                            top: 3.w,
                                            child: GestureDetector(
                                              onTap: () {
                                                Navigator.of(context).pop();
                                              },
                                              child: DecoratedBox(
                                                decoration: BoxDecoration(
                                                  color: Colors.grey
                                                      .withOpacity(.5),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Padding(
                                                  padding: EdgeInsets.all(5),
                                                  child: Icon(Icons.close),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: Device.screenType == ScreenType.tablet
                                      ? 15.h
                                      : 15.h,
                                  decoration: BoxDecoration(
                                    image: DecorationImage(
                                      image: ImageStockage(
                                        actualite.imagesNoms[index]!,
                                      ),
                                      fit: BoxFit.cover,
                                      colorFilter: ColorFilter.mode(
                                        Colors.grey[500]!,
                                        BlendMode.modulate,
                                      ),
                                    ),
                                    borderRadius: AppDecoration.normalRadius,
                                  ),
                                ),
                              )
                            : Container(),
                      ),
                    ),
                  ),
                ),
              SizedBox(
                height: 2.h,
              ),
              if (Device.screenType == ScreenType.tablet)
                Row(
                  children: <Widget>[
                    Text('Du ', style: AppPolices.paragrapheTexte),
                    Text(
                      actualite.dateDebut ?? '...',
                      style: AppPolices.paragrapheTexte,
                    ),
                    Text(' au ', style: AppPolices.paragrapheTexte),
                    Text(
                      actualite.dateFin ?? '...',
                      style: AppPolices.paragrapheTexte,
                    ),
                  ],
                )
              else
                Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text('Du ', style: AppPolices.paragrapheTexte),
                        Text(
                          actualite.dateDebut ?? '...',
                          style: AppPolices.paragrapheTexte,
                        ),
                      ],
                    ),
                    Row(
                      children: <Widget>[
                        Text('au ', style: AppPolices.paragrapheTexte),
                        Text(
                          actualite.dateFin ?? '...',
                          style: AppPolices.paragrapheTexte,
                        ),
                      ],
                    ),
                  ],
                ),
              SizedBox(
                height: 2.h,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  actualite.tarif ?? 'Aucun tarif renseigné',
                  style: AppPolices.paragrapheTexte,
                ),
              ),
              SizedBox(
                height: 2.h,
              ),
              Text(
                actualite.description ?? 'Aucune description',
                style: AppPolices.paragrapheTexte,
              ),
            ],
          ),
        ),
        actions: <Widget>[
          Align(
            child: GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Container(
                width: Device.screenType == ScreenType.tablet ? 6.h : 4.h,
                height: 6.h,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(.5),
                  shape: BoxShape.circle,
                ),
                child: const Padding(
                  padding: EdgeInsets.all(5),
                  child: Icon(Icons.close),
                ),
              ),
            ),
          ),
        ],
      );
}
