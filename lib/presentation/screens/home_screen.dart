
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:myapp/core/constants/colors.dart';
import 'package:myapp/core/providers/financial_provider.dart';
import 'package:myapp/data/models/transaction_model.dart';
import 'package:myapp/presentation/screens/notification_screen.dart';
import 'package:myapp/presentation/screens/report_screen.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: const Text(
          'Laporan Keuangan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NotificationScreen()),
              );
            },
            icon: const Icon(Icons.notifications_none, color: Colors.white),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Consumer<FinancialProvider>(
              builder: (context, provider, child) {
                return _buildBalanceCard(context, provider);
              },
            ),
            const SizedBox(height: 24),
            _buildReportNavigation(context),
            const SizedBox(height: 24),
            const Text(
              'Riwayat Transaksi',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Consumer<FinancialProvider>(
                builder: (context, provider, child) {
                  if (provider.transactions.isEmpty) {
                    return const Center(
                      child: Text(
                        'Belum ada transaksi ditambahkan.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    );
                  } else {
                    return ListView.builder(
                      itemCount: provider.transactions.length,
                      itemBuilder: (context, index) {
                        final tx = provider.transactions[index];
                        final formattedAmount = NumberFormat.currency(
                                locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
                            .format(tx.amount);
                        return Card(
                          color: AppColors.accent,
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.primary,
                              child: Icon(
                                tx.type == TransactionType.income
                                    ? Icons.arrow_downward
                                    : Icons.arrow_upward,
                                color: Colors.white,
                              ),
                            ),
                            title: Text(tx.category, style: const TextStyle(color: AppColors.textPrimary)),
                            subtitle: Text(tx.note ?? '', style: const TextStyle(color: Colors.grey)),
                            trailing: Text(
                              tx.type == TransactionType.income
                                  ? '+ $formattedAmount'
                                  : '- $formattedAmount',
                              style: TextStyle(
                                color: tx.type == TransactionType.income
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard(BuildContext context, FinancialProvider provider) {
    final currencyFormatter =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SISA SALDO',
            style: TextStyle(
                color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            currencyFormatter.format(provider.balance),
            style: const TextStyle(
                color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildIncomeExpenseRow(
                icon: Icons.arrow_downward,
                color: Colors.greenAccent,
                label: 'Pemasukan',
                amount: currencyFormatter.format(provider.totalIncome),
              ),
              _buildIncomeExpenseRow(
                icon: Icons.arrow_upward,
                color: Colors.redAccent,
                label: 'Pengeluaran',
                amount: currencyFormatter.format(provider.totalExpense),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIncomeExpenseRow(
      {required IconData icon,
      required Color color,
      required String label,
      required String amount}) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14)),
            Text(amount, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
      ],
    );
  }

  Widget _buildReportNavigation(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ReportScreen()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Row(
          children: [
            Icon(Icons.bar_chart, color: AppColors.primary, size: 28),
            SizedBox(width: 12),
            Text(
              'Lihat Laporan Grafik',
              style: TextStyle(
                color: AppColors.textPrimary, 
                fontSize: 16, 
                fontWeight: FontWeight.w500
              ),
            ),
            Spacer(),
            Icon(Icons.arrow_forward_ios, color: Colors.black, size: 18),
          ],
        ),
      ),
    );
  }
}
