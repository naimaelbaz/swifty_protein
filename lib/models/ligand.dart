import 'atom.dart';
import 'bond.dart';

class Ligand {
  final String id; // eg: "HIS", "LIG1"
  final String name; // eg: "HISTIDINE", "Ligand 1"
  final List<Atom> atoms;
  final List<Bond> bonds;

  Ligand({
    required this.id,
    required this.name,
    required this.atoms,
    required this.bonds,
  });
}