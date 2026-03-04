import 'package:shared_preferences/shared_preferences.dart';

class CadreStorageService {
  static const String _keyCadres = 'mes_cadres_debloques';

  static Future<void> ajouterCadreDebloque(String frameAssetPath) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> cadres = prefs.getStringList(_keyCadres) ?? [];

    if (!cadres.contains(frameAssetPath)) {
      cadres.add(frameAssetPath);
      await prefs.setStringList(_keyCadres, cadres);
    }
  }

  static Future<List<String>> getTousLesCadresDebloques() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyCadres) ?? [];
  }
}
