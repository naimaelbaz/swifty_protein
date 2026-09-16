import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/ligand_repository.dart';
import 'protein_comparison_view.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/app_colors.dart';

class ComparisionScreen extends StatefulWidget {
  const ComparisionScreen({super.key});

  @override
  State<ComparisionScreen> createState() => _ComparisionScreenState();
}

class _ComparisionScreenState extends State<ComparisionScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<String> _allLigands = [];
  List<String> _filteredLigands = [];
  bool _isLoading = true;
  Set<String> _selectedIds = {};

  @override
  void initState() {
    print(
        '=============> Current UID: ${FirebaseAuth.instance.currentUser?.uid}');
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

  Widget _buildListArea(AppColors colors) {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(color: colors.accent),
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
                      padding: EdgeInsets.only(left: 20, top: 8),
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
      itemCount: _filteredLigands.length,
      itemBuilder: (context, index) {
        final ligandId = _filteredLigands[index];
        final isSelected = _selectedIds.contains(ligandId);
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
                  border: Border.all(color: colors.border, width: 1)),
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
            trailing: isSelected
                ? Icon(
                    Icons.check_rounded,
                    color: Color(0xFF00C8B1),
                  )
                : null,
            onTap: () {
              setState(() {
                if (_selectedIds.contains(ligandId)) {
                  _selectedIds.remove(ligandId);
                } else if (_selectedIds.length < 2) {
                  _selectedIds.add(ligandId);
                }
              });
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
      floatingActionButton: _selectedIds.length == 2 ? SizedBox(
        height: 48,
        child: FloatingActionButton.extended(
          onPressed: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProteinComparisonView(
                    ligandId1: _selectedIds.elementAt(0),
                    ligandId2: _selectedIds.elementAt(1),
                  ),
                ),
              );
          },
          backgroundColor: colors.accent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          extendedPadding: const EdgeInsets.symmetric(horizontal: 10),
          icon: const Icon(Icons.compare_arrows_rounded, color: Colors.white),
          label: Text(
            'Compare',
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ) : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                Container(
                  color: colors.background,
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Compare',
                                style: GoogleFonts.inter(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  color: colors.textPrimary,
                                ),
                              ),
                              Text(
                                _selectedIds.isEmpty
                                    ? 'Select 2 ligands to compare'
                                    : _selectedIds.length == 1
                                        ? '1 of 2 ligands selected'
                                        : 'Ready to compare (2/2)',
                                style: GoogleFonts.jetBrainsMono(
                                  fontSize: 12,
                                  color: _selectedIds.length == 2
                                      ? colors.accent
                                      : colors.textSecondary,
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
                            borderSide: BorderSide(color: colors.accent, width: 1),
                          ),
                        ),
                      ),
                      if (_selectedIds.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: _selectedIds
                              .map((id) => Padding(
                                    padding: const EdgeInsets.only(right: 10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: colors.surface,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: colors.border),
                                      ),
                                      child: Text(
                                        id,
                                        style: GoogleFonts.jetBrainsMono(
                                          color: colors.textPrimary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: _buildListArea(colors),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
