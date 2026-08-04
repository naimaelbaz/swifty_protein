class Atom {
  final String id; // eg: "C1", "O2", "H3"
  final String element; // eg: "C", "O", "H"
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
}