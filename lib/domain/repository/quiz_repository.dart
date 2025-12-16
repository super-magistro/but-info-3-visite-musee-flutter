// lib/domain/repositories/quiz_repository.dart
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:visite_musee/domain/models/quizz.dart';

class QuizRepository {
  static Future<Quiz> chargerQuizDepuisJson(String path) async {
    final String contenu = await rootBundle.loadString(path);
    final Map<String, dynamic> jsonDecode = json.decode(contenu);
    return Quiz.fromJson(jsonDecode);
  }
}
