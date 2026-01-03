import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class BudgetProvider with ChangeNotifier {
  late Box _settingsBox;
  double _monthlyBudget = 0.0;
  double _dailyLimit = 0.0;

  BudgetProvider() {
    _settingsBox = Hive.box('settings');
    _loadBudget();
  }

  double get monthlyBudget => _monthlyBudget;
  double get dailyLimit => _dailyLimit;

  void _loadBudget() {
    // Handle potential type casting issues from Hive
    final budgetValue = _settingsBox. get('monthlyBudget');
    final dailyValue = _settingsBox.get('dailyLimit');
    
    if (budgetValue != null) {
      _monthlyBudget = (budgetValue is int) ? budgetValue.toDouble() : (budgetValue as double?) ?? 0.0;
    }
    
    if (dailyValue != null) {
      _dailyLimit = (dailyValue is int) ? dailyValue.toDouble() : (dailyValue as double?) ?? 0.0;
    }
    
    notifyListeners();
  }

  Future<void> setMonthlyBudget(double budget) async {
    _monthlyBudget = budget;
    await _settingsBox.put('monthlyBudget', budget);
    notifyListeners();
  }

  Future<void> setDailyLimit(double limit) async {
    _dailyLimit = limit;
    await _settingsBox.put('dailyLimit', limit);
    notifyListeners();
  }

  double getRemainingBudget(double totalExpenses) {
    return _monthlyBudget - totalExpenses;
  }

  bool isOverBudget(double totalExpenses) {
    return totalExpenses > _monthlyBudget && _monthlyBudget > 0;
  }
  
  // Force refresh from Hive
  void refresh() {
    _loadBudget();
  }
}