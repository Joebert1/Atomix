class ReactionMatchPair {
  final int id;
  final String reactantsStr;
  final String productsStr;

  ReactionMatchPair({
    required this.id,
    required this.reactantsStr,
    required this.productsStr,
  });
}

class ReactionMatchRepository {
  static List<ReactionMatchPair> getPairs() {
    return [
      ReactionMatchPair(id: 1, reactantsStr: 'H2 + O2', productsStr: 'H2O'),
      ReactionMatchPair(id: 2, reactantsStr: 'Na + Cl2', productsStr: 'NaCl'),
      ReactionMatchPair(
        id: 3,
        reactantsStr: 'CH4 + O2',
        productsStr: 'CO2 + H2O',
      ),
      ReactionMatchPair(id: 4, reactantsStr: 'N2 + H2', productsStr: 'NH3'),
      ReactionMatchPair(id: 5, reactantsStr: 'Fe + O2', productsStr: 'Fe2O3'),
      ReactionMatchPair(
        id: 6,
        reactantsStr: 'Ca + H2O',
        productsStr: 'Ca(OH)2 + H2',
      ),
    ];
  }
}
