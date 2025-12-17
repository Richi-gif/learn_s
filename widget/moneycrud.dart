import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:praktikum_1/application/money/money_bloc.dart';
import 'package:praktikum_1/application/money/money_event.dart';
import 'package:praktikum_1/service/money/money_model.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';

class MoneyCrudPage extends StatefulWidget {
  final MoneyTransaction? transaction;

  const MoneyCrudPage({super.key, this.transaction});

  @override
  State<MoneyCrudPage> createState() => _MoneyCrudPageState();
}

class _MoneyCrudPageState extends State<MoneyCrudPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController amountController;
  late TextEditingController descriptionController;
  String _selectedType = 'in';

  @override
  void initState() {
    super.initState();
    amountController = TextEditingController(
      text: widget.transaction?.amount.toString() ?? '',
    );
    descriptionController = TextEditingController(
      text: widget.transaction?.description ?? '',
    );
    _selectedType = widget.transaction?.type ?? 'in';
  }

  @override
  void dispose() {
    amountController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final id = widget.transaction?.id ?? const Uuid().v4();
      final sanitizedAmount = amountController.text.replaceAll('.', '');

      final newTransaction = MoneyTransaction(
        id: id,
        amount: int.tryParse(sanitizedAmount) ?? 0,
        description: descriptionController.text,
        type: _selectedType,
      );

      if (widget.transaction == null) {
        context.read<MoneyBloc>().add(AddTransaction(newTransaction));
      } else {
        context.read<MoneyBloc>().add(UpdateTransaction(newTransaction));
      }

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
            widget.transaction == null ? 'Tambah Transaksi' : 'Edit Transaksi'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Jenis Transaksi',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black54),
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment<String>(
                      value: 'in',
                      label: Text('Pemasukan'),
                      icon: Icon(Icons.arrow_downward, color: Colors.green),
                    ),
                    ButtonSegment<String>(
                      value: 'out',
                      label: Text('Pengeluaran'),
                      icon: Icon(Icons.arrow_upward, color: Colors.red),
                    ),
                  ],
                  selected: {_selectedType},
                  onSelectionChanged: (newSelection) {
                    setState(() {
                      _selectedType = newSelection.first;
                    });
                  },
                  style: SegmentedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.grey,
                    selectedForegroundColor: Colors.white,
                    selectedBackgroundColor:
                        Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: descriptionController,
                  decoration: _buildInputDecoration(
                      'Deskripsi', Icons.description_outlined),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Deskripsi tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: amountController,
                  decoration:
                      _buildInputDecoration('Jumlah Uang', Icons.attach_money),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    ThousandsSeparatorInputFormatter(),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Jumlah tidak boleh kosong';
                    }
                    final sanitizedValue = value.replaceAll('.', '');
                    if (int.tryParse(sanitizedValue) == null) {
                      return 'Masukkan angka yang valid';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 40),
                ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.transaction == null
                        ? 'Simpan Transaksi'
                        : 'Perbarui Transaksi',
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.grey[600]),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
      ),
    );
  }
}

// Helper class untuk format input ribuan secara otomatis
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }
    final intValue = int.tryParse(newValue.text.replaceAll('.', ''));
    if (intValue == null) {
      return oldValue;
    }
    final formatter = NumberFormat.decimalPattern('id_ID');
    String newText = formatter.format(intValue);
    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
