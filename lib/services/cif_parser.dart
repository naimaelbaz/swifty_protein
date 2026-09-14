import 'package:flutter/foundation.dart' show compute;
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

Ligand _parseCifInBackground(Map<String, String> args) {
  final cifData = args['cifData']!;
  final ligandId = args['ligandId']!;

  List<String> lines = cifData.split('\n');
  String ligandName = CifParser._extractLigandName(lines, ligandId);
  String formula = CifParser._extractFormula(lines);

  final (atoms, nextIdx) = CifParser._createAtoms(lines);
  List<Bond> bonds = CifParser._createBonds(lines, nextIdx);
  
  return Ligand(
    id: ligandId,
    name: ligandName,
    formula: formula,
    atoms: atoms,
    bonds: bonds,
  );
}

class CifParser {
  static Future<Ligand> parse(String ligandId) async {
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
      throw CifFetchException('Ligand not found (404). This ligand may not exist in the database.');
    } else if (response.statusCode != 200) {
      throw CifFetchException('Failed to load molecule (HTTP ${response.statusCode}). Please try again.');
    }

    Ligand ligand;
    try {
      ligand = await compute(_parseCifInBackground, {
        'cifData': response.body,
        'ligandId': ligandId,
      });
    } catch (e) {
      throw CifFetchException(
        'Failed to parse ligand data. The file may be corrupted.',
      );
    }

    await CacheService.saveLigand(ligand);

    return ligand;
  }

  static String _extractFormula(List<String> lines) {
    for (int i = 0; i < lines.length; i++) {
      if (lines[i].trim().startsWith('_chem_comp.formula')) {
        var rest =
            lines[i].trim().substring('_chem_comp.formula'.length).trim();
        if (rest.isEmpty && i + 1 < lines.length) {
          rest = lines[i + 1].trim();
          if (rest.startsWith(';')) rest = rest.substring(1);
        }
        rest = rest
            .replaceAll('"', '')
            .replaceAll("'", '')
            .replaceAll(';', '')
            .trim();
        if (rest.isNotEmpty && rest != '?') return rest;
      }
    }
    return '';
  }

  static String _extractLigandName(List<String> lines, String ligandId) {
    for (int i = 0; i < lines.length; i++) {
      if (lines[i].trim().startsWith('_chem_comp.name')) {
        var rest = lines[i].trim().substring('_chem_comp.name'.length).trim();
        if (rest.isEmpty && i + 1 < lines.length) {
          rest = lines[i + 1].trim();
          if (rest.startsWith(';')) rest = rest.substring(1);
        }
        rest = rest
            .replaceAll('"', '')
            .replaceAll("'", '')
            .replaceAll(';', '')
            .trim();
        if (rest.isNotEmpty && rest != '?') return rest;
      }
    }
    return ligandId;
  }

  static List<String> _tokenize(String line) {
    final RegExp regex = RegExp(r'''[^\s"']+|"[^"]*"|'[^']*'|'[^']*''');
    return regex.allMatches(line).map((m) => m.group(0)!).toList();
  }

  /// Resolves valid double coordinates, treating '?' and missing keys as invalid.
  static double _parseCoordinate(
      Map<String, String> tokens, String primaryKey, String fallbackKey) {
    final primaryVal = tokens[primaryKey];
    if (primaryVal != null && primaryVal != '?') {
      final parsed = double.tryParse(primaryVal);
      if (parsed != null) return parsed;
    }

    final fallbackVal = tokens[fallbackKey];
    if (fallbackVal != null && fallbackVal != '?') {
      return double.tryParse(fallbackVal) ?? 0.0;
    }

    return 0.0;
  }

  static (List<Atom>, int) _createAtoms(List<String> lines) {
    int startIndex = -1;
    bool isLoop = false;

    // Find starting point for atom definitions
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.startsWith('_chem_comp_atom.')) {
        startIndex = i;
        if (i > 0 && lines[i - 1].trim() == "loop_") {
          isLoop = true;
        }
        break;
      }
    }

    if (startIndex == -1) return ([], 0);

    // PATH 1: Key-Value Format (Single-atom ligands like ZN, CA, CL)
    if (!isLoop) {
      Map<String, String> tokens = {};
      int j = startIndex;

      while (j < lines.length && lines[j].trim().startsWith('_chem_comp_atom.')) {
        final lineTokens = _tokenize(lines[j].trim());
        if (lineTokens.length >= 2) {
          final key = lineTokens[0].substring('_chem_comp_atom.'.length);
          final val = lineTokens[1].replaceAll('"', '').replaceAll("'", '');
          tokens[key] = val;
        }
        j++;
      }

      double x = _parseCoordinate(tokens, 'model_Cartn_x', 'pdbx_model_Cartn_x_ideal');
      double y = _parseCoordinate(tokens, 'model_Cartn_y', 'pdbx_model_Cartn_y_ideal');
      double z = _parseCoordinate(tokens, 'model_Cartn_z', 'pdbx_model_Cartn_z_ideal');

      final atom = Atom(
        id: tokens['atom_id'] ?? tokens['type_symbol'] ?? 'ATOM',
        element: tokens['type_symbol'] ?? '',
        x: x,
        y: y,
        z: z,
      );

      return ([atom], j);
    }

    // PATH 2: Standard Loop Table Format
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
      if (line.length < columns.length) {
        j++;
        continue;
      }

      Map<String, String> tokens = {};
      for (int i = 0; i < columns.length; i++) {
        tokens[columns[i]] = line[i].replaceAll('"', '').replaceAll("'", '');
      }

      double x = _parseCoordinate(
          tokens, 'model_Cartn_x', 'pdbx_model_Cartn_x_ideal');
      double y = _parseCoordinate(
          tokens, 'model_Cartn_y', 'pdbx_model_Cartn_y_ideal');
      double z = _parseCoordinate(
          tokens, 'model_Cartn_z', 'pdbx_model_Cartn_z_ideal');

      atoms.add(Atom(
        id: tokens['atom_id'] ?? '',
        element: tokens['type_symbol'] ?? '',
        x: x,
        y: y,
        z: z,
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

    // Safely returns an empty list for ligands without bond tables (e.g. ZN)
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
      if (line.length < columns.length) {
        j++;
        continue;
      }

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