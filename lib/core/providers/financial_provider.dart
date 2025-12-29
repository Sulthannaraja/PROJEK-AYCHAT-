
import 'package:flutter/material.dart';
import 'package:myapp/data/models/transaction_model.dart';
import 'package:uuid/uuid.dart';

class FinancialProvider with ChangeNotifier {
  final List<Transaction> _transactions = [];
  final Uuid _uuid = const Uuid();

  List<Transaction> get transactions => _transactions;

  double get totalIncome {
    return _transactions
        .where((tx) => tx.type == TransactionType.income)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get totalExpense {
    return _transactions
        .where((tx) => tx.type == TransactionType.expense)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get balance => totalIncome - totalExpense;

  void addTransaction(Transaction transaction) {
    final newTransaction = Transaction(
      id: _uuid.v4(),
      amount: transaction.amount,
      type: transaction.type,
      category: transaction.category,
      date: transaction.date,
      note: transaction.note,
    );
    _transactions.add(newTransaction);
    notifyListeners();
  }

  void resetTransactions() {
    _transactions.clear();
    notifyListeners();
  }
}
