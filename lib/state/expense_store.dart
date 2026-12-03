import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense.dart';
import '../theme/app_theme.dart';

class ExpenseStore extends ChangeNotifier {
  static const _expensesKey = 'expense_note_items_v1';
  static const _currencyKey = 'expense_note_currency_v1';
  static const _themeModeKey = 'expense_note_theme_mode_v1';
  static const _paletteKey = 'expense_note_palette_v1';

  final List<Expense> _expenses = [];
  String _currencySymbol = '₹';
  ThemeMode _themeMode = ThemeMode.system;
  AppSeedPalette _palette = AppSeedPalette.electricViolet;
  bool _loaded = false;

  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  List<Expense> get expenses => List.unmodifiable(_expenses);
  String get currencySymbol => _currencySymbol;
  ThemeMode get themeMode => _themeMode;
  AppSeedPalette get palette => _palette;
  bool get isLoaded => _loaded;
  DateTime get selectedMonth => _selectedMonth;

  List<Expense> get monthExpenses {
    return _expenses.where((e) {
      return e.date.year == _selectedMonth.year &&
          e.date.month == _selectedMonth.month;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  double get monthTotal =>
      monthExpenses.fold(0.0, (sum, item) => sum + item.amount);

  double get dailyAverage {
    final items = monthExpenses;
    if (items.isEmpty) return 0;
    final now = DateTime.now();
    final isCurrentMonth =
        now.year == _selectedMonth.year && now.month == _selectedMonth.month;
    final days = isCurrentMonth
        ? now.day
        : DateUtils.getDaysInMonth(_selectedMonth.year, _selectedMonth.month);
    return monthTotal / days.clamp(1, 31);
  }

  Map<ExpenseCategory, double> get categoryTotals {
    final map = <ExpenseCategory, double>{};
    for (final item in monthExpenses) {
      map[item.category] = (map[item.category] ?? 0) + item.amount;
    }
    return map;
  }

  String formatAmount(double value, {bool compact = false}) {
    if (compact && value >= 1000) {
      final formatter = NumberFormat.compactCurrency(
        symbol: _currencySymbol,
        decimalDigits: 1,
      );
      return formatter.format(value);
    }
    final formatter = NumberFormat.currency(
      symbol: _currencySymbol,
      decimalDigits: value % 1 == 0 ? 0 : 2,
    );
    return formatter.format(value);
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final rawExpenses = prefs.getString(_expensesKey);
    if (rawExpenses != null && rawExpenses.isNotEmpty) {
      final decoded = jsonDecode(rawExpenses) as List<dynamic>;
      _expenses
        ..clear()
        ..addAll(
          decoded.map((e) => Expense.fromJson(e as Map<String, dynamic>)),
        );
    }
    _currencySymbol = prefs.getString(_currencyKey) ?? '₹';

    final themeName = prefs.getString(_themeModeKey);
    _themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == themeName,
      orElse: () => ThemeMode.system,
    );

    final paletteName = prefs.getString(_paletteKey);
    _palette = AppSeedPalette.values.firstWhere(
      (p) => p.name == paletteName,
      orElse: () => AppSeedPalette.electricViolet,
    );

    _loaded = true;
    notifyListeners();
  }

  Future<void> _saveExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_expenses.map((e) => e.toJson()).toList());
    await prefs.setString(_expensesKey, encoded);
  }

  Future<void> addExpense(Expense expense) async {
    _expenses.add(expense);
    _expenses.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    await _saveExpenses();
  }

  Future<void> updateExpense(Expense updated) async {
    final index = _expenses.indexWhere((e) => e.id == updated.id);
    if (index == -1) return;
    _expenses[index] = updated;
    _expenses.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    await _saveExpenses();
  }

  Future<Expense?> removeExpense(String id) async {
    final index = _expenses.indexWhere((e) => e.id == id);
    if (index == -1) return null;
    final removed = _expenses.removeAt(index);
    notifyListeners();
    await _saveExpenses();
    return removed;
  }

  void setMonth(DateTime month) {
    _selectedMonth = DateTime(month.year, month.month);
    notifyListeners();
  }

  void shiftMonth(int delta) {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + delta);
    notifyListeners();
  }

  Future<void> setCurrencySymbol(String symbol) async {
    _currencySymbol = symbol;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, symbol);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
  }

  Future<void> setPalette(AppSeedPalette palette) async {
    _palette = palette;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_paletteKey, palette.name);
  }

  Future<void> loadSampleData() async {
    final now = DateTime.now();
    final samples = [
      Expense(
        id: 'sample_1',
        title: 'Artisan Coffee & Croissant',
        amount: 240,
        category: ExpenseCategory.food,
        date: now.subtract(const Duration(hours: 2)),
        paymentMethod: PaymentMethod.upi,
        note: 'Morning espresso run',
      ),
      Expense(
        id: 'sample_2',
        title: 'Fresh Market Groceries',
        amount: 850,
        category: ExpenseCategory.groceries,
        date: now.subtract(const Duration(hours: 5)),
        paymentMethod: PaymentMethod.card,
        note: 'Weekly produce & pantry',
      ),
      Expense(
        id: 'sample_3',
        title: 'Metro Transit Pass',
        amount: 400,
        category: ExpenseCategory.transport,
        date: now.subtract(const Duration(days: 1, hours: 3)),
        paymentMethod: PaymentMethod.upi,
      ),
      Expense(
        id: 'sample_4',
        title: 'Cinema Tickets',
        amount: 620,
        category: ExpenseCategory.entertainment,
        date: now.subtract(const Duration(days: 2, hours: 1)),
        paymentMethod: PaymentMethod.card,
        note: 'Evening IMAX show',
      ),
      Expense(
        id: 'sample_5',
        title: 'Fiber Internet Bill',
        amount: 999,
        category: ExpenseCategory.bills,
        date: now.subtract(const Duration(days: 3)),
        paymentMethod: PaymentMethod.card,
      ),
      Expense(
        id: 'sample_6',
        title: 'Wireless Earbuds Case',
        amount: 549,
        category: ExpenseCategory.shopping,
        date: now.subtract(const Duration(days: 4, hours: 4)),
        paymentMethod: PaymentMethod.card,
      ),
      Expense(
        id: 'sample_7',
        title: 'Pharmacy & Vitamins',
        amount: 320,
        category: ExpenseCategory.health,
        date: now.subtract(const Duration(days: 5)),
        paymentMethod: PaymentMethod.cash,
      ),
    ];

    _selectedMonth = DateTime(now.year, now.month);
    _expenses
      ..clear()
      ..addAll(samples);
    notifyListeners();
    await _saveExpenses();
  }

  Future<void> clearAll() async {
    _expenses.clear();
    notifyListeners();
    await _saveExpenses();
  }
}
