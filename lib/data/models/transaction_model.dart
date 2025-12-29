
// Defines the type of financial transaction.
enum TransactionType { income, expense }

// Represents a single financial transaction with details.
class Transaction {
  final String id;
  final double amount;
  final TransactionType type;
  final String category; // Kept as String, assuming dynamic categories
  final DateTime date;
  final String? note;

  Transaction({
    required this.id,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note,
  });
}
