import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../views/widgets/ligand_share_sheet.dart';
import 'cache_service.dart';

class LigandShareService {
  static Future<File?> generateCifFromCachedLigand(String ligandId) async {
    final ligand = await CacheService.loadCachedLigand(ligandId);
    if (ligand == null) return null;

    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final file = File('${tempDir.path}/${ligandId}_$timestamp.cif');

    final buffer = StringBuffer();
    buffer.writeln('data_comp_$ligandId');
    buffer.writeln('_chem_comp.id $ligandId');
    buffer.writeln('_chem_comp.name "${ligand.name}"');
    buffer.writeln('_chem_comp.formula "${ligand.formula}"');
    buffer.writeln();
    buffer.writeln('loop_');
    buffer.writeln('_chem_comp_atom.comp_id');
    buffer.writeln('_chem_comp_atom.atom_id');
    buffer.writeln('_chem_comp_atom.type_symbol');
    buffer.writeln('_chem_comp_atom.model_Cartn_x');
    buffer.writeln('_chem_comp_atom.model_Cartn_y');
    buffer.writeln('_chem_comp_atom.model_Cartn_z');

    for (final atom in ligand.atoms) {
      buffer.writeln(
          '$ligandId ${atom.id} ${atom.element} ${atom.x} ${atom.y} ${atom.z}');
    }

    buffer.writeln();
    buffer.writeln('loop_');
    buffer.writeln('_chem_comp_bond.comp_id');
    buffer.writeln('_chem_comp_bond.atom_id_1');
    buffer.writeln('_chem_comp_bond.atom_id_2');
    buffer.writeln('_chem_comp_bond.value_order');

    for (final bond in ligand.bonds) {
      final bondOrderStr = bond.order.toString().split('.').last.toLowerCase();
      buffer.writeln('$ligandId ${bond.atom1} ${bond.atom2} $bondOrderStr');
    }

    await file.writeAsString(buffer.toString());
    return file;
  }

  static Future<void> shareSingleFormat({
    required String ligandId,
    required ShareFormat format,
    required Future<String?> Function() captureImage,
  }) async {
    try {
      XFile? fileToShare;

      if (format == ShareFormat.cif) {
        File? cifFile = await CacheService.getCachedCifFile(ligandId);

        cifFile ??= await generateCifFromCachedLigand(ligandId);

        if (cifFile != null && await cifFile.exists()) {
          fileToShare = XFile(cifFile.path, mimeType: 'text/plain');
        } else {
          debugPrint('No ligand cache found for $ligandId');
          return;
        }
      } else {
        final base64PngData = await captureImage();
        if (base64PngData == null) return;

        final pureBase64 = base64PngData.contains(',')
            ? base64PngData.split(',').last
            : base64PngData;

        final pngBytes = base64Decode(pureBase64);
        final tempDir = await getTemporaryDirectory();
        final timestamp = DateTime.now().millisecondsSinceEpoch;

        if (format == ShareFormat.png) {
          final pngFile = File('${tempDir.path}/${ligandId}_$timestamp.png');
          await pngFile.writeAsBytes(pngBytes);
          fileToShare = XFile(pngFile.path, mimeType: 'image/png');
        } else if (format == ShareFormat.jpeg) {
          final decodedImage = img.decodePng(pngBytes);
          if (decodedImage != null) {
            final jpegBytes = img.encodeJpg(decodedImage, quality: 90);
            final jpegFile = File('${tempDir.path}/${ligandId}_$timestamp.jpg');
            await jpegFile.writeAsBytes(jpegBytes);
            fileToShare = XFile(jpegFile.path, mimeType: 'image/jpeg');
          }
        }
      }

      if (fileToShare == null) return;

      final ligand = await CacheService.loadCachedLigand(ligandId);
      final StringBuffer shareText = StringBuffer();
      shareText.writeln('🧬 Ligand: $ligandId');

      if (ligand != null) {
        if (ligand.name.isNotEmpty) {
          shareText.writeln('📌 Name: ${ligand.name}');
        }
        if (ligand.formula.isNotEmpty) {
          shareText.writeln('🧪 Formula: ${ligand.formula}');
        }
        shareText.writeln('⚛️ Atoms: ${ligand.atoms.length}');
        shareText.writeln('🔗 Bonds: ${ligand.bonds.length}');
      }

      await Share.shareXFiles(
        [fileToShare],
        text: shareText.toString().trim(),
      );
    } catch (e) {
      debugPrint('Error sharing ligand: $e');
    }
  }
}
