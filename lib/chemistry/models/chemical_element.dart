class ChemicalElement {
  final String symbol;
  final String? name;
  final int? atomicNumber;
  final double? atomicMass;
  final int? group;
  final int? period;
  final String? category;

  const ChemicalElement(
    this.symbol, {
    this.name,
    this.atomicNumber,
    this.atomicMass,
    this.group,
    this.period,
    this.category,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChemicalElement &&
          runtimeType == other.runtimeType &&
          symbol == other.symbol;

  @override
  int get hashCode => symbol.hashCode;

  @override
  String toString() => symbol;
}
