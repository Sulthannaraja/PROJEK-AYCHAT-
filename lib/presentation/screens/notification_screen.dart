
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:myapp/core/providers/financial_provider.dart';
import 'package:myapp/data/models/transaction_model.dart';
import 'package:provider/provider.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('Notifikasi'),
        backgroundColor: Colors.grey[850],
        elevation: 0,
      ),
      body: Consumer<FinancialProvider>(
        builder: (context, provider, child) {
          final groupedTransactions = _groupTransactionsByDate(provider.transactions);
          final sortedKeys = groupedTransactions.keys.toList();

          return ListView.builder(
            itemCount: sortedKeys.length,
            itemBuilder: (context, index) {
              final dateHeader = sortedKeys[index];
              final transactions = groupedTransactions[dateHeader]!;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      dateHeader,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  ...transactions.map((tx) => _buildTransactionItem(context, tx)),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Map<String, List<Transaction>> _groupTransactionsByDate(
      List<Transaction> transactions) {
    final Map<String, List<Transaction>> data = {};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    for (var tx in transactions) {
      final txDate = DateTime(tx.date.year, tx.date.month, tx.date.day);
      String dateHeader;

      if (txDate == today) {
        dateHeader = 'Hari ini';
      } else if (txDate == yesterday) {
        dateHeader = 'Kemarin';
      } else {
        dateHeader = DateFormat('EEEE, d MMM yyyy', 'id_ID').format(tx.date);
      }

      if (data[dateHeader] == null) {
        data[dateHeader] = [];
      }
      data[dateHeader]!.add(tx);
    }
    return data;
  }

  Widget _buildTransactionItem(BuildContext context, Transaction transaction) {
    final isExpense = transaction.type == TransactionType.expense;
    final formatCurrency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0);
    final amountString = (isExpense ? '-' : '') + formatCurrency.format(transaction.amount);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor:
                isExpense ? Colors.red.withAlpha(50) : Colors.green.withAlpha(50),
            child: Icon(
              _getCategoryIcon(transaction.category),
              color: isExpense ? Colors.red : Colors.green,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.category,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  transaction.note ?? '',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amountString,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isExpense ? Colors.redAccent : Colors.greenAccent,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'makanan':
        return Icons.fastfood_outlined;
      case 'transportasi':
      case 'kendaraan':
        return Icons.directions_car_outlined;
      case 'belanja':
        return Icons.shopping_bag_outlined;
      case 'gaji':
      case 'bonus':
        return Icons.attach_money;
      case 'transfer':
        return Icons.swap_horiz_outlined;
      case 'pendidikan':
        return Icons.school_outlined;
      case 'kesehatan':
        return Icons.local_hospital_outlined;
      case 'hiburan':
        return Icons.movie_outlined;
      case 'investasi':
      case 'investasti':
        return Icons.trending_up;
      case 'tagihan':
        return Icons.receipt_long_outlined;
      case 'listrik':
        return Icons.lightbulb_outline;
      case 'air':
        return Icons.water_drop_outlined;
      case 'sosial':
        return Icons.people_outline;
      case 'hadiah':
      case 'kado':
        return Icons.card_giftcard_outlined;
      case 'pakaian':
          return Icons.checkroom_outlined;
      case 'kecantikan':
          return Icons.face_retouching_natural_outlined;
      case 'rumah':
          return Icons.home_outlined;
      case 'hewan':
          return Icons.pets_outlined;
      case 'olahraga':
      case 'olahraha':
          return Icons.fitness_center_outlined;
      case 'lainnya':
      case 'keseharian':
          return Icons.more_horiz_outlined;
      default:
        return Icons.receipt_long_outlined;
    }
  }
}
