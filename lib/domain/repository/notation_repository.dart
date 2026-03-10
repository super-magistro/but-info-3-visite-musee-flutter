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
      'https://ns-sae5-y21.labs.iut-larochelle.fr/api/parcours/$parcoursId';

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
      await _stockerLocalement(parcoursId, note, temps);
    }
  }

  Future<bool> _envoyerNote(
      String parcoursId, double note, double temps) async {
    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.contains(ConnectivityResult.none)) return false;

      final url = _construireUrl(parcoursId);

      final response = await http
          .patch(
            Uri.parse(url + "/noter"),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'notation': note, 'temps': temps}),
          )
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint("Erreur lors de l'envoi de la note pour $parcoursId: $e");
      return false;
    }
  }

  Future<void> _stockerLocalement(
      String parcoursId, double note, double temps) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> notesEnAttente = prefs.getStringList(_cleStockageNotes) ?? [];

    notesEnAttente.add(jsonEncode({
      'parcours_id': parcoursId,
      'note': note,
      'temps': temps,
    }));

    await prefs.setStringList(_cleStockageNotes, notesEnAttente);
  }

  Future<void> synchroniserNotes() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> notesEnAttente = prefs.getStringList(_cleStockageNotes) ?? [];

    if (notesEnAttente.isEmpty) return;

    List<String> notesRestantes = [];

    for (String noteStr in notesEnAttente) {
      try {
        final Map<String, dynamic> noteData = jsonDecode(noteStr);
        final String parcoursId = noteData['parcours_id'].toString();
        final double note = (noteData['note'] as num).toDouble();
        final double temps = noteData['temps'].toDouble();

        bool succes = await _envoyerNote(parcoursId, note, temps);

        if (!succes) {
          notesRestantes.add(noteStr);
        }
      } catch (e) {
        debugPrint("Erreur lors du décodage d'une note stockée : $e");
      }
    }

    await prefs.setStringList(_cleStockageNotes, notesRestantes);
  }

  Future<Map<String, dynamic>?> getNoteEtTemps(String parcoursId) async {
    try {
      // Vérification de la connexion
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.contains(ConnectivityResult.none)) return null;

      final url = _construireUrl(parcoursId) + "/note";

      final response = await http.get(
        Uri.parse(url),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        debugPrint("Erreur de récupération des notes : ${response.statusCode}");
        return null;
      }
    } catch (e) {
      debugPrint(
          "Erreur lors de la récupération de la note pour $parcoursId: $e");
      return null;
    }
  }
}
