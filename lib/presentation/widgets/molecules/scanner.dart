import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/couleurs.dart';
import 'package:visite_musee/presentation/styles/decoration.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/champ_de_saisie_texte.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_retour.dart';
import 'package:visite_musee/utils/scanner_service.dart';

// ignore: must_be_immutable
class Scanner extends StatelessWidget {
  Scanner({
    super.key,
  });

  final ScannerService _scannerService = ScannerService();

  @override
  Widget build(final BuildContext context) =>
      BlocBuilder<ParcoursCubit, ParcoursState>(
        builder:
            (final BuildContext context, final ParcoursState parcoursState) =>
                GestureDetector(
          onTap: () {
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            body: SafeArea(
              child: Stack(
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.only(
                      top: 1.h,
                      bottom: 1.h,
                    ),
                    child: Column(
                      children: <Widget>[
                        Padding(
                          padding: EdgeInsets.only(left: AppEspacements.normal),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: BoutonRetour(
                              onTap: () {
                                Navigator.pop(context);
                              },
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 100.w,
                          height: 5.h,
                        ),
                        Texte(
                          contenu: "Saisis le numéro de l'œuvre : ",
                          taille: AppPolices.titre1,
                        ),
                        SizedBox(
                          width: 100.w,
                          height: 3.h,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            SizedBox(
                              width: 20.w,
                              child: ChampDeSaisieTexte(
                                controller: _scannerService.tec,
                                hintText: "n° œuvre",
                              ),
                            ),
                            SizedBox(
                              width: 10.w,
                            ),
                            GestureDetector(
                              child: Container(
                                width: Device.screenType == ScreenType.tablet
                                    ? 20.w
                                    : 28.w,
                                height: 5.h,
                                decoration: BoxDecoration(
                                  color: AppCouleurs.principale,
                                  borderRadius: AppDecoration.normalRadius,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Texte(
                                      contenu: 'Valider',
                                      taille: AppPolices.petitTexte.copyWith(
                                        fontSize: Device.screenType ==
                                                ScreenType.tablet
                                            ? 3.w
                                            : 4.w,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              onTap: () async {
                                await _scannerService.validerSaisieNumeroOeuvre(
                                  parcoursState,
                                  context,
                                );
                              },
                            ),
                          ],
                        ),
                        SizedBox(
                          width: 100.w,
                          height: 3.h,
                        ),
                        Texte(
                          contenu: 'Ou scanne le QR Code',
                          taille: AppPolices.titre1,
                        ),
                        SizedBox(
                          width: 100.w,
                          height: 2.h,
                        ),
                        SizedBox(
                          width: 95.w,
                          height: Device.screenType == ScreenType.tablet
                              ? 60.h
                              : 50.h,
                          child: MobileScanner(
                            controller: _scannerService.controller,
                            onDetect: (final BarcodeCapture barcode) async {
                              await _scannerService.validerScanQRCodeOeuvre(
                                barcode,
                                parcoursState,
                                context,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
