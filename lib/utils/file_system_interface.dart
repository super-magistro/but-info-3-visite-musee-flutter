import 'dart:typed_data';

abstract class FileSystemInterface {
  Future<Uint8List> read(final String path);

  Future<void> write(final String path, final Uint8List data);

  Future<void> delete(final String path);

  bool exists(final String path);

  Future<void> rename(final String path, final String newPath);

  Future<void> moveDirectory(final String path, final String newPath);

  Future<void> createDirectory(final String path);

  Future<void> deleteDirectory(final String path,
      {final bool recursive = false,});

  Future<List<String>> listerFichiers(String path, {bool recursive = false});
}
