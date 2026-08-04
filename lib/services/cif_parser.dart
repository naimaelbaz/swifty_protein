import 'package:http/http.dart' as http;
import "../models//ligand.dart";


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
  int headerStart = 0;
  for (int i = 0; i < lines.length; i++) {
    if (i + 1 < lines.length && lines[i].trim() == "loop_" && lines[i + 1].trim().startsWith('_chem_comp_atom.')){
      headerStart = i + 1;
      break;
    }
  }
  List<String> columns = [];
  int j = headerStart;
  while (j < lines.length && lines[j].trim().startsWith('_chem_comp_atom.')){
    int prefixLength = '_chem_comp_atom.'.length;
    columns.add(lines[j].trim().substring(prefixLength));
    j++;
  }
  for (var column in columns) {
    print('Column: $column');
  }
  throw UnimplementedError('Parsing not built yet');
}