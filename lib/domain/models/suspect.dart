
class Suspect {
  final String id;
  final String name;
  final String imagePath;
  final String colorHex;

  Suspect({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.colorHex,
  });

  factory Suspect.fromJson(Map<String, dynamic> json) {
    return Suspect(
      id: json['id'],
      name: json['name'],
      imagePath: json['imagePath'],
      colorHex: json['colorHex'],
    );
  }
}
