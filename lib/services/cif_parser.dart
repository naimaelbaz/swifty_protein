import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import "../models/ligand.dart";
import "../models/atom.dart";
import "../models/bond.dart";
import "cache_service.dart";

class CifFetchException implements Exception {
  final String message;
  CifFetchException(this.message);

  @override
  String toString() => message;
}

class CifParser {
  
  static Future<Ligand> parse(String ligandId) async {
    // Check the cache first
    final cached = await CacheService.loadCachedLigand(ligandId);
    if (cached != null) {
      return cached;
    }

    // Not cached — fetch from network
    http.Response response;
    try {
      response = await http.get(
        Uri.parse('https://files.rcsb.org/ligands/view/${ligandId.toUpperCase()}.cif'),
      ).timeout(const Duration(seconds: 15));
    } on SocketException {
      throw CifFetchException(
        'No internet connection.\nPlease check your network settings and try again.',
      );
    } on http.ClientException {
      throw CifFetchException(
        'No internet connection.\nPlease check your network settings and try again.',
      );
    } on TimeoutException {
      throw CifFetchException(
        'Connection timed out.\nPlease check your internet connection and try again.',
      );
    } catch (e) {
      throw CifFetchException(
        'Unable to connect to server.\nPlease check your internet connection and try again.',
      );
    }

    if (response.statusCode == 404) {
      throw CifFetchException('Molecule "$ligandId" was not found on the server.');
    } else if (response.statusCode != 200) {
      throw CifFetchException('Failed to load molecule (HTTP ${response.statusCode}). Please try again.');
    }

    final String cifData = response.body;
    List<String> lines = cifData.split('\n');
    String ligandName = _extractLigandName(lines, ligandId);

    final (atoms, nextIdx) = _createAtoms(lines);
    List<Bond> bonds = _createBonds(lines, nextIdx);

    final ligand = Ligand(
      id: ligandId,
      name: ligandName,
      atoms: atoms,
      bonds: bonds,
    );

    // 3. Save the parsed result for next time
    await CacheService.saveLigand(ligand);

    return ligand;
  }

  static String _extractLigandName(List<String> lines, String ligandId) {
    for (int i = 0; i < lines.length; i++) {
      if (lines[i].trim().startsWith('_chem_comp.name')) {
        var rest = lines[i].trim().substring('_chem_comp.name'.length).trim();
        if (rest.isEmpty && i + 1 < lines.length) {
          rest = lines[i + 1].trim();
          if (rest.startsWith(';')) rest = rest.substring(1);
        }
        rest = rest.replaceAll('"', '').replaceAll("'", '').replaceAll(';', '').trim();
        if (rest.isNotEmpty && rest != '?') return rest;
      }
    }
    return ligandId;
  }

  static List<String> _tokenize(String line) {
    final RegExp regex = RegExp(r'''[^\s"']+|"[^"]*"|'[^']*'|'[^']*''');
    return regex.allMatches(line).map((m) => m.group(0)!).toList();
  }

  static (List<Atom>, int) _createAtoms(List<String> lines) {
    int startIndex = -1;
    for (int i = 0; i < lines.length; i++) {
      if (i + 1 < lines.length && 
          lines[i].trim() == "loop_" && 
          lines[i + 1].trim().startsWith('_chem_comp_atom.')) {
        startIndex = i + 1;
        break;
      }
    }

    if (startIndex == -1) return ([], 0);

    List<String> columns = [];
    int j = startIndex;
    while (j < lines.length && lines[j].trim().startsWith('_chem_comp_atom.')) {
      columns.add(lines[j].trim().substring('_chem_comp_atom.'.length));
      j++;
    }

    List<Atom> atoms = [];
    while (j < lines.length) {
      String lineStr = lines[j].trim();
      if (lineStr.isEmpty || lineStr.startsWith('#')) {
        if (lineStr.startsWith('#') && atoms.isNotEmpty) break;
        j++;
        continue;
      }
      if (lineStr.startsWith('loop_') || lineStr.startsWith('_')) break;

      List<String> line = _tokenize(lineStr);
      if (line.length < columns.length) { j++; continue; }

      Map<String, String> tokens = {};
      for (int i = 0; i < columns.length; i++) {
        tokens[columns[i]] = line[i].replaceAll('"', '').replaceAll("'", '');
      }

      String xCoordStr = tokens['model_Cartn_x'] ?? tokens['pdbx_model_Cartn_x_ideal'] ?? '0.0';
      String yCoordStr = tokens['model_Cartn_y'] ?? tokens['pdbx_model_Cartn_y_ideal'] ?? '0.0';
      String zCoordStr = tokens['model_Cartn_z'] ?? tokens['pdbx_model_Cartn_z_ideal'] ?? '0.0';

      atoms.add(Atom(
        id: tokens['atom_id'] ?? '',
        element: tokens['type_symbol'] ?? '',
        x: double.tryParse(xCoordStr) ?? 0.0,
        y: double.tryParse(yCoordStr) ?? 0.0,
        z: double.tryParse(zCoordStr) ?? 0.0,
      ));
      j++;
    }
    return (atoms, j);
  }

  static List<Bond> _createBonds(List<String> lines, int index) {
    int startIndex = -1;
    for (int i = index; i < lines.length; i++) {
      if (i + 1 < lines.length && 
          lines[i].trim() == "loop_" && 
          lines[i + 1].trim().startsWith('_chem_comp_bond.')) {
        startIndex = i + 1;
        break;
      }
    }

    if (startIndex == -1) return [];

    List<String> columns = [];
    int j = startIndex;
    while (j < lines.length && lines[j].trim().startsWith('_chem_comp_bond.')) {
      columns.add(lines[j].trim().substring('_chem_comp_bond.'.length));
      j++;
    }

    List<Bond> bonds = [];
    while (j < lines.length) {
      String lineStr = lines[j].trim();
      if (lineStr.isEmpty || lineStr.startsWith('#')) {
        if (lineStr.startsWith('#') && bonds.isNotEmpty) break;
        j++;
        continue;
      }
      if (lineStr.startsWith('loop_') || lineStr.startsWith('_')) break;

      List<String> line = _tokenize(lineStr);
      if (line.length < columns.length) { j++; continue; }

      Map<String, String> tokens = {};
      for (int i = 0; i < columns.length; i++) {
        tokens[columns[i]] = line[i].replaceAll('"', '').replaceAll("'", '');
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
}