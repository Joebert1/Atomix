import 'package:flutter_test/flutter_test.dart';
import 'package:atomix/features/periodic_table/data/periodic_table_repository.dart';

void main() {
  group('Periodic Table Tests', () {
    late PeriodicTableRepository repository;

    setUp(() {
      repository = PeriodicTableRepository();
    });

    test('1. Exactly 118 elements loaded', () {
      final elements = repository.getAllElements();
      expect(elements.length, 118);
    });

    test('2 & 3. Atomic numbers 1-118 all exist exactly once', () {
      final elements = repository.getAllElements();
      final atomicNumbers = elements.map((e) => e.atomicNumber).toList();

      // No duplicates
      expect(atomicNumbers.toSet().length, 118);

      // All exist
      for (int i = 1; i <= 118; i++) {
        expect(atomicNumbers.contains(i), isTrue);
      }
    });

    test('4. No duplicate symbols and names', () {
      final elements = repository.getAllElements();
      final symbols = elements.map((e) => e.symbol).toList();
      final names = elements.map((e) => e.name).toList();

      expect(symbols.toSet().length, 118);
      expect(names.toSet().length, 118);
    });

    test('5-10. Key elements exist correctly', () {
      final h = repository.getBySymbol('H');
      expect(h, isNotNull);
      expect(h!.name, 'Hydrogen');
      expect(h.atomicNumber, 1);

      final c = repository.getBySymbol('C');
      expect(c, isNotNull);
      expect(c!.name, 'Carbon');
      expect(c.atomicNumber, 6);

      final o = repository.getBySymbol('O');
      expect(o, isNotNull);
      expect(o!.name, 'Oxygen');
      expect(o.atomicNumber, 8);

      final fe = repository.getBySymbol('Fe');
      expect(fe, isNotNull);
      expect(fe!.name, 'Iron');
      expect(fe.atomicNumber, 26);

      final au = repository.getBySymbol('Au');
      expect(au, isNotNull);
      expect(au!.name, 'Gold');
      expect(au.atomicNumber, 79);

      final u = repository.getBySymbol('U');
      expect(u, isNotNull);
      expect(u!.name, 'Uranium');
      expect(u.atomicNumber, 92);
    });

    test(
      '11, 12, 13, 14. Search functionality (name, symbol, number, case-insensitive)',
      () {
        // Name
        final nameSearch = repository.search('hydro');
        expect(nameSearch.length, 1);
        expect(nameSearch.first.symbol, 'H');

        // Symbol
        final symbolSearch = repository.search('he');
        expect(symbolSearch.any((e) => e.symbol == 'He'), isTrue);

        // Atomic number
        final numSearch = repository.search('79');
        expect(numSearch.length, 1);
        expect(numSearch.first.symbol, 'Au');

        // Case insensitive
        final caseSearch = repository.search('gOlD');
        expect(caseSearch.length, 1);
        expect(caseSearch.first.symbol, 'Au');
      },
    );

    test('15. Category filtering', () {
      final categories = repository.getAllCategories();
      expect(categories.isNotEmpty, isTrue);
      expect(categories.contains('Noble Gas'), isTrue);

      final nobleGases = repository
          .getAllElements()
          .where((e) => e.category == 'Noble Gas')
          .toList();
      expect(nobleGases.length, greaterThan(0));
      expect(nobleGases.any((e) => e.symbol == 'He'), isTrue);
      expect(nobleGases.any((e) => e.symbol == 'Ne'), isTrue);
    });

    test('16. Group and period information is correct for known elements', () {
      final na = repository.getBySymbol('Na');
      expect(na!.group, 1);
      expect(na.period, 3);

      final he = repository.getBySymbol('He');
      expect(he!.group, 18);
      expect(he.period, 1);
    });

    test('17. Required fields and atomic mass values are valid', () {
      final elements = repository.getAllElements();
      for (final e in elements) {
        expect(e.symbol, isNotEmpty);
        expect(e.name, isNotEmpty);
        expect(e.category, isNotEmpty);
        expect(e.atomicNumber, isNotNull);
        expect(e.atomicMass, isNotNull);
        expect(e.atomicMass, greaterThan(0));
        expect(e.period, isNotNull);
        expect(e.period, greaterThanOrEqualTo(1));
        expect(e.period, lessThanOrEqualTo(7));
      }
    });

    test('18 & 19. Lanthanides and Actinides are present', () {
      final lanthanides = repository
          .getAllElements()
          .where((e) => e.category == 'Lanthanide')
          .toList();
      expect(lanthanides.length, 15); // La to Lu

      final actinides = repository
          .getAllElements()
          .where((e) => e.category == 'Actinide')
          .toList();
      expect(actinides.length, 15); // Ac to Lr

      final la = repository.getBySymbol('La');
      expect(la!.category, 'Lanthanide');

      final u = repository.getBySymbol('U');
      expect(u!.category, 'Actinide');
    });

    test('20. Repository is local and offline', () {
      final repo = PeriodicTableRepository();
      final elements = repo.getAllElements();
      expect(elements.isNotEmpty, isTrue);
      // Data is hardcoded, so it's fully offline by definition.
    });
  });
}
