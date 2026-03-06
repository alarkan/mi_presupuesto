import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../database/database_helper.dart';

class TransactionProvider with ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _filterCategory;
  String? _filterType;
  DateTimeRange? _filterDateRange;

  List<Transaction> get transactions => _filteredTransactions;
  bool get isLoading => _isLoading;
  String? get filterCategory => _filterCategory;
  String? get filterType => _filterType;
  DateTimeRange? get filterDateRange => _filterDateRange;

  List<Transaction> get _filteredTransactions {
    List<Transaction> filtered = List.from(_transactions);

    if (_filterType != null) {
      filtered = filtered.where((t) => t.type == _filterType).toList();
    }

    if (_filterCategory != null) {
      final categoryId = int.tryParse(_filterCategory!);
      if (categoryId != null) {
        filtered = filtered.where((t) => t.categoryId == categoryId).toList();
      }
    }

    if (_filterDateRange != null) {
      filtered = filtered.where((t) {
        return t.date.isAfter(
              _filterDateRange!.start.subtract(const Duration(days: 1)),
            ) &&
            t.date.isBefore(_filterDateRange!.end.add(const Duration(days: 1)));
      }).toList();
    }

    return filtered;
  }

  List<Transaction> get gastos =>
      _transactions.where((t) => t.type == 'gasto').toList();

  List<Transaction> get ingresos =>
      _transactions.where((t) => t.type == 'ingreso').toList();

  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();

    try {
      _transactions = await _db.getAllTransactions();
    } catch (e) {
      debugPrint('Error cargando transacciones: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    try {
      await _db.insertTransaction(transaction);
      await loadTransactions();
    } catch (e) {
      debugPrint('Error agregando transacción: $e');
      rethrow;
    }
  }

  Future<void> updateTransaction(Transaction transaction) async {
    try {
      await _db.updateTransaction(transaction);
      await loadTransactions();
    } catch (e) {
      debugPrint('Error actualizando transacción: $e');
      rethrow;
    }
  }

  Future<void> deleteTransaction(int id) async {
    try {
      await _db.deleteTransaction(id);
      await loadTransactions();
    } catch (e) {
      debugPrint('Error eliminando transacción: $e');
      rethrow;
    }
  }

  void setFilterCategory(String? categoryId) {
    _filterCategory = categoryId;
    notifyListeners();
  }

  void setFilterType(String? type) {
    _filterType = type;
    notifyListeners();
  }

  void setFilterDateRange(DateTimeRange? range) {
    _filterDateRange = range;
    notifyListeners();
  }

  void clearFilters() {
    _filterCategory = null;
    _filterType = null;
    _filterDateRange = null;
    notifyListeners();
  }

  Future<double> getTotalByType(
    String type, {
    DateTime? start,
    DateTime? end,
  }) async {
    try {
      return await _db.getTotalByType(type, start: start, end: end);
    } catch (e) {
      debugPrint('Error obteniendo total por tipo: $e');
      return 0.0;
    }
  }

  Future<List<Transaction>> getTransactionsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    try {
      return await _db.getTransactionsByDateRange(start, end);
    } catch (e) {
      debugPrint('Error obteniendo transacciones por rango de fechas: $e');
      return [];
    }
  }
}
