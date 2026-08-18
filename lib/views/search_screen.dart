import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/ligand_repository.dart';
import 'protein_viewer.dart';
import 'package:dotted_border/dotted_border.dart';


class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<String> _allLigands = [];
  List<String> _filteredLigands = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLigands();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLigands() async {
    final ids = await loadLigandIds();
    setState(() {
      _allLigands = ids;
      _filteredLigands = ids;
      _isLoading = false;
    });
  }

  void _filterLigands(String query) {
    setState(() {
      _filteredLigands = _allLigands
          .where((id) => id.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  Widget _buildListArea() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF5DCAA5)),
      );
    }

    if (_filteredLigands.isEmpty || _allLigands.isEmpty) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: Color(0xFF0F1526),
        ),
        child: Padding(
          padding: const EdgeInsets.all(22.0),
          child: Center(
            child: DottedBorder(
              options: RoundedRectDottedBorderOptions(
                color: Color(0xFF00C8B1),
                strokeWidth: 1,
                dashPattern: const [5, 3],
                radius: const Radius.circular(14),
              ),
              child: Container(
                height: 80,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0x1F00C8B1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: 20, top: 8),
                      child: Icon(
                        Icons.scatter_plot,
                        color: Color(0xFF00C8B1),
                        size: 35,
                      ),
                    ),
                    Center(
                        child: Text(
                      'No ligands matched your search.',
                      style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF7A93B5)),
                    ))
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: _filteredLigands.length,
      itemBuilder: (context, index) {
        final ligandId = _filteredLigands[index];
        return Container(
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Color(0xFF1E2D46), width: 0.5),
            ),
          ),
          child: ListTile(
            tileColor: Color(0xFF0F1526),
            leading: Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: const Color(0xFF152238),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Image.asset(
                'assets/images/ligandLogo.png',
                width: 35,
                height: 35,
                fit: BoxFit.cover,
              ),
            ),
            title: Text(
              ligandId,
              style: GoogleFonts.jetBrainsMono(
                color: const Color(0xFF5DCAA5),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              color: Color(0xFF3C526E),
              size: 20,
            ),
            onTap: () {
              // Navigate to the ProteinViewer screen with the selected ligandId
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProteinViewer(ligandId: ligandId),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF030609),
      body: SafeArea(
          child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 150),
            child: _buildListArea(),
          ),
          Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                color: const Color(0xFF030609),
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ligands',
                                style: GoogleFonts.inter(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'RCSB Protein Data Bank',
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 12,
                                  color: const Color(0xFF7A93B5),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F1526),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.menu,
                              color: Color(0xFF6B84A6),
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: _searchController,
                        cursorColor: const Color(0xFF364D6A),
                        cursorHeight: 15,
                        onChanged: _filterLigands,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(
                            Icons.search,
                            color: Color(0xFF364D6A),
                            size: 20,
                          ),
                          filled: true,
                          fillColor: const Color(0xFF0F1526),
                          hintText: 'Search ligands...',
                          hintStyle: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF364D6A),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: Color(0xFF1E2D46)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                                color: Color(0xFF00C8B1), width: 1),
                          ),
                        ),
                      ),
                    ]),
                  ],
                ),
              ))
        ],
      )),
    );
  }
}
