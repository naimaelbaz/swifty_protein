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

  Map<String, dynamic> toJson() => {
        'id': id,
        'element': element,
        'x': x,
        'y': y,
        'z': z,
      };
}