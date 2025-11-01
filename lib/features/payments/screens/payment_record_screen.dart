import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/database/database_helper.dart';
import '../../../shared/models/payment.dart';
import '../../../shared/models/order.dart';
import '../../../shared/models/customer.dart';

class PaymentRecordScreen extends StatefulWidget {
  final int orderId;

  const PaymentRecordScreen({super.key, required this.orderId});

  @override
  State<PaymentRecordScreen> createState() => _PaymentRecordScreenState();
}

class _PaymentRecordScreenState extends State<PaymentRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _db = DatabaseHelper.instance;

  Order? _order;
  Customer? _customer;
  double _totalPaid = 0;
  double _paymentAmount = 0;
  String _paymentMethod = AppStrings.paymentCash;
  DateTime _paymentDate = DateTime.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadOrderInfo();
  }

  Future<void> _loadOrderInfo() async {
    final order = await _db.getOrder(widget.orderId);
    if (order != null) {
      final customer = await _db.getCustomer(order.customerId);
      final totalPaid = await _db.getTotalPaidForOrder(order.id!);
      setState(() {
        _order = order;
        _customer = customer;
        _totalPaid = totalPaid;
        _paymentAmount = order.price - totalPaid;
      });
    }
  }

  Future<void> _savePayment() async {
    if (!_formKey.currentState!.validate()) return;
    if (_order == null) return;

    final outstanding = _order!.price - _totalPaid;
    if (_paymentAmount > outstanding) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Jumlah pembayaran tidak boleh melebihi sisa: Rp ${outstanding.toStringAsFixed(0)}')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final payment = Payment(
        orderId: widget.orderId,
        amount: _paymentAmount,
        paymentMethod: _paymentMethod,
        paidDate: _paymentDate,
      );

      await _db.insertPayment(payment);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(AppStrings.paymentRecorded)),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _paymentDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_order == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final outstanding = _order!.price - _totalPaid;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          Navigator.pop(context, true);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.paymentRecord),
        ),
        body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informasi Pesanan',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text('Pelanggan: ${_customer?.name ?? 'Tidak diketahui'}'),
                      Text('Total Harga: Rp ${_order!.price.toStringAsFixed(0)}'),
                      Text('Sudah Dibayar: Rp ${_totalPaid.toStringAsFixed(0)}'),
                      Text(
                        'Sisa: Rp ${outstanding.toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: AppStrings.paymentAmount,
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.currency_exchange),
                ),
                keyboardType: TextInputType.number,
                initialValue: _paymentAmount > 0 ? _paymentAmount.toStringAsFixed(0) : '',
                onChanged: (value) {
                  setState(() => _paymentAmount = double.tryParse(value) ?? 0);
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppStrings.fieldRequired;
                  }
                  if (double.tryParse(value) == null || double.parse(value) <= 0) {
                    return 'Jumlah harus lebih dari 0';
                  }
                  if (double.parse(value) > outstanding) {
                    return 'Jumlah tidak boleh melebihi sisa';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _paymentMethod,
                decoration: const InputDecoration(
                  labelText: AppStrings.paymentMethod,
                  border: OutlineInputBorder(),
                ),
                items: [
                  AppStrings.paymentCash,
                  AppStrings.paymentTransfer,
                  AppStrings.paymentOther,
                ].map((method) {
                  return DropdownMenuItem<String>(
                    value: method,
                    child: Text(method),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _paymentMethod = value!);
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _selectDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: AppStrings.paymentDate,
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    DateFormat('dd/MM/yyyy').format(_paymentDate),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _savePayment,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(AppStrings.save),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

