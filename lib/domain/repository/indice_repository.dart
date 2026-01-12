import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/indice.dart';

class IndiceRepository {
  /*faudra que je change ça, vu que tout sera dans le même json*/
  Future<List<Indice>> loadIndicesForParcours(String parcoursId) async {
    final jsonString = await rootBundle.loadString(
      'assets/data/indice_exemple.json',
    );

    final data = jsonDecode(jsonString) as Map<String, dynamic>;
    final List list = data['indices'];

    return list.map((e) => Indice.fromJson(e)).toList();
  }
}
