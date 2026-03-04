import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visite_musee/domain/models/cadre_storage_service.dart';

void main() {
  setUp(() {
    // Initialise des SharedPreferences vides pour les tests
    SharedPreferences.setMockInitialValues({});
  });

  group('CadreStorageService Tests', () {

    test('Doit retourner une liste vide au premier lancement', () async {
      final cadres = await CadreStorageService.getTousLesCadresDebloques();
      expect(cadres, isEmpty);
    });

    test('Doit ajouter un nouveau cadre correctement', () async {
      const String fakeCadre = 'assets/cadres/test_cadre.png';

      await CadreStorageService.ajouterCadreDebloque(fakeCadre);
      final cadres = await CadreStorageService.getTousLesCadresDebloques();

      expect(cadres.length, 1);
      expect(cadres.first, fakeCadre);
    });

    test('Ne doit pas ajouter de doublons', () async {
      const String fakeCadre = 'assets/cadres/zarafa_win.png';

      // On l'ajoute deux fois (ex: l'utilisateur a refait le parcours)
      await CadreStorageService.ajouterCadreDebloque(fakeCadre);
      await CadreStorageService.ajouterCadreDebloque(fakeCadre);

      final cadres = await CadreStorageService.getTousLesCadresDebloques();

      // La liste ne doit toujours contenir qu'un seul élément
      expect(cadres.length, 1);
    });
  });
}