import 'package:flutter/foundation.dart';

import '../models/category_model.dart';
import '../repositories/category_repository.dart';

class CategoryProvider extends ChangeNotifier {
  CategoryProvider({required CategoryRepository repository})
      : _repository = repository;

  final CategoryRepository _repository;

  final List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CategoryModel> get categories => List.unmodifiable(_categories);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> initialize() async {
    if (_categories.isNotEmpty) {
      return;
    }

    await loadCategories();
  }

  CategoryModel? findById(int categoryId) {
    for (final category in _categories) {
      if (category.id == categoryId) {
        return category;
      }
    }

    return null;
  }

  Future<void> loadCategories() async {
    _setLoading(true);

    try {
      _categories
        ..clear()
        ..addAll(await _repository.getAll());
      _errorMessage = null;
    } catch (error) {
      _errorMessage = 'Nao foi possivel carregar as categorias.';
    } finally {
      _setLoading(false);
    }
  }

  Future<CategoryModel?> createCategory({
    required String name,
    required int colorValue,
    String? imagePath,
  }) async {
    try {
      final created = await _repository.insert(
        CategoryModel(
          name: name,
          colorValue: colorValue,
          imagePath: imagePath,
        ),
      );

      _categories.add(created);
      _categories.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      _errorMessage = null;
      notifyListeners();

      return created;
    } catch (error) {
      _errorMessage = 'Nao foi possivel criar a categoria.';
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateCategory(CategoryModel category) async {
    try {
      await _repository.update(category);
      final index = _categories.indexWhere((item) => item.id == category.id);

      if (index != -1) {
        _categories[index] = category;
        _categories.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      }

      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (error) {
      _errorMessage = 'Nao foi possivel atualizar a categoria.';
      notifyListeners();
      return false;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
