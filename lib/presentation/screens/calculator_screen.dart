
import 'package:flutter/material.dart';
import 'package:myapp/core/constants/colors.dart';
import 'package:myapp/core/providers/financial_provider.dart';
import 'package:myapp/data/models/transaction_model.dart' as model;
import 'package:myapp/presentation/screens/add_transaction_screen.dart';
import 'package:myapp/presentation/screens/main_screen.dart'; // Import MainScreen
import 'package:provider/provider.dart';

class CalculatorScreen extends StatefulWidget {
  final TransactionCategory category;
  final model.TransactionType transactionType;

  const CalculatorScreen({
    super.key,
    required this.category,
    required this.transactionType,
  });

  @override
  CalculatorScreenState createState() => CalculatorScreenState();
}

class CalculatorScreenState extends State<CalculatorScreen> {
  String _output = '0';
  String _currentInput = '';
  double _num1 = 0;
  String _operator = '';

  final TextEditingController _noteController = TextEditingController();
  DateTime _selectedDate = DateTime.now();

  void _onButtonPressed(String buttonText) {
    setState(() {
      if (buttonText == 'C') {
        _output = '0';
        _currentInput = '';
        _num1 = 0;
        _operator = '';
      } else if (buttonText == '+' || buttonText == '-' || buttonText == '*' || buttonText == '/') {
        if (_currentInput.isNotEmpty) {
          _num1 = double.parse(_currentInput);
          _operator = buttonText;
          _currentInput = '';
        }
      } else if (buttonText == '.') {
        if (!_currentInput.contains('.')) {
          _currentInput += buttonText;
          _output = _currentInput;
        }
      } else if (buttonText == '=') {
        if (_currentInput.isNotEmpty && _operator.isNotEmpty) {
          double num2 = double.parse(_currentInput);
          if (_operator == '+') {
            _output = (_num1 + num2).toString();
          } else if (_operator == '-') {
            _output = (_num1 - num2).toString();
          } else if (_operator == '*' || buttonText == 'x') {
            _output = (_num1 * num2).toString();
          } else if (_operator == '/') {
            _output = (_num1 / num2).toString();
          }
          _num1 = 0;
          _operator = '';
          _currentInput = _output;
        }
      } else {
        _currentInput += buttonText;
        _output = _currentInput;
      }
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveTransaction() {
    final amount = double.tryParse(_output) ?? 0.0;
    if (amount > 0) {
      final newTransaction = model.Transaction(
        id: '', // The provider will generate the ID
        amount: amount,
        type: widget.transactionType,
        category: widget.category.name, // Use the category name (String)
        date: _selectedDate,
        note: _noteController.text,
      );
      Provider.of<FinancialProvider>(context, listen: false).addTransaction(newTransaction);
      // Navigate to MainScreen and remove all previous routes
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const MainScreen()),
            (Route<dynamic> route) => false,
      );
    } else {
      // Show a snackbar or alert if the amount is zero
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jumlah tidak boleh nol')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.transactionType == model.TransactionType.income ? 'Pemasukan' : 'Pengeluaran'),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveTransaction,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildDisplay(),
          _buildExtraInputs(),
          _buildNoteField(),
          const Divider(),
          _buildCalculatorPad(),
        ],
      ),
    );
  }

  Widget _buildDisplay() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      alignment: Alignment.centerRight,
      child: Text(
        _output,
        style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildExtraInputs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          Image.asset(widget.category.icon, width: 32, height: 32),
          const SizedBox(width: 16),
          Text(widget.category.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const Spacer(),
          TextButton.icon(
            onPressed: () => _selectDate(context),
            icon: const Icon(Icons.calendar_today, color: AppColors.primary),
            label: Text(
              '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
              style: const TextStyle(color: AppColors.primary)
            ),
          ),
        ],
      ),
    );
  }

    Widget _buildNoteField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: TextField(
        controller: _noteController,
        decoration: const InputDecoration(
          hintText: 'Tambahkan catatan...',
          border: OutlineInputBorder(),
        ),
      ),
    );
  }


  Widget _buildCalculatorPad() {
    return Expanded(
      child: GridView.count(
        crossAxisCount: 4,
        childAspectRatio: 1.5,
        children: <String>[
          '7', '8', '9', '/',
          '4', '5', '6', 'x',
          '1', '2', '3', '-',
          '.', '0', 'C', '+',
          '=', // Added equals button
        ].map((key) {
          return _buildButton(key);
        }).toList(),
      ),
    );
  }

  Widget _buildButton(String buttonText) {
    return TextButton(
      onPressed: () => _onButtonPressed(buttonText),
      child: Text(
        buttonText,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: (buttonText == 'C' || buttonText == '=' || buttonText == '+' || buttonText == '-' || buttonText == '*' || buttonText == '/' || buttonText == 'x') 
              ? AppColors.primary 
              : Colors.black,
        ),
      ),
    );
  }
}
