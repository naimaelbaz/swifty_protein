import 'package:flutter/services.dart' show rootBundle;

Future<List<String>> loadLigandIds() async {
  String data = await rootBundle.loadString('assets/lligands.txt');
  List<String> list = data.split('\n');
  List<String> ligands = [];
  for (var i = 0; i < list.length; i++) {
    if (list[i].trim() != '') {
      ligands.add(list[i].trim());
    }
  }
  return ligands;
}