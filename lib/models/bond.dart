enum BondOrder {
  single,
  double_,
  triple,
  aromatic;

  int get value {
    switch (this) {
      case BondOrder.double_:
        return 2;
      case BondOrder.triple:
        return 3;
      case BondOrder.aromatic:
        return 1; // 3Dmol treats aromatic single/delocalized bonds as order 1
      case BondOrder.single:
      default:
        return 1;
    }
  }
}

class Bond {
  final String atom1;
  final String atom2;
  final BondOrder order;
  final double? length;

  Bond({
    required this.atom1,
    required this.atom2,
    required this.order,
    this.length,
  });

  static BondOrder parseOrder(String raw) {
    switch (raw.toUpperCase()) {
      case 'DOUB':
      case 'DOUBLE':
      case '2':
        return BondOrder.double_;
      case 'TRIP':
      case 'TRIPLE':
      case '3':
        return BondOrder.triple;
      case 'AROM':
      case 'AROMATIC':
        return BondOrder.aromatic;
      case 'SING':
      case 'SINGLE':
      case '1':
      default:
        return BondOrder.single;
    }
  }

  factory Bond.fromJson(Map<String, dynamic> json) {
    return Bond(
      atom1: json['atom1'] as String? ?? '',
      atom2: json['atom2'] as String? ?? '',
      order: json['order'] is int
          ? json['order']
          : int.tryParse(json['order']?.toString() ?? '1') ?? 1,
      length: double.tryParse(json['length']?.toString() ?? '0') ?? 0.0,
    );
  }

  // static BondOrder _parseBondOrder(dynamic value) {
  //   if (value is int) {
  //     switch (value) {
  //       case 2:
  //         return BondOrder.double_;
  //       case 3:
  //         return BondOrder.triple;
  //       case 1:
  //       default:
  //         return BondOrder.single;
  //     }
  //   } else if (value is String) {
  //     switch (value.toLowerCase()) {
  //       case '2':
  //       case 'double':
  //         return BondOrder.double_;
  //       case '3':
  //       case 'triple':
  //         return BondOrder.triple;
  //       case '1':
  //       case 'single':
  //       default:
  //         return BondOrder.single;
  //     }
  //   }
  //   return BondOrder.single;
  // }

  Map<String, dynamic> toJson() => {
        'atom1': atom1,
        'atom2': atom2,
        'order': order.value,
      };
}
