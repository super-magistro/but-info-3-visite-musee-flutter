enum IndiceType { text, image }

class Indice {
  final String id;
  final IndiceType type;
  final String value;

  Indice({
    required this.id,
    required this.type,
    required this.value,
  });

  factory Indice.fromJson(Map<String, dynamic> json) {
    return Indice(
      id: json['id'],
      type: json['type'] == 'image' ? IndiceType.image : IndiceType.text,
      value: json['value'],
    );
  }
}
