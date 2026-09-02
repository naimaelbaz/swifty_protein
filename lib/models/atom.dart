class Atom {
  final String id; // e.g., "C1", "O2"
  final String element; // e.g., "C", "O"
  final double x;
  final double y;
  final double z;

  Atom({
    required this.id,
    required this.element,
    required this.x,
    required this.y,
    required this.z,
  });

  factory Atom.fromJson(Map<String, dynamic> json) {
    return Atom(
      id: json['id'] ?? '',
      element: json['element'] ?? '',
      x: (json['x'] ?? 0).toDouble(),
      y: (json['y'] ?? 0).toDouble(),
      z: (json['z'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'element': element,
        'x': x,
        'y': y,
        'z': z,
      };
}