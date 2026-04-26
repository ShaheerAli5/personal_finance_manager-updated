import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/goal_model.dart';

class TransactionProvider with ChangeNotifier {
  final Box<TransactionModel> transactionBox =
      Hive.box<TransactionModel>('transactions');
  final Box<BudgetModel> budgetBox = Hive.box<BudgetModel>('budgets');
  final Box<GoalModel> goalBox = Hive.box<GoalModel>('goals');

  String _selectedFilter = 'All';
  String _selectedCategory = 'All';
  DateTime? _selectedDate;

  // Cache for expensive computations
  List<TransactionModel>? _cachedTransactions;
  List<TransactionModel>? _cachedFilteredTransactions;
  double? _cachedTotalBalance;
  double? _cachedTotalIncome;
  double? _cachedTotalExpense;
  Map<String, double>? _cachedCategoryExpenses;
  Map<String, double>? _cachedMonthlyData;
  List<String>? _cachedCategories;

  String get selectedFilter => _selectedFilter;
  String get selectedCategory => _selectedCategory;
  DateTime? get selectedDate => _selectedDate;

  List<TransactionModel> get transactions {
    if (_cachedTransactions == null) {
      _cachedTransactions = transactionBox.values.toList();
    }
    return _cachedTransactions!;
  }

  List<TransactionModel> get filteredTransactions {
    if (_cachedFilteredTransactions != null &&
        _selectedFilter == 'All' &&
        _selectedCategory == 'All' &&
        _selectedDate == null) {
      return _cachedFilteredTransactions!;
    }

    var filtered = transactions;
    
    if (_selectedFilter == 'Income') {
      filtered = filtered.where((t) => t.isIncome).toList();
    } else if (_selectedFilter == 'Expense') {
      filtered = filtered.where((t) => !t.isIncome).toList();
    }

    if (_selectedCategory != 'All') {
      filtered = filtered.where((t) => t.category == _selectedCategory).toList();
    }

    if (_selectedDate != null) {
      filtered = filtered.where((t) {
        return t.date.year == _selectedDate!.year &&
               t.date.month == _selectedDate!.month &&
               t.date.day == _selectedDate!.day;
      }).toList();
    }

    filtered.sort((a, b) => b.date.compareTo(a.date));
    _cachedFilteredTransactions = filtered;
    return filtered;
  }

  List<String> get categories {
    if (_cachedCategories != null) {
      return _cachedCategories!;
    }
    final cats = transactions.map((t) => t.category).toSet().toList();
    cats.sort();
    _cachedCategories = cats;
    return cats;
  }

  double get totalBalance {
    if (_cachedTotalBalance != null) {
      return _cachedTotalBalance!;
    }
    double balance = 0;
    for (var tx in transactions) {
      balance += tx.isIncome ? tx.amount : -tx.amount;
    }
    _cachedTotalBalance = balance;
    return balance;
  }

  double get totalIncome {
    if (_cachedTotalIncome != null) {
      return _cachedTotalIncome!;
    }
    double income = 0;
    for (var tx in transactions) {
      if (tx.isIncome) income += tx.amount;
    }
    _cachedTotalIncome = income;
    return income;
  }

  double get totalExpense {
    if (_cachedTotalExpense != null) {
      return _cachedTotalExpense!;
    }
    double expense = 0;
    for (var tx in transactions) {
      if (!tx.isIncome) expense += tx.amount;
    }
    _cachedTotalExpense = expense;
    return expense;
  }

  Map<String, double> get categoryExpenses {
    if (_cachedCategoryExpenses != null) {
      return _cachedCategoryExpenses!;
    }
    final map = <String, double>{};
    for (var tx in transactions) {
      if (!tx.isIncome) {
        map[tx.category] = (map[tx.category] ?? 0) + tx.amount;
      }
    }
    _cachedCategoryExpenses = map;
    return map;
  }

  Map<String, double> get monthlyData {
    if (_cachedMonthlyData != null) {
      return _cachedMonthlyData!;
    }
    final map = <String, double>{};
    for (var tx in transactions) {
      final key = '${tx.date.year}-${tx.date.month.toString().padLeft(2, '0')}';
      map[key] = (map[key] ?? 0) + (tx.isIncome ? tx.amount : -tx.amount);
    }
    _cachedMonthlyData = map;
    return map;
  }

  // This month's data
  double get thisMonthIncome {
    final now = DateTime.now();
    double income = 0;
    for (var tx in transactions) {
      if (tx.isIncome &&
          tx.date.year == now.year &&
          tx.date.month == now.month) {
        income += tx.amount;
      }
    }
    return income;
  }

  double get thisMonthExpense {
    final now = DateTime.now();
    double expense = 0;
    for (var tx in transactions) {
      if (!tx.isIncome &&
          tx.date.year == now.year &&
          tx.date.month == now.month) {
        expense += tx.amount;
      }
    }
    return expense;
  }

  // Top spending categories (top 3)
  List<MapEntry<String, double>> get topCategories {
    final expenses = categoryExpenses;
    final sorted = expenses.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(3).toList();
  }

  void _clearCache() {
    _cachedTransactions = null;
    _cachedFilteredTransactions = null;
    _cachedTotalBalance = null;
    _cachedTotalIncome = null;
    _cachedTotalExpense = null;
    _cachedCategoryExpenses = null;
    _cachedMonthlyData = null;
    _cachedCategories = null;
  }

  void setFilter(String filter) {
    _selectedFilter = filter;
    _cachedFilteredTransactions = null;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _cachedFilteredTransactions = null;
    notifyListeners();
  }

  void setDate(DateTime? date) {
    _selectedDate = date;
    _cachedFilteredTransactions = null;
    notifyListeners();
  }

  void clearFilters() {
    _selectedFilter = 'All';
    _selectedCategory = 'All';
    _selectedDate = null;
    _cachedFilteredTransactions = null;
    notifyListeners();
  }

  void addTransaction(TransactionModel transaction) {
    transactionBox.put(transaction.id, transaction);
    _clearCache();
    notifyListeners();
  }

  void updateTransaction(TransactionModel transaction) {
    transactionBox.put(transaction.id, transaction);
    _clearCache();
    notifyListeners();
  }

  void deleteTransaction(String id) {
    transactionBox.delete(id);
    _clearCache();
    notifyListeners();
  }

  List<BudgetModel> get budgets => budgetBox.values.toList();

  void addBudget(BudgetModel budget) {
    budgetBox.put(budget.id, budget);
    notifyListeners();
  }

  void deleteBudget(String id) {
    budgetBox.delete(id);
    notifyListeners();
  }

  double getBudgetSpent(String category, DateTime month) {
    double spent = 0;
    for (var tx in transactions) {
      if (!tx.isIncome &&
          tx.category == category &&
          tx.date.year == month.year &&
          tx.date.month == month.month) {
        spent += tx.amount;
      }
    }
    return spent;
  }

  List<GoalModel> get goals => goalBox.values.toList();

  void addGoal(GoalModel goal) {
    goalBox.put(goal.id, goal);
    notifyListeners();
  }

  void updateGoal(GoalModel goal) {
    goalBox.put(goal.id, goal);
    notifyListeners();
  }

  void deleteGoal(String id) {
    goalBox.delete(id);
    notifyListeners();
  }

  void addToGoal(String goalId, double amount) {
    final goal = goalBox.get(goalId);
    if (goal != null) {
      goal.currentAmount = (goal.currentAmount + amount).clamp(0.0, goal.targetAmount);
      goalBox.put(goalId, goal);
      notifyListeners();
    }
  }
}
