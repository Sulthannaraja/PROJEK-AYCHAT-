
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:myapp/data/models/transaction_model.dart';
import 'package:provider/provider.dart';
import 'package:myapp/core/providers/financial_provider.dart';

class TransactionCategory {
  final String name;
  final String icon;

  TransactionCategory({required this.name, required this.icon});
}

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  AddTransactionScreenState createState() => AddTransactionScreenState();
}

class AddTransactionScreenState extends State<AddTransactionScreen> {
  TransactionType _selectedType = TransactionType.expense;
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  TransactionCategory? _selectedCategory;
  DateTime _selectedDate = DateTime.now();

  final List<TransactionCategory> _incomeCategories = [
    TransactionCategory(name: 'Gaji', icon: 'android/assets/Icon/gaji.png'),
    TransactionCategory(name: 'Investasi', icon: 'android/assets/Icon/investasti.png'),
    TransactionCategory(name: 'Bonus', icon: 'android/assets/Icon/bonus.png'),
    TransactionCategory(name: 'Lainnya', icon: 'android/assets/Icon/lainnya.png'),
  ];

  final List<TransactionCategory> _expenseCategories = [
    TransactionCategory(name: 'Makanan', icon: 'android/assets/Icon/makanan.png'),
    TransactionCategory(name: 'Transportasi', icon: 'android/assets/Icon/kendaraan.png'),
    TransactionCategory(name: 'Pakaian', icon: 'android/assets/Icon/Pakaian.png'),
    TransactionCategory(name: 'Kecantikan', icon: 'android/assets/Icon/Kecantikan.png'),
    TransactionCategory(name: 'Pendidikan', icon: 'android/assets/Icon/pendidikan.png'),
    TransactionCategory(name: 'Kesehatan', icon: 'android/assets/Icon/kesehatan.png'),
    TransactionCategory(name: 'Hewan', icon: 'android/assets/Icon/Hewan.png'),
    TransactionCategory(name: 'Anak', icon: 'android/assets/Icon/Anak.png'),
    TransactionCategory(name: 'Tagihan', icon: 'android/assets/Icon/tagihan.png'),
    TransactionCategory(name: 'Hiburan', icon: 'android/assets/Icon/hiburan.png'),
    TransactionCategory(name: 'Sosial', icon: 'android/assets/Icon/Sosial.png'),
    TransactionCategory(name: 'Hadiah', icon: 'android/assets/Icon/Kado.png'),
    TransactionCategory(name: 'Keseharian', icon: 'android/assets/Icon/keseharian.png'),
    TransactionCategory(name: 'Rumah', icon: 'android/assets/Icon/Rumah.png'),
    TransactionCategory(name: 'Olahraga', icon: 'android/assets/Icon/Olahraga.png'),
    TransactionCategory(name: 'Lainnya', icon: 'android/assets/Icon/lainnya.png'),
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = _expenseCategories.first;
    Intl.defaultLocale = 'id_ID';
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _presentDatePicker() {
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    ).then((pickedDate) {
      if (pickedDate == null) return;
      setState(() {
        _selectedDate = pickedDate;
      });
    });
  }

  void _saveTransaction() {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0 || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jumlah dan Kategori harus diisi.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final newTransaction = Transaction(
      id: DateTime.now().toString(),
      type: _selectedType,
      category: _selectedCategory!.name,
      amount: amount,
      date: _selectedDate,
      note: _descriptionController.text,
    );

    Provider.of<FinancialProvider>(context, listen: false).addTransaction(newTransaction);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final currentCategories = _selectedType == TransactionType.expense
        ? _expenseCategories
        : _incomeCategories;

    return Scaffold(
      backgroundColor: const Color(0xFF0A1C3E),
      appBar: AppBar(
        title: const Text('Tambah Transaksi'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTypeSelector(),
            const SizedBox(height: 30),
            _buildTextField(label: 'Jumlah', controller: _amountController, isNumeric: true),
            _buildTextField(label: 'Deskripsi (Opsional)', controller: _descriptionController),
            _buildCategoryDropdown(currentCategories),
            const SizedBox(height: 20),
            _buildDateField(),
            const SizedBox(height: 40),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(51),
        borderRadius: BorderRadius.circular(30.0),
        border: Border.all(color: Colors.blue.shade700, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildTypeButton(TransactionType.expense, 'Pengeluaran'),
          _buildTypeButton(TransactionType.income, 'Pemasukan'),
        ],
      ),
    );
  }

  Widget _buildTypeButton(TransactionType type, String text) {
    final isSelected = _selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedType = type;
            _selectedCategory = (type == TransactionType.expense ? _expenseCategories : _incomeCategories).first;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue.shade600 : Colors.transparent,
            borderRadius: BorderRadius.circular(30.0),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isSelected)
                const Icon(Icons.check, color: Colors.white, size: 16),
              if (isSelected)
                const SizedBox(width: 8),
              Text(
                text,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({required String label, required TextEditingController controller, bool isNumeric = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white54),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown(List<TransactionCategory> categories) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 16.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kategori',
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<TransactionCategory>(
          initialValue: _selectedCategory,
          items: categories.map((category) {
            return DropdownMenuItem<TransactionCategory>(
              value: category,
              child: Row(
                children: [
                  Image.asset(category.icon, width: 24, height: 24),
                  const SizedBox(width: 10),
                  Text(category.name, style: const TextStyle(color: Colors.black87)),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedCategory = value;
            });
          },
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide.none,
            ),
          ),
          dropdownColor: Colors.white,
        ),
      ],
    ),
  );
}


  Widget _buildDateField() {
    return InkWell(
      onTap: _presentDatePicker,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.white54)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tanggal: ${DateFormat('d MMMM yyyy').format(_selectedDate)}',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const Icon(Icons.calendar_today, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _saveTransaction,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF9A825), // Orange color
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
        child: const Text(
          'Simpan',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ),
    );
  }
}
