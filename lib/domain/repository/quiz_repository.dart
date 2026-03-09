// lib/domain/repositories/quiz_repository.dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; //
import 'package:visite_musee/domain/models/quizz.dart'; //

class QuizRepository {
  /// Charge un quiz spécifique à partir d'un chemin complet passé en paramètre
  static Future<Quiz> chargerQuizDepuisJson(String path) async {
    try {
      print("Tentative de lecture de l'asset: $path");
      final String contenu = await rootBundle.loadString(path);
      print("Contenu brut récupéré (longueur): ${contenu.length}");

      final dynamic jsonData = json.decode(contenu);
      return Quiz.fromJson(jsonData as Map<String, dynamic>);
    } catch (e) {
      print("ERREUR CRITIQUE: $e");
      rethrow;
    }
  }

  /// Charge le quiz principal du musée en utilisant le SLUG défini dans le .env
  static Future<Quiz> trouverQuizDuMusee() async {
    // On construit le chemin en utilisant le SLUG_MUSEE comme dans PublicationRepository
    final String path = 'assets/data/quiz_exemple.json';

    return await chargerQuizDepuisJson(path);
  }
}