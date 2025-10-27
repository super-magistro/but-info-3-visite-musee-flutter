import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:visite_musee/domain/models/oeuvre.dart';
import 'package:visite_musee/presentation/cubit/parcours/parcours_state.dart';
import 'package:visite_musee/presentation/cubit/scanMusee/scan_cubit.dart';
import 'package:visite_musee/utils/scanner_service.dart';

import '../builders/oeuvre_builder.dart';
import 'scanner_service_test.mocks.dart';

@GenerateMocks(<Type>[ScanCubit, BarcodeCapture])
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ScannerService scannerService;
  late MockScanCubit mockScanCubit;
  late MockBarcodeCapture mockBarcodeCapture;

  setUp(() {
    scannerService = ScannerService();
    mockScanCubit = MockScanCubit();
    mockBarcodeCapture = MockBarcodeCapture();
    final GetIt getIt = GetIt.instance
      ..registerSingleton<ScanCubit>(mockScanCubit);

    when(mockBarcodeCapture.barcodes)
        .thenReturn(<Barcode>[const Barcode(rawValue: 'https://example.com/1')]);

    // Test sur l'oeuvre 1
    final Oeuvre oeuvre1 = OeuvreBuilder().build(id: '1');
    getIt.registerSingleton<Oeuvre>(oeuvre1);
  });

  tearDown(() {
    unawaited(GetIt.instance.reset());
  });

  testWidgets('QR Code avec une URL hors parcours',
      (final WidgetTester tester) async {
    // Arrange
    final List<dynamic> rawList = <dynamic>[
      <String, String>{'rawValue': 'https://example.com/1'},
    ];
    when(mockBarcodeCapture.raw).thenReturn(rawList);
    when(mockScanCubit.oeuvreTrouvee('1'))
        .thenAnswer((final Invocation _) async {});
    // Act
    await tester.pumpWidget(
      MaterialApp(
        home: Container(),
        routes: <String, WidgetBuilder>{
          '/page_info_oeuvre_hors_parcours': (final BuildContext context) =>
              const Scaffold(body: Text('Oeuvre Hors Parcours')),
        },
      ),
    );

    // Appeler le service
    await scannerService.validerScanQRCodeOeuvre(
      mockBarcodeCapture,
      const ParcoursInitial(),
      tester.element(find.byType(Container)),
    );

    // Pump pour attendre la navigation
    await tester.pumpAndSettle();

    // Vérifier que la navigation a été appelée avec le bon chemin
    expect(find.text('Oeuvre Hors Parcours'), findsOneWidget);

    // Vérifier que le mock a été appelé
    verify(mockScanCubit.oeuvreTrouvee('1')).called(1);
  });

  testWidgets('QR Code avec un JSON hors parcours',
      (final WidgetTester tester) async {
    // Arrange
    final List<dynamic> rawList = <dynamic>[
      <String, String>{'rawValue': '{"oeuvreID": "1"}'},
    ];

    when(mockBarcodeCapture.raw).thenReturn(rawList);
    when(mockScanCubit.oeuvreTrouvee('1')).thenAnswer((final _) async {});

    // Act
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (final BuildContext context) => Container(),
        ),
        routes: <String, WidgetBuilder>{
          '/page_info_oeuvre_hors_parcours': (final BuildContext context) =>
              const Scaffold(body: Text('Oeuvre Hors Parcours')),
        },
      ),
    );

    await scannerService.validerScanQRCodeOeuvre(
      mockBarcodeCapture,
      const ParcoursInitial(),
      tester.element(find.byType(Container)),
    );

    // Attendre la fin des animations et de la navigation
    await tester.pumpAndSettle();

    // Vérifier que la bonne page est affichée
    expect(find.text('Oeuvre Hors Parcours'), findsOneWidget);

    // Vérifier que le mock a été appelé
    verify(mockScanCubit.oeuvreTrouvee('1')).called(1);
  });
}
