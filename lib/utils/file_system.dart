import 'dart:io';
import 'dart:typed_data';

import 'package:visite_musee/utils/file_system_interface.dart';

class FileSystem implements FileSystemInterface {
  @override
  Future<Uint8List> read(final String path) {
    final File file = File(path);
    return file.readAsBytes();
  }

  @override
  Future<void> write(final String path, final Uint8List data) async {
    final File file = File(path);
    await file.writeAsBytes(data as List<int>);
  }

  @override
  Future<void> delete(final String path) {
    final File file = File(path);
    return file.delete();
  }

  @override
  bool exists(final String path) {
    final File file = File(path);
    return file.existsSync();
  }

  @override
  Future<void> rename(final String path, final String newPath) {
    final File file = File(path);
    return file.rename(newPath);
  }

  @override
  Future<void> moveDirectory(final String path, final String newPath) async {
    await createDirectory(newPath);

    final Directory directory = Directory(path);
    final List<FileSystemEntity> entities = directory.listSync();
    for (final FileSystemEntity entity in entities) {
      final String newPathEntity = entity.path.replaceAll(path, newPath);
      if (entity is File) {
        await entity.copy(newPathEntity);
      } else if (entity is Directory) {
        await moveDirectory(entity.path, newPathEntity);
      }
    }

    await deleteDirectory(path, recursive: true);
  }

  @override
  Future<void> createDirectory(final String path) {
    final Directory directory = Directory(path);
    return directory.create();
  }

  @override
  Future<void> deleteDirectory(
    final String path, {
    final bool recursive = false,
  }) {
    final Directory directory = Directory(path);
    return directory.delete(recursive: recursive);
  }

  @override
  Future<List<String>> listerFichiers(final String path,
      {final bool recursive = false}) async {
    final Directory directory = Directory(path);
    if (!await directory.exists()) {
      return <String>[];
    }

    final List<FileSystemEntity> entities =
        await directory.list(recursive: recursive).toList();

    return entities
        .whereType<File>()
        .map((final File file) => file.path)
        .toList();
  }
}
