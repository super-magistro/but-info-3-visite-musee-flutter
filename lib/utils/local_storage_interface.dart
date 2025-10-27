abstract class LocalStorageInterface {
  Future<void> saveData(final String key, final String value);

  String? getData(final String key);

  Future<void> removeData(final String key);

  Future<void> clearData();

  Future<List<String>> getAllKeys();

  Future<void> deleteAllExcept(final List<String?> signatures);
}
