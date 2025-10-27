import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:intl/intl.dart';
import 'package:path/path.dart';

class Actualite extends Equatable {
  const Actualite({
    required this.id,
    required this.nom,
    required this.dateDebut,
    required this.dateFin,
    required this.descriptionCourte,
    required this.description,
    required this.imagesNoms,
    required this.imagesURL,
    required this.type,
    required this.horaire,
    required this.public,
    required this.tarif,
    required this.idMusee,
  });

  factory Actualite.fromJSON(final Map<String, dynamic> json) {
    try {
      final dynamic idValue = json['cnews_id'];
      final String? id = idValue is int ? idValue.toString() : idValue as String?;
      final List<String?> imagesURL = <String?>[
        json['cnews_image1'] as String?,
        json['cnews_image2'] as String?,
        json['cnews_image3'] as String?,
        json['cnews_image4'] as String?,
        json['cnews_image5'] as String?,
      ];

      final List<String?> imagesNoms = imagesURL
          .map((final String? url) => url != null ? basename(url) : null)
          .toList();

      return Actualite(
        id: id,
        nom: json['cnews_title'] as String?,
        dateDebut: formatDate(json['cnews_start_date'] ?? ''),
        dateFin: formatDate(json['cnews_end_date'] ?? ''),
        descriptionCourte:
            supprimerBalisesHTML(json['cnews_subtitle'] as String?),
        description: supprimerBalisesHTML(json['cnews_paragraph1'] as String?),
        imagesNoms: imagesNoms,
        imagesURL: imagesURL,
        horaire: json['cnews_hours'] as String?,
        public: json['cnews_public_concern'] as String?,
        tarif: json['cnews_tariffs'] as String?,
        type: json['cnews_type'] as String?,
        idMusee: json['ame_museum_id'] as String?,
      );
    } on Exception catch (e) {
      if (kDebugMode) {
        print('Erreur lors de la récupération des actualités : $e');
      }
      throw Exception(e);
    }
  }

  final String? id;
  final String? nom;
  final String? dateDebut;
  final String? dateFin;
  final String? descriptionCourte;
  final String? description;
  final List<String?> imagesNoms;
  final List<String?> imagesURL;
  final String? horaire;
  final String? public;
  final String? tarif;
  final String? idMusee;
  final String? type;

  @override
  List<Object?> get props => <Object?>[
        id,
        nom,
        dateDebut,
        dateFin,
        descriptionCourte,
        description,
        imagesNoms,
        imagesURL,
        horaire,
        public,
        tarif,
        type,
        idMusee,
      ];
}

String supprimerBalisesHTML(final String? htmlString) {
  final Document htmlDocument = html_parser.parse(htmlString);
  final Element? htmlBodyElement = htmlDocument.body;
  return htmlBodyElement?.text ?? '';
}

String formatDate(final String date) {
  if (date == '') {
    return '';
  }
  final Map<String, String> moisEnLettres = <String, String>{
    '01': 'Janvier',
    '02': 'Février',
    '03': 'Mars',
    '04': 'Avril',
    '05': 'Mai',
    '06': 'Juin',
    '07': 'Juillet',
    '08': 'Août',
    '09': 'Septembre',
    '10': 'Octobre',
    '11': 'Novembre',
    '12': 'Décembre',
  };

  final DateTime dateTime = DateTime.parse(date);

  // Obtenir le mois en format "MM"
  final String moisEnNumero = DateFormat('MM').format(dateTime);

  // Obtenir le mois en toutes lettres depuis la map
  final String unMoisEnLettres = moisEnLettres[moisEnNumero] ?? '';

  // Formater la date avec le mois en toutes lettres
  final String formattedDate =
      '${dateTime.day} $unMoisEnLettres ${dateTime.year}';

  // Vérifier si l'heure est 00:00
  if (dateTime.hour == 0 && dateTime.minute == 0) {
    return formattedDate;
  } else {
    final String formattedDateTime =
        DateFormat('dd $unMoisEnLettres yyyy à HH:mm').format(dateTime);
    return formattedDateTime;
  }
}
