import 'package:shared_preferences/shared_preferences.dart';
import 'package:visite_musee/utils/local_storage_interface.dart';

class SharedPreferenceManager implements LocalStorageInterface {
  late final SharedPreferences prefs;

  SharedPreferenceManager({required this.prefs});

  @override
  Future<void> saveData(final String key, final String value) async {
    await prefs.setString(key, value);
  }

  @override
  String? getData(final String key) => prefs.getString(key);

  @override
  Future<void> removeData(final String key) async {
    await prefs.remove(key);
  }

  @override
  Future<void> clearData() async {
    await prefs.clear();
  }

  @override
  Future<List<String>> getAllKeys() async => prefs.getKeys().toList();

  @override
  Future<void> deleteAllExcept(final List<String?> signatures) async {
    final List<String> keys = prefs.getKeys().toList();
    for (final String key in keys) {
      if (!signatures.contains(key)) {
        await prefs.remove(key);
      }
    }
  }
}
