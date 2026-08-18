import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/favorites_service.dart';
import 'package:dotted_border/dotted_border.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<String> _favoritesLigands = [];
  List<String> _filteredFavLigands = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavLigand();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadFavLigand() async {
    // final fav = await FavoritesService.getFavorites();
    final fav = [
      '1B0',
      '1C5',
      '1CO',
      '1CY',
      '1E2',
      '1H2',
      '1H3',
      '1CO',
      '1CY',
      '1E2',
      '1H2',
      '1H3',
      '1CO',
      '1CY',
      '1E2',
      '1H2',
      '1H3',
      '1CO',
      '1CY',
      '1E2',
      '1H2',
      '1H3',
      '1CO',
      '1CY',
      '1E2',
      '1H2',
      '1H3'
    ];
    print(fav);
    setState(() {
      _favoritesLigands = fav;
      _filteredFavLigands = fav;
      _isLoading = false;
    });
  }

  void _filterLigands(String query) {
    setState(() {
      _filteredFavLigands = _favoritesLigands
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

    if (_filteredFavLigands.isEmpty || _favoritesLigands.isEmpty) {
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
                  // mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(left: 20, top: 8),
                      child: Icon(
                        _favoritesLigands.isEmpty
                            ? Icons.star_border_rounded
                            : Icons.scatter_plot,
                        color: Color(0xFF00C8B1),
                        size: 35,
                      ),
                    ),
                    Center(
                        child: Text(
                      _favoritesLigands.isEmpty
                          ? 'Tap ★ on any ligand to save it here'
                          : 'No ligands matched your search.',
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
      itemCount: _filteredFavLigands.length,
      itemBuilder: (context, index) {
        final ligandId = _filteredFavLigands[index];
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
              Icons.star_rounded,
              color: Color(0xFFEF9F27),
              size: 24,
            ),
            onTap: () {
              // TODO: navigate to the protein detail / 3D view screen,
              // passing ligandId
            },
          ),
        );
      },
    );
  }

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
                                      'Favorites',
                                      style: GoogleFonts.inter(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      '${_favoritesLigands.length} saved ${_favoritesLigands.length == 1 ? 'ligand' : 'ligands'}',
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 12,
                                        color: const Color(0xFF7A93B5),
                                      ),
                                    ),
                                  ],
                                ),
                                Icon(
                                  Icons.star_rounded,
                                  color: Color(0xFFEF9F27),
                                  size: 35,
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
                                  borderSide: const BorderSide(
                                      color: Color(0xFF1E2D46)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                      color: Color(0xFF00C8B1), width: 1),
                                ),
                              ),
                            ),
                          ]),
                      ])),
            ),
          ],
        ),
      ),
    );
  }
}
