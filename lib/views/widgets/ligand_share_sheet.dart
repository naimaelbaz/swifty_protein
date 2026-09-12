import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_colors.dart'; 

enum ShareFormat { png, jpeg, cif }

class LigandShareSheet extends StatefulWidget {
  final String ligandId;
  final Function(ShareFormat) onFormatSelected;

  const LigandShareSheet({
    super.key,
    required this.ligandId,
    required this.onFormatSelected,
  });

  static Future<void> show(
    BuildContext context,
    String ligandId,
    Function(ShareFormat) onFormatSelected,
  ) {
    final colors = Theme.of(context).extension<AppColors>()!;
    
    return showModalBottomSheet(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => LigandShareSheet(
        ligandId: ligandId,
        onFormatSelected: onFormatSelected,
      ),
    );
  }

  @override
  State<LigandShareSheet> createState() => _LigandShareSheetState();
}

class _LigandShareSheetState extends State<LigandShareSheet> {
  ShareFormat _selectedFormat = ShareFormat.png;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Share Ligand: ${widget.ligandId}',
            style: GoogleFonts.inter(
              color: colors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Select the file format you want to share:',
            style: GoogleFonts.inter(
              color: colors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          _buildRadioTile(
            colors: colors,
            title: 'PNG Image (.png)',
            subtitle: 'High quality 3D render snapshot',
            value: ShareFormat.png,
            icon: Icons.image_rounded,
          ),
          _buildRadioTile(
            colors: colors,
            title: 'JPEG Image (.jpeg)',
            subtitle: 'Compressed 3D render snapshot',
            value: ShareFormat.jpeg,
            icon: Icons.hide_image_rounded,
          ),
          _buildRadioTile(
            colors: colors,
            title: '3D Model Data (.cif)',
            subtitle: 'Raw atomic coordinates & bond file',
            value: ShareFormat.cif,
            icon: Icons.folder_zip_rounded,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.accent,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                widget.onFormatSelected(_selectedFormat);
              },
              child: Text(
                'Share File',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioTile({
    required AppColors colors,
    required String title,
    required String subtitle,
    required ShareFormat value,
    required IconData icon,
  }) {
    final isSelected = _selectedFormat == value;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected ? colors.fillColor : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? colors.accent : colors.border,
        ),
      ),
      child: RadioListTile<ShareFormat>(
        value: value,
        groupValue: _selectedFormat,
        onChanged: (val) {
          if (val != null) setState(() => _selectedFormat = val);
        },
        activeColor: colors.accent,
        secondary: Icon(
          icon,
          color: isSelected ? colors.accent : colors.textSecondary,
        ),
        title: Text(
          title,
          style: GoogleFonts.inter(
            color: colors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.inter(
            color: colors.textSecondary,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}