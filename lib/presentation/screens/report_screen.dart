
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:myapp/core/constants/colors.dart';
import 'package:myapp/data/models/transaction_model.dart';
import 'package:myapp/core/providers/financial_provider.dart';
import 'package:myapp/presentation/screens/notification_screen.dart';
import 'package:provider/provider.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final financialData = Provider.of<FinancialProvider>(context);
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    final Map<String, List<Transaction>> dailyTransactions = {};
    for (var transaction in financialData.transactions) {
      final day = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(transaction.date);
      if (dailyTransactions[day] == null) {
        dailyTransactions[day] = [];
      }
      dailyTransactions[day]!.add(transaction);
    }

    final Map<String, List<Transaction>> monthlyTransactions = {};
    for (var transaction in financialData.transactions) {
      final month = DateFormat('MMMM yyyy', 'id_ID').format(transaction.date);
      if (monthlyTransactions[month] == null) {
        monthlyTransactions[month] = [];
      }
      monthlyTransactions[month]!.add(transaction);
    }

    final double maxAmount = (financialData.totalIncome > financialData.totalExpense
            ? financialData.totalIncome
            : financialData.totalExpense);
    final double maxY = maxAmount == 0 ? 100 : maxAmount * 1.2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Keuangan', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationScreen()));
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'HARIAN'),
            Tab(text: 'BULANAN'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDailyReport(dailyTransactions, currencyFormatter),
          _buildMonthlyReport(monthlyTransactions, currencyFormatter, financialData, maxY),
        ],
      ),
    );
  }

  Widget _buildDailyReport(
      Map<String, List<Transaction>> dailyTransactions,
      NumberFormat currencyFormatter) {
    if (dailyTransactions.isEmpty) {
      return const Center(
        child: Text('Belum ada transaksi harian.'),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: dailyTransactions.entries.map((entry) {
          final date = entry.key;
          final transactions = entry.value;
          final dailyIncome = transactions
              .where((t) => t.type == TransactionType.income)
              .fold(0.0, (sum, t) => sum + t.amount);
          final dailyExpense = transactions
              .where((t) => t.type == TransactionType.expense)
              .fold(0.0, (sum, t) => sum + t.amount);
          final dailyBalance = dailyIncome - dailyExpense;

          return Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(date, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSummaryItem('Pemasukan', currencyFormatter.format(dailyIncome), Colors.green),
                      _buildSummaryItem('Pengeluaran', currencyFormatter.format(dailyExpense), Colors.red),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildSummaryItem('Saldo Harian', currencyFormatter.format(dailyBalance), Colors.blue),
                  const Divider(height: 24),
                  ...transactions.map((tx) {
                    final formattedAmount = currencyFormatter.format(tx.amount);
                    return ListTile(
                      leading: Icon(
                        tx.type == TransactionType.income ? Icons.arrow_downward : Icons.arrow_upward,
                        color: tx.type == TransactionType.income ? Colors.green : Colors.red,
                      ),
                      title: Text(tx.category),
                      subtitle: Text(tx.note ?? ''),
                      trailing: Text(
                        '${tx.type == TransactionType.income ? '+' : '-'} $formattedAmount',
                        style: TextStyle(
                          color: tx.type == TransactionType.income ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMonthlyReport(
      Map<String, List<Transaction>> monthlyTransactions,
      NumberFormat currencyFormatter,
      FinancialProvider financialData,
      double maxY) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          ...monthlyTransactions.entries.map((entry) {
            final month = entry.key;
            final transactions = entry.value;
            final monthlyIncome = transactions.where((t) => t.type == TransactionType.income).fold(0.0, (sum, t) => sum + t.amount);
            final monthlyExpense = transactions.where((t) => t.type == TransactionType.expense).fold(0.0, (sum, t) => sum + t.amount);
            final monthlyBalance = monthlyIncome - monthlyExpense;

            return Card(
              elevation: 4,
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(month, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSummaryItem('Pengeluaran', currencyFormatter.format(monthlyExpense), Colors.red),
                        _buildSummaryItem('Pemasukan', currencyFormatter.format(monthlyIncome), Colors.green),
                        _buildSummaryItem('Saldo', currencyFormatter.format(monthlyBalance), Colors.blue),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 24),
          const Text(
            'GRAFIK BATANG',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 300,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      String label = group.x == 0 ? 'Total Pemasukan' : 'Total Pengeluaran';
                      return BarTooltipItem(
                        '$label\n',
                        const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        children: <TextSpan>[
                          TextSpan(
                            text: currencyFormatter.format(rod.toY),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 38,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        const style = TextStyle(fontWeight: FontWeight.bold, fontSize: 14);
                        String text;
                        switch (value.toInt()) {
                          case 0:
                            text = 'Pemasukan';
                            break;
                          case 1:
                            text = 'Pengeluaran';
                            break;
                          default:
                            text = '';
                            break;
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(text, style: style, textAlign: TextAlign.center),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(show: false),
                barGroups: [
                  BarChartGroupData(
                    x: 0,
                    barRods: [
                      BarChartRodData(
                        toY: financialData.totalIncome,
                        color: Colors.green,
                        width: 40,
                        borderRadius: BorderRadius.circular(4),
                      )
                    ],
                  ),
                  BarChartGroupData(
                    x: 1,
                    barRods: [
                      BarChartRodData(
                        toY: financialData.totalExpense,
                        color: Colors.red,
                        width: 40,
                        borderRadius: BorderRadius.circular(4),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String title, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}
