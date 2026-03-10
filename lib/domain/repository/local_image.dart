import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class LocalImage extends StatelessWidget {
  final String imageName;
  final BoxFit fit;
  final double? width;
  final double? height;

  const LocalImage({
    super.key,
    required this.imageName,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  Future<File> _getLocalFile() async {
    final directory = await getApplicationDocumentsDirectory();
    // Le nom complet (ex: assets/data/images/freaky.jpg) devient assets_data_images_freaky.jpg
    final safeFilename = imageName.replaceAll('/', '_');
    return File('${directory.path}/$safeFilename');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<File>(
      future: _getLocalFile(),
      builder: (context, snapshot) {
        // Pendant la recherche locale
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            width: width,
            height: height,
            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }

        // Si on a bien le chemin du fichier
        if (snapshot.hasData) {
          final file = snapshot.data!;

          if (file.existsSync()) {
            return Image.file(
              file,
              fit: fit,
              width: width,
              height: height,
              // SI LE FICHIER LOCAL EST CORROMPU : On lance le réseau
              errorBuilder: (context, error, stackTrace) => _NetworkFallback(
                imageName: imageName,
                fit: fit,
                width: width,
                height: height,
              ),
            );
          }
        }

        // SI LE FICHIER N'EXISTE PAS SUR LE TÉLÉPHONE : On lance le réseau
        return _NetworkFallback(
          imageName: imageName,
          fit: fit,
          width: width,
          height: height,
        );
      },
    );
  }
}


// Tente de récupérer l'image sur Minio via Symfony
class _NetworkFallback extends StatelessWidget {
  final String imageName;
  final BoxFit fit;
  final double? width;
  final double? height;

  const _NetworkFallback({
    required this.imageName,
    required this.fit,
    this.width,
    this.height,
  });

  Future<String> _fetchPresignedUrl() async {
    const String apiBaseUrl = 'http://10.0.2.2:8000'; // @todo : changer cette valeur

    final response = await http.get(Uri.parse('$apiBaseUrl/api/media/$imageName'));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['url'];
    } else {
      throw Exception('Image introuvable sur le serveur');
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _fetchPresignedUrl(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            width: width,
            height: height,
            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }

        if (snapshot.hasData) {
          return Image.network(
            snapshot.data!,
            fit: fit,
            width: width,
            height: height,
            errorBuilder: (context, error, stackTrace) => _buildErrorIcon(),
          );
        }

        return _buildErrorIcon();
      },
    );
  }

  Widget _buildErrorIcon() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[200],
      child: const Center(
        child: Icon(Icons.broken_image, color: Colors.grey),
      ),
    );
  }
}