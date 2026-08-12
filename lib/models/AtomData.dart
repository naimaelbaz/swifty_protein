class AtomData {
  final String element;
  final int serial;
  final double x;
  final double y;
  final double z;

  AtomData({
    required this.element,
    required this.serial,
    required this.x,
    required this.y,
    required this.z,
  });

  factory AtomData.fromJson(Map<String, dynamic> json) {
    return AtomData(
      element: json['element'] ?? '',
      serial: json['serial'] ?? 0,
      x: (json['x'] ?? 0).toDouble(),
      y: (json['y'] ?? 0).toDouble(),
      z: (json['z'] ?? 0).toDouble(),
    );
  }
}