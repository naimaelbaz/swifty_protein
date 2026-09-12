import 'dart:convert';
import 'atom.dart';
import 'bond.dart';

class Ligand {
  final String id;
  final String name;
  final String formula;
  final List<Atom> atoms;
  final List<Bond> bonds;

  Ligand({
    required this.id,
    required this.name,
    required this.formula,
    required this.atoms,
    required this.bonds,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'atoms': atoms.map((a) => a.toJson()).toList(),
        'bonds': bonds.map((b) => b.toJson()).toList(),
      };

  String toRawJson() => jsonEncode(toJson());
}