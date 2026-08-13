class BondData {
  final String atom1;
  final String atom2;
  final int order; // Ensure this is strictly typed as int
  final double? length;

  BondData({
    required this.atom1,
    required this.atom2,
    required this.order,
    this.length,
  });

  factory BondData.fromJson(Map<String, dynamic> json) {
    return BondData(
      atom1: json['atom1'] as String? ?? '',
      atom2: json['atom2'] as String? ?? '',
      // Safely parse order regardless of whether JS sends an int or string
      order: json['order'] is int
          ? json['order'] as int
          : int.tryParse(json['order']?.toString() ?? '1') ?? 1,
      // Safely parse length from num or String
      length: json['length'] is num
          ? (json['length'] as num).toDouble()
          : double.tryParse(json['length']?.toString() ?? ''),
    );
  }
}