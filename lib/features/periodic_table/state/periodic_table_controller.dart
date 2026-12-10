import 'package:flutter/foundation.dart';
import '../../../chemistry/models/chemical_element.dart';
import '../data/periodic_table_repository.dart';

class PeriodicTableController extends ChangeNotifier {
  final PeriodicTableRepository _repository = PeriodicTableRepository();

  List<ChemicalElement> _elements = [];
  String _searchQuery = '';
  String? _selectedCategory;

  ChemicalElement? _selectedElement;

  PeriodicTableController() {
    _loadData();
  }

  void _loadData() {
    _applyFilters();
  }

  List<ChemicalElement> get elements => _elements;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  ChemicalElement? get selectedElement => _selectedElement;

  List<String> get availableCategories => _repository.getAllCategories();

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void setCategory(String? category) {
    _selectedCategory = category;
    _applyFilters();
  }

  void selectElement(ChemicalElement? element) {
    _selectedElement = element;
    notifyListeners();
  }

  void _applyFilters() {
    List<ChemicalElement> results = _repository.search(_searchQuery);

    if (_selectedCategory != null) {
      results = results.where((e) => e.category == _selectedCategory).toList();
    }

    _elements = results;
    notifyListeners();
  }
}
