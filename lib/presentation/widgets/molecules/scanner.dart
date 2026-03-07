import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:visite_musee/presentation/cubit/bool_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_cubit.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/styles/espacements.dart';
import 'package:visite_musee/presentation/styles/polices.dart';
import 'package:visite_musee/presentation/widgets/atomes/texte.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_action_conversation.dart';
import 'package:visite_musee/presentation/widgets/molecules/bouton_retour.dart';
import 'package:visite_musee/utils/scanner_service.dart';

class Scanner extends StatelessWidget {
  Scanner({
    super.key,
  });

  final ScannerService _scannerService = ScannerService();

  @override
  Widget build(final BuildContext context) {
    final BoolCubit popupMenuSkipVisible = BoolCubit(false);

    return BlocProvider<BoolCubit>(
      create: (final BuildContext context) => popupMenuSkipVisible,
      child: BlocBuilder<ParcoursCubit, ParcoursState>(
        builder:
            (final BuildContext context, final ParcoursState parcoursState) {
          return GestureDetector(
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
                            padding:
                                EdgeInsets.only(left: AppEspacements.normal),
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
                            contenu: 'Scanne le QR Code',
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
                          if (parcoursState.parcours?.idUnique != null)
                            SizedBox(
                              width: 100.w,
                              height: 3.h,
                            ),
                            BoutonActionConversation(
                              texte: "Impossible de scanner",
                              onTap: () => {
                                Navigator.pushNamed(
                                  context,
                                  '/page_info_oeuvre_dans_parcours',
                                ),
                              },
                              messageFontSize:
                              Device.screenType == ScreenType.tablet
                                  ? 3.w
                                  : 4.w,
                            )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
