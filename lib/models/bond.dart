enum BondOrder { single, double_, triple, aromatic }

class Bond {
  final String atom1;
  final String atom2;
  final BondOrder order;

  Bond({
    required this.atom1,
    required this.atom2,
    required this.order});

  static BondOrder parseOrder(String raw) {
    switch (raw) {
      case 'DOUB':
        return BondOrder.double_;
      case 'TRIP':
        return BondOrder.triple;
      case 'AROM':
        return BondOrder.aromatic;
      case 'SING':
      default:
        return BondOrder.single;
    }
  }
}
