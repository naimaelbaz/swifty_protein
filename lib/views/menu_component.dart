import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'search_screen.dart';
import 'favorites_screen.dart';
import 'settings_screen.dart';
import 'comparision_screen.dart';
import '../theme/app_colors.dart';


class NavigationScreen extends StatefulWidget{
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen>{
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    SearchScreen(),
    FavoritesScreen(),
    ComparisionScreen(),
    SettingsScreen()
  ];

  Widget _buildNavItem(IconData icon, String label, int index){
    final colors = Theme.of(context).extension<AppColors>()!;
    final isActive = _selectedIndex == index;
    final color = isActive ? colors.accent : colors.secondary;

    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 2),
          Text(label, style: GoogleFonts.inter(color: color, fontSize: 10, fontWeight: FontWeight.w400)),
        ],
      ),
    );
  }
@override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: SizedBox(
        height: 65, 
        child: Align(
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              width: double.infinity,
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  top: BorderSide(
                    color: colors.border,
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(Icons.scatter_plot, 'Ligands', 0),
                  _buildNavItem(Icons.star_border, 'Favorites', 1),
                  _buildNavItem(Icons.view_column, 'Compare', 2),
                  _buildNavItem(Icons.settings, 'Settings', 3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}