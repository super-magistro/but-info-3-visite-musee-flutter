import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visite_musee/domain/models/cadre_storage_service.dart';

void main() {
  setUp(() {
    // Initialise des SharedPreferences vides pour les tests par défaut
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

    test('Doit accumuler plusieurs cadres différents sans en perdre', () async {
      // Un utilisateur très actif fait 3 parcours
      await CadreStorageService.ajouterCadreDebloque('cadre_A.png');
      await CadreStorageService.ajouterCadreDebloque('cadre_B.png');
      await CadreStorageService.ajouterCadreDebloque('cadre_C.png');

      final cadres = await CadreStorageService.getTousLesCadresDebloques();

      // On vérifie qu'on a bien les 3 et qu'ils sont tous là (utilisation de containsAll)
      expect(cadres.length, 3);
      expect(cadres, containsAll(['cadre_A.png', 'cadre_B.png', 'cadre_C.png']));
    });

    test('Doit conserver les anciennes donnees et ajouter les nouvelles a la suite', () async {
      // On écrase le setUp initial pour simuler un ancien joueur
      // Il avait déjà gagné le parcours de la préhistoire l'année dernière
      SharedPreferences.setMockInitialValues({
        'mes_cadres_debloques': ['assets/cadres/prehistoire.png']
      });

      // Il revient au musée aujourd'hui et gagne Zarafa
      await CadreStorageService.ajouterCadreDebloque('assets/cadres/zarafa.png');

      final cadres = await CadreStorageService.getTousLesCadresDebloques();

      // On vérifie que le service n'a pas écrasé l'ancienne donnée
      expect(cadres.length, 2);
      expect(cadres[0], 'assets/cadres/prehistoire.png'); // L'ancien est toujours là
      expect(cadres[1], 'assets/cadres/zarafa.png');      // Le nouveau a bien été ajouté
    });
  });
}