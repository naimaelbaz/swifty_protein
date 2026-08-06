import 'package:http/http.dart' as http;
import "../models/ligand.dart";
import "../models/atom.dart";
import "../models/bond.dart";


class CifFetchException implements Exception {
  final String message;
  CifFetchException(this.message);
}

Future<Ligand> fetchAndParseLigand(String ligandId) async {
  var response = await http.get(Uri.parse('https://files.rcsb.org/ligands/view/${ligandId}.cif'));
  if(response.statusCode != 200){
    throw CifFetchException('Failed to fetch CIF data for ligand ${ligandId}');
  }
  var cifData = response.body;
  List<String> lines = cifData.split('\n');
  String ligandName = extractLigandName(lines, ligandId);
  final (atoms, index) = createAtoms(lines);
  List<Bond> bonds = createBonds(lines, index);
  Ligand ligandData = Ligand(
    id: ligandId,
    name: ligandName,
    atoms: atoms,
    bonds: bonds,
  );

  // --- PRINT EVERYTHING BEFORE RETURNING ---
  print('==================================================');
  print('LIGAND: $ligandName (ID: $ligandId)');
  print('==================================================');

  print('\n--- ATOMS (${atoms.length}) ---');
  for (var atom in atoms) {
    // Prints: Atom N (element: N) -> x: 33.472, y: 42.685, z: -4.610
    print('Atom ${atom.id.padRight(5)} (element: ${atom.element.padRight(2)}) -> x: ${atom.x}, y: ${atom.y}, z: ${atom.z}');
  }

  print('\n--- BONDS (${bonds.length}) ---');
  for (var bond in bonds) {
    // Prints: Bond: N <---> CA (Order: BondOrder.single)
    print('Bond: ${bond.atom1.padRight(5)} <---> ${bond.atom2.padRight(5)} (Order: ${bond.order})');
  }
  print('==================================================\n');
  return ligandData;
}

String extractLigandName(List<String> lines, String ligandId) {
  for (int i = 0; i < lines.length; i++) {
    if (lines[i].trim().startsWith('_chem_comp.name')) {
      var rest = lines[i].trim().substring('_chem_comp.name'.length).trim();
      if (rest.isEmpty && i + 1 < lines.length) {
        rest = lines[i + 1].trim();
        if (rest.startsWith(';')) rest = rest.substring(1);
      }
      rest = rest.replaceAll('"', '').replaceAll(';', '').trim();
      if (rest.isNotEmpty && rest != '?') {
        return rest;
      }
    }
  }
  return ligandId;
}


(List<Atom>, int) createAtoms(List<String> lines) {
  int startIndex = 0;
  for (int i = 0; i < lines.length; i++) {
    if (i + 1 < lines.length && lines[i].trim() == "loop_" && lines[i + 1].trim().startsWith('_chem_comp_atom.')){
      startIndex = i + 1;
      break;
    }
  }
  List<String> columns = [];
  int j = startIndex;
  while (j < lines.length && lines[j].trim().startsWith('_chem_comp_atom.')){
    int prefixLength = '_chem_comp_atom.'.length;
    columns.add(lines[j].trim().substring(prefixLength));
    j++;
  }
  List<Atom> atoms = [];
  while (j < lines.length){ 
    if (lines[j].startsWith('#')) break;
    if (lines[j].trim().isEmpty) {
      j++;
      continue;
    }
    List<String> line = lines[j].trim().split(RegExp(r'\s+'));
    
    Map<String, String> tokens = {};
    for (int i = 0; i < columns.length; i++) {
      tokens[columns[i]] = line[i];
    }
    String xCoordStr = tokens['pdbx_model_Cartn_x_ideal'] ?? tokens['model_Cartn_x'] ?? '0.0';
    String yCoordStr = tokens['pdbx_model_Cartn_y_ideal'] ?? tokens['model_Cartn_y'] ?? '0.0';
    String zCoordStr = tokens['pdbx_model_Cartn_z_ideal'] ?? tokens['model_Cartn_z'] ?? '0.0';
    
    double xCoord = double.parse(xCoordStr);
    double yCoord = double.parse(yCoordStr);
    double zCoord = double.parse(zCoordStr);
    atoms.add(Atom(
      id: tokens['atom_id'] ?? '',
      element: tokens['type_symbol'] ?? '',
      x: xCoord,
      y: yCoord,
      z: zCoord,
    ));
    j++;
  }
  return (atoms, j);
}

List<Bond> createBonds(List<String> lines, int index) {
  int startIndex = index;
  for (int i = index; i < lines.length; i++) {
    if (i + 1 < lines.length && lines[i].trim() == "loop_" && lines[i + 1].trim().startsWith('_chem_comp_bond.')){
      startIndex = i + 1;
      break;
    }
  }
  List<String> columns = [];
  int j = startIndex;
  while (j < lines.length && lines[j].trim().startsWith('_chem_comp_bond.')){
    int prefixLength = '_chem_comp_bond.'.length;
    columns.add(lines[j].trim().substring(prefixLength));
    j++;
  }
  List<Bond> bonds = [];
  while (j < lines.length){ 
    if (lines[j].startsWith('#')) break;
    if (lines[j].trim().isEmpty) {
      j++;
      continue;
    }
    Map<String, String> tokens = {};
    List<String> line = lines[j].trim().split(RegExp(r'\s+'));
    if (line.length < columns.length) { j++; continue; }
    for (int i = 0; i < columns.length; i++) {
      tokens[columns[i]] = line[i];
    }

    bonds.add(Bond(
      atom1: tokens['atom_id_1'] ?? '',
      atom2: tokens['atom_id_2'] ?? '',
      order: Bond.parseOrder(tokens['value_order'] ?? 'SING'),
    ));
    j++;
  }
  return bonds;
}