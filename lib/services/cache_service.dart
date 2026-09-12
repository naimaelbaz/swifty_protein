import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../models/ligand.dart';
import '../../models/atom.dart';
import '../../models/bond.dart';

class CacheService {
  static Future<Directory> _cacheDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final cacheDir = Directory('${appDir.path}/ligand_cache');
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    return cacheDir;
  }

  static Future<File> _fileFor(String ligandId) async {
    final dir = await _cacheDir();
    return File('${dir.path}/$ligandId.json');
  }

  static Future<bool> isCached(String ligandId) async {
    final file = await _fileFor(ligandId);
    return file.exists();
  }

  static Future<void> saveLigand(Ligand ligand) async {
    final file = await _fileFor(ligand.id);
    print('============================> ligand name: ${ligand.name}'); 
    final json = {
      'id': ligand.id,
      'name': ligand.name,
      'formula': ligand.formula, 
      'atoms': ligand.atoms
          .map((a) => {
                'id': a.id,
                'element': a.element,
                'x': a.x,
                'y': a.y,
                'z': a.z,
              })
          .toList(),
      'bonds': ligand.bonds
          .map((b) => {
                'atom1': b.atom1,
                'atom2': b.atom2,
                'order': b.order.toString(),
              })
          .toList(),
    };

    await file.writeAsString(jsonEncode(json));
  }

  static Future<Ligand?> loadCachedLigand(String ligandId) async {
    final file = await _fileFor(ligandId);
    if (!await file.exists()) return null;

    try {
      final content = await file.readAsString();
      final json = jsonDecode(content);

      final atoms = (json['atoms'] as List)
          .map((a) => Atom(
                id: a['id'],
                element: a['element'],
                x: a['x'],
                y: a['y'],
                z: a['z'],
              ))
          .toList();

      final bonds = (json['bonds'] as List)
          .map((b) => Bond(
                atom1: b['atom1'],
                atom2: b['atom2'],
                order: Bond.parseOrder(b['order'].toString().split('.').last),
              ))
          .toList();

      return Ligand(
        id: json['id'],
        name: json['name'],
        formula: json['formula'] ?? '',
        atoms: atoms,
        bonds: bonds,
      );
    } catch (e) {
      return null;
    }
  }

  static Future<int> getCacheSizeInBytes() async {
    final dir = await _cacheDir();
    int total = 0;
    if (await dir.exists()) {
      await for (final entity in dir.list()) {
        if (entity is File) {
          total += await entity.length();
        }
      }
    }
    return total;
  }

  static Future<int> getCachedCount() async {
    final dir = await _cacheDir();
    final files = await dir.list().toList();
    return files.length;
  }

  static Future<void> clearCache() async {
    final dir = await _cacheDir();
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  static Future<File?> getCachedCifFile(String ligandId) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final filePath = '${directory.path}/cif_cache/$ligandId.cif';
      final file = File(filePath);

      if (await file.exists()) {
        return file;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}