import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class NotationRepository {
  static final NotationRepository _instance = NotationRepository._internal();
  factory NotationRepository() => _instance;
  NotationRepository._internal() {
    Connectivity().onConnectivityChanged.listen((results) {
      if (results.any((result) => result != ConnectivityResult.none)) {
        synchroniserNotes();
      }
    });
  }

  static const String _cleStockageNotes = 'notes_en_attente';

  String _construireUrl(String parcoursId) =>
      'https://ns-sae5-y21.labs.iut-larochelle.fr/api/parcours/$parcoursId/noter';

  Future<void> sauvegarderNote({
    required String parcoursId,
    required double note,
    required double temps,
    String? commentaire,
  }) async {
    bool envoye = await _envoyerNote(parcoursId, note, temps);

    if (!envoye) {
      debugPrint(
          "Échec de l'envoi direct, stockage local de la note pour le parcours $parcoursId.");
      await _stockerLocalement(parcoursId, note);
    }
  }

  Future<bool> _envoyerNote(
      String parcoursId, double note, double temps) async {
    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.contains(ConnectivityResult.none)) return false;

      final url = _construireUrl(parcoursId);

      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'note': note,
              'temps': temps,
            }),
          )
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint("Erreur lors de l'envoi de la note pour $parcoursId: $e");
      return false;
    }
  }

  Future<void> _stockerLocalement(String parcoursId, double note) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> notesEnAttente = prefs.getStringList(_cleStockageNotes) ?? [];
    notesEnAttente.add(jsonEncode([note, parcoursId]));
    await prefs.setStringList(_cleStockageNotes, notesEnAttente);
  }

  Future<void> synchroniserNotes() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> notesEnAttente = prefs.getStringList(_cleStockageNotes) ?? [];

    if (notesEnAttente.isEmpty) return;

    debugPrint(
        "Tentative de synchronisation de ${notesEnAttente.length} notes");

    List<String> notesRestantes = [];

    for (String noteStr in notesEnAttente) {
      final noteData = jsonDecode(noteStr);
      final String parcoursId = noteData['parcours_id'].toString();
      final double note = noteData['note'].toDouble();
      final double temps = noteData['temps'].toDouble();

      bool succes = await _envoyerNote(parcoursId, note, temps);

      if (!succes) {
        notesRestantes.add(noteStr);
      }
    }

    await prefs.setStringList(_cleStockageNotes, notesRestantes);

    if (notesRestantes.isEmpty) {
      debugPrint("Toutes les notes ont été synchronisées.");
    }
  }
}
