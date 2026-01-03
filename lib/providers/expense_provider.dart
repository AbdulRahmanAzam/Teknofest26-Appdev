import 'package:flutter/foundation.dart' hide Category;
import 'package:hackathon/models/expense.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ExpenseProvider with ChangeNotifier {
  late Box<Expense> _expenseBox;
  List<Expense> _expenses = [];
  DateTime _selectedMonth = DateTime.now();
  String _searchQuery = '';
  Category?  _filterCategory;

  ExpenseProvider() {
    _expenseBox = Hive.box<Expense>('expenses');
    _loadExpenses();
  }

  List<Expense> get expenses => _getFilteredExpenses();
  List<Expense> get allExpenses => _expenses;
  DateTime get selectedMonth => _selectedMonth;
  String get searchQuery => _searchQuery;
  Category? get filterCategory => _filterCategory;

  List<Expense> _getFilteredExpenses() {
    var filtered = _expenses. where((e) {
      final inMonth = e.date.year == _selectedMonth.year &&
          e.date.month == _selectedMonth.month;
      final matchesSearch = _searchQuery.isEmpty ||
          e.title.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory =
          _filterCategory == null || e.category == _filterCategory;
      return inMonth && matchesSearch && matchesCategory;
    }).toList();
    filtered.sort((a, b) => b.date.compareTo(a. date));
    return filtered;
  }

  void _loadExpenses() {
    _expenses = _expenseBox.values.toList();
    notifyListeners();
  }

  double get totalExpenses {
    return expenses.fold(0.0, (sum, e) => sum + e.amount);
  }

  Map<Category, double> get categoryTotals {
    Map<Category, double> totals = {};
    for (var category in Category.values) {
      totals[category] = expenses
          .where((e) => e.category == category)
          .fold(0.0, (sum, e) => sum + e.amount);
    }
    return totals;
  }

  Future<void> addExpense(Expense expense) async {
    await _expenseBox.put(expense.id, expense);
    _expenses.add(expense);
    notifyListeners();
  }

  Future<void> updateExpense(Expense expense) async {
    await _expenseBox.put(expense.id, expense);
    final index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index != -1) {
      _expenses[index] = expense;
    }
    notifyListeners();
  }

  Future<void> deleteExpense(String id) async {
    await _expenseBox.delete(id);
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void setSelectedMonth(DateTime month) {
    _selectedMonth = month;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilterCategory(Category? category) {
    _filterCategory = category;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _filterCategory = null;
    notifyListeners();
  }
}