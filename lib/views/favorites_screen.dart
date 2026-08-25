import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/favorites_service.dart';
import 'package:dotted_border/dotted_border.dart';
import '../theme/app_colors.dart';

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
    final fav = await FavoritesService.getFavorites();
    // final fav = [
    //   '1B0',
    //   '1C5',
    //   '1CO',
    //   '1CY',
    //   '1E2',
    //   '1H2',
    //   '1H3',
    //   '1CO',
    //   '1CY',
    //   '1E2',
    //   '1H2',
    //   '1H3',
    //   '1CO',
    //   '1CY',
    //   '1E2',
    //   '1H2',
    //   '1H3',
    //   '1CO',
    //   '1CY',
    //   '1E2',
    //   '1H2',
    //   '1H3',
    //   '1CO',
    //   '1CY',
    //   '1E2',
    //   '1H2',
    //   '1H3'
    // ];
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

  Widget _buildListArea(AppColors colors) {
    if (_isLoading) {
      return  Center(
        child: CircularProgressIndicator(color: colors.accent),
      );
    }

    if (_filteredFavLigands.isEmpty || _favoritesLigands.isEmpty) {
      return Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: colors.surface,
        ),
        child: Padding(
          padding: const EdgeInsets.all(22.0),
          child: Center(
            child: DottedBorder(
              options: RoundedRectDottedBorderOptions(
                color: colors.accent,
                strokeWidth: 1,
                dashPattern: const [5, 3],
                radius: const Radius.circular(14),
              ),
              child: Container(
                height: 80,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: colors.transparent),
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
                        color: colors.accent,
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
                          color: colors.textSecondary),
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
          decoration:  BoxDecoration(
            border: Border(
              bottom: BorderSide(color: colors.border, width: 0.5),
            ),
          ),
          child: ListTile(
            tileColor: colors.surface,
            leading: Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: colors.transparent),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colors.border, width: 1)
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
                color: colors.accent,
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
  final colors = Theme.of(context).extension<AppColors>()!;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 150),
              child: _buildListArea(colors),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                  color: colors.background,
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
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      '${_favoritesLigands.length} saved ${_favoritesLigands.length == 1 ? 'ligand' : 'ligands'}',
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 12,
                                        color: colors.textSecondary,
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
                              cursorColor: colors.secondary,
                              cursorHeight: 15,
                              onChanged: _filterLigands,
                              style: TextStyle(color: colors.textPrimary),
                              decoration: InputDecoration(
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: colors.secondary,
                                  size: 20,
                                ),
                                filled: true,
                                fillColor: colors.surface,
                                hintText: 'Search ligands...',
                                hintStyle: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: colors.secondary,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                      color: colors.border),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                      color: colors.accent, width: 1),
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
