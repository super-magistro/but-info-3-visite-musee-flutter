import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:visite_musee/domain/models/photo_service.dart';
import 'package:path/path.dart' as path;

// 🛠️ 1. On crée un "Faux Téléphone" pour simuler le dossier de l'application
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

  // S'exécute AVANT chaque test
  setUp(() async {
    // On crée un vrai dossier temporaire sur ton ordinateur
    testDir = await Directory.systemTemp.createTemp('test_musee');

    // On force Flutter à utiliser ce dossier quand PhotoService demandera le dossier de l'appli
    PathProviderPlatform.instance = FakePathProviderPlatform(testDir.path);

    // On crée une fausse photo (un fichier texte déguisé en .jpg)
    dummyOriginalFile = File(path.join(testDir.path, 'original.jpg'));
    await dummyOriginalFile.writeAsString('Ceci est une fausse image');
  });

  // S'exécute APRÈS chaque test
  tearDown(() async {
    // On nettoie le dossier pour ne pas polluer ton PC
    if (testDir.existsSync()) {
      testDir.deleteSync(recursive: true);
    }
  });

  group('PhotoService Tests', () {

    test('Doit générer le bon nom de fichier et sauvegarder sans cadre (Copie rapide)', () async {
      // Action : On teste la sauvegarde SANS cadre
      final savedPath = await PhotoService.processAndSave(
        originalFile: dummyOriginalFile,
        nomParcours: 'Enquête Zarafa !', // On met des espaces et accents pour tester le nettoyage (RegExp)
        nomMusee: 'Museum La Rochelle',
        frameAssetPath: null,
      );

      final savedFile = File(savedPath);

      // Vérification 1 : Le fichier a bien été créé
      expect(savedFile.existsSync(), isTrue);

      // Vérification 2 : Le système de nettoyage des noms de dossiers fonctionne (espaces/accents remplacés par des _)
      expect(savedPath.contains('Enqu_te_Zarafa__-Museum_La_Rochelle'), isTrue);

      // Vérification 3 : L'extension est bien du .jpg
      expect(savedPath.endsWith('.jpg'), isTrue);

      // Vérification 4 : Le contenu a bien été copié à l'identique
      expect(await savedFile.readAsString(), 'Ceci est une fausse image');
    });

  });
}
