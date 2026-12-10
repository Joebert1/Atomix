import '../models/helper_entry.dart';

class HelperKnowledge {
  static const List<HelperEntry> entries = [
    HelperEntry(
      id: 'chemical_equation',
      question: 'What is a chemical equation?',
      keywords: ['chemical', 'equation', 'what', 'definition'],
      answer:
          'A chemical equation is a written representation of a chemical reaction. It shows the reactants on the left side and the products on the right side, separated by an arrow.',
    ),
    HelperEntry(
      id: 'reactant',
      question: 'What is a reactant?',
      keywords: ['reactant', 'reactants', 'left side', 'start'],
      answer:
          'Reactants are the starting substances in a chemical reaction. They are found on the left side of the arrow in a chemical equation.',
    ),
    HelperEntry(
      id: 'product',
      question: 'What is a product?',
      keywords: ['product', 'products', 'right side', 'end'],
      answer:
          'Products are the substances formed as a result of a chemical reaction. They are found on the right side of the arrow in a chemical equation.',
    ),
    HelperEntry(
      id: 'coefficient',
      question: 'What is a coefficient?',
      keywords: ['coefficient', 'coefficients', 'big number', 'front number'],
      answer:
          'A coefficient is the large number placed in front of a chemical formula. It tells you how many molecules (or moles) of that substance are involved in the reaction. You can change coefficients to balance an equation.',
    ),
    HelperEntry(
      id: 'subscript',
      question: 'What is a subscript?',
      keywords: ['subscript', 'subscripts', 'small number', 'bottom number'],
      answer:
          'A subscript is the small number written below and to the right of an element\'s symbol. It tells you how many atoms of that specific element are in one molecule. You cannot change subscripts when balancing!',
    ),
    HelperEntry(
      id: 'count_atoms',
      question: 'How do I count atoms?',
      keywords: ['count', 'atoms', 'counting', 'how many', 'total'],
      answer:
          'To count atoms, multiply the coefficient (the big number in front) by the subscript (the small number after the element). If there is no coefficient or subscript, assume it is 1.',
    ),
    HelperEntry(
      id: 'change_subscripts',
      question: 'Why can\'t I change subscripts?',
      keywords: ['change', 'subscript', 'subscripts', 'why', 'modify'],
      answer:
          'Changing a subscript changes the actual chemical identity of the substance. For example, H2O is water, but H2O2 is hydrogen peroxide. You can only change coefficients (the amount of molecules) to balance an equation.',
    ),
    HelperEntry(
      id: 'conservation_of_mass',
      question: 'What is the law of conservation of mass?',
      keywords: ['conservation', 'mass', 'law', 'balance', 'why balance'],
      answer:
          'The Law of Conservation of Mass states that matter cannot be created or destroyed. In chemistry, this means the number of atoms of each element must be exactly the same on both the reactant (left) and product (right) sides.',
    ),
  ];
}
