import 'package:flutter/material.dart';
import '../models/category.dart';
import '../database/database_helper.dart';

class CategoryProvider with ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<Category> _categories = [];
  bool _isLoading = false;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;

  List<Category> get gastoCategories =>
      _categories.where((c) => c.type == 'gasto').toList();

  List<Category> get ingresoCategories =>
      _categories.where((c) => c.type == 'ingreso').toList();

  Future<void> loadCategories() async {
    _isLoading = true;
    notifyListeners();

    try {
      _categories = await _db.getAllCategories();
    } catch (e) {
      debugPrint('Error cargando categorías: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addCategory(Category category) async {
    try {
      await _db.insertCategory(category);
      await loadCategories();
    } catch (e) {
      debugPrint('Error agregando categoría: $e');
      rethrow;
    }
  }

  Future<void> updateCategory(Category category) async {
    try {
      await _db.updateCategory(category);
      await loadCategories();
    } catch (e) {
      debugPrint('Error actualizando categoría: $e');
      rethrow;
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      await _db.deleteCategory(id);
      await loadCategories();
    } catch (e) {
      debugPrint('Error eliminando categoría: $e');
      rethrow;
    }
  }

  Category? getCategoryById(int id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<double> getCategoryTotal(int categoryId, {DateTime? start, DateTime? end}) async {
    try {
      return await _db.getTotalByCategory(categoryId, start: start, end: end);
    } catch (e) {
      debugPrint('Error obteniendo total de categoría: $e');
      return 0.0;
    }
  }
}

