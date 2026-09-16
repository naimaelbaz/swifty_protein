import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/ligand_repository.dart';
import 'protein_viewer.dart';
import '../services/favorites_service.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_colors.dart';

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
  bool _hasError = false;
  Set<String> _favoriteIds = {};

  @override
  void initState() {
    print('=============> Current UID: ${FirebaseAuth.instance.currentUser?.uid}');
    super.initState();
    _loadLigands();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadLigands() async {
    try {
      final results = await Future.wait([
        loadLigandIds(),
        FavoritesService.getFavorites(),
      ]).timeout(const Duration(seconds: 5));

      final ids = results[0] ;
      final favorites = results[1];

      if (!mounted) return;
      setState(() {
        _allLigands = ids;
        _filteredLigands = ids;
        _favoriteIds = favorites.toSet();
        _isLoading = false;
        _hasError = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  void _filterLigands(String query) {
    setState(() {
      _filteredLigands = _allLigands
          .where((id) => id.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  Widget _buildListArea(AppColors colors) {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(color: colors.accent),
      );
    }

    if (_hasError) {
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 20, top: 8),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        color: colors.accent,
                        size: 35,
                      ),
                    ),
                    Center(
                      child: Text(
                        'Problem loading ligands. Please try again.',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (_filteredLigands.isEmpty || _allLigands.isEmpty) {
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 20, top: 8),
                      child: Icon(
                        Icons.scatter_plot,
                        color: colors.accent,
                        size: 35,
                      ),
                    ),
                    Center(
                      child: Text(
                        'No ligands matched your search.',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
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
        final isFavorite = _favoriteIds.contains(ligandId);
        return Container(
          decoration: BoxDecoration(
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
                border: Border.all(color: colors.border, width: 1),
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
            trailing: IconButton(
              icon: Icon(
                isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                color: isFavorite ? const Color(0xFFEF9F27) : colors.secondary,
              ),
              onPressed: () {
                setState(() {
                  if (_favoriteIds.contains(ligandId)) {
                    _favoriteIds.remove(ligandId);
                  } else {
                    _favoriteIds.add(ligandId);
                  }
                });
                FavoritesService.toggleFavorite(ligandId);
              },
            ),
            onTap: () {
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
    final colors = Theme.of(context).extension<AppColors>()!;
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Padding(
                  padding: const EdgeInsets.only(top: 165),
                  child: _buildListArea(colors),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                color: colors.background,
                padding: const EdgeInsets.all(15.0),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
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
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      'RCSB Protein Data Bank',
                                      style: GoogleFonts.jetBrainsMono(
                                        fontSize: 12,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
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
                                  borderSide: BorderSide(color: colors.border),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: colors.accent,
                                    width: 1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}