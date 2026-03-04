import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:visite_musee/domain/models/photo_service.dart';
import 'package:path/path.dart' as path;

class FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  final String tempPath;
  FakePathProviderPlatform(this.tempPath);

  @override
  Future<String?> getApplicationDocumentsPath() async => tempPath;
}

void main() {
  late Directory testDir;
  late File dummyOriginalFile;

  setUp(() async {
    testDir = await Directory.systemTemp.createTemp('test_musee_photos');
    PathProviderPlatform.instance = FakePathProviderPlatform(testDir.path);

    // Prépare une fausse photo valide
    dummyOriginalFile = File(path.join(testDir.path, 'original.jpg'));
    await dummyOriginalFile.writeAsString('Fake Image Data');
  });

  tearDown(() async {
    // Nettoie le PC après chaque test
    if (testDir.existsSync()) {
      testDir.deleteSync(recursive: true);
    }
  });

  group('PhotoService Tests Avancés', () {

    // TEST 1 : Le chemin nominal
    test('Doit générer le bon fichier et sauvegarder sans cadre', () async {
      final savedPath = await PhotoService.processAndSave(
        originalFile: dummyOriginalFile,
        nomParcours: 'Zarafa',
        nomMusee: 'Museum',
        frameAssetPath: null,
      );

      final savedFile = File(savedPath);
      expect(savedFile.existsSync(), isTrue);
      expect(savedPath.contains('Zarafa-Museum'), isTrue);
      expect(await savedFile.readAsString(), 'Fake Image Data');
    });

    // TEST 2 : Sécurité des noms de dossiers
    test('Doit nettoyer les caractères spéciaux dans les noms de dossiers', () async {
      final savedPath = await PhotoService.processAndSave(
        originalFile: dummyOriginalFile,
        nomParcours: "L'énigme de l'Océan 🌊!", // Espaces, apostrophes, accents, emoji
        nomMusee: "Musée d'Art & d'Histoire",
      );

      final savedFile = File(savedPath);
      expect(savedFile.existsSync(), isTrue);

      // On vérifie que la RegExp a bien remplacé les caractères interdits par des underscores "_"
      expect(savedPath.contains('Océan'), isFalse); // Les accents ont dû être virés ou transformés
      expect(savedPath.contains('🌊'), isFalse); // L'emoji a dû disparaître
      expect(savedPath.contains(' '), isFalse); // Les espaces ont dû être remplacés
    });

    // TEST 3 : Création de l'arborescence
    test('Doit créer le dossier parent s\'il n\'existe pas', () async {
      final savedPath = await PhotoService.processAndSave(
        originalFile: dummyOriginalFile,
        nomParcours: 'NouveauParcours',
        nomMusee: 'NouveauMusee',
      );

      final savedFile = File(savedPath);
      final parentDir = savedFile.parent;

      // On s'assure que le service a bien construit le dossier "NouveauParcours-NouveauMusee"
      expect(parentDir.existsSync(), isTrue);
      expect(parentDir.path.endsWith('NouveauParcours-NouveauMusee'), isTrue);
    });

    // 🚀 NOUVEAU TEST 4 : Gestion des crashs
    test('Doit lancer une exception si le fichier original n\'existe pas', () async {
      final fichierFantome = File('chemin/qui/n_existe/pas.jpg');

      // On s'attend à ce que l'appel lève une FileSystemException car il ne peut pas copier le néant
      expect(
            () async => await PhotoService.processAndSave(
          originalFile: fichierFantome,
          nomParcours: 'Test',
          nomMusee: 'Test',
        ),
        throwsA(isA<FileSystemException>()),
      );
    });

  });
}
