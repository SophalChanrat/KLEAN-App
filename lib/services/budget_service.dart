import 'package:shared_preferences/shared_preferences.dart';

class BudgetService {
  static const String _budgetStorageKey = 'explore_budget_amount';

  Future<double?> getBudget() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();

    final value = prefs.getDouble(_budgetStorageKey);
    if (value == null || !value.isFinite || value < 0) {
      return null;
    }

    return value;
  }

  Future<void> setBudget(double value) async {
    if (!value.isFinite || value < 0) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_budgetStorageKey, value);
  }

  Future<void> clearBudget() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_budgetStorageKey);
  }
}
