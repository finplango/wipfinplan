import 'package:flutter/foundation.dart';

import '../models/finance_data.dart';
import '../models/transaction_model.dart';
import '../services/storage_service.dart';

class FinanceController extends ChangeNotifier {
  FinanceController(this._storage, this.username) {
    final data = _storage.readFinance(username);
    _monthlyBudget = data.monthlyBudget;
    _transactions = [...data.transactions];
  }

  final StorageService _storage;
  final String username;

  late double _monthlyBudget;
  late List<TransactionModel> _transactions;

  double get monthlyBudget => _monthlyBudget;
  List<TransactionModel> get transactions => List.unmodifiable(_transactions);

  Iterable<TransactionModel> get _thisMonth {
    final now = DateTime.now();
    return _transactions.where((t) => t.date.year == now.year && t.date.month == now.month);
  }

  double get income =>
      _thisMonth.where((t) => t.isIncome).fold(0.0, (sum, t) => sum + t.amount);

  double get expense =>
      _thisMonth.where((t) => !t.isIncome).fold(0.0, (sum, t) => sum + t.amount);

  double get balance => income - expense;

  bool get hasBudget => _monthlyBudget > 0;
  bool get isOverBudget => hasBudget && expense > _monthlyBudget;
  double get budgetUsed => hasBudget ? (expense / _monthlyBudget).clamp(0.0, 1.0) : 0.0;
  double get budgetRemaining => _monthlyBudget - expense;

  Future<void> addTransaction({
    required String title,
    required double amount,
    required bool isIncome,
    required String category,
  }) {
    _transactions.add(TransactionModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      amount: amount,
      isIncome: isIncome,
      category: category,
      date: DateTime.now(),
    ));
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    return _persist();
  }

  Future<void> removeTransaction(String id) {
    _transactions.removeWhere((t) => t.id == id);
    return _persist();
  }

  Future<void> setBudget(double value) {
    _monthlyBudget = value;
    return _persist();
  }

  Future<void> _persist() async {
    notifyListeners();
    await _storage.saveFinance(
      username,
      FinanceData(monthlyBudget: _monthlyBudget, transactions: _transactions),
    );
  }
}
