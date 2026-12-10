import '../../../chemistry/models/chemical_element.dart';
import 'elements_data.dart';

class PeriodicTableRepository {
  List<ChemicalElement> getAllElements() {
    return allElements;
  }

  ChemicalElement? getByAtomicNumber(int atomicNumber) {
    try {
      return allElements.firstWhere((e) => e.atomicNumber == atomicNumber);
    } catch (_) {
      return null;
    }
  }

  ChemicalElement? getBySymbol(String symbol) {
    final lowerSymbol = symbol.toLowerCase();
    try {
      return allElements.firstWhere(
        (e) => e.symbol.toLowerCase() == lowerSymbol,
      );
    } catch (_) {
      return null;
    }
  }

  ChemicalElement? getByName(String name) {
    final lowerName = name.toLowerCase();
    try {
      return allElements.firstWhere((e) => e.name?.toLowerCase() == lowerName);
    } catch (_) {
      return null;
    }
  }

  List<ChemicalElement> search(String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return allElements;

    return allElements.where((e) {
      final matchName = e.name?.toLowerCase().contains(q) ?? false;
      final matchSymbol = e.symbol.toLowerCase().contains(q);
      final matchNumber = e.atomicNumber?.toString() == q;
      return matchName || matchSymbol || matchNumber;
    }).toList();
  }

  List<String> getAllCategories() {
    final categories = allElements
        .map((e) => e.category)
        .whereType<String>()
        .toSet()
        .toList();
    categories.sort();
    return categories;
  }
}
