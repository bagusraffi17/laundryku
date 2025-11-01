import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../../../core/constants/app_strings.dart';
import '../../../shared/database/database_helper.dart';
import '../../../shared/models/order.dart';
import '../../../shared/models/customer.dart';
import '../../../shared/models/payment.dart';
import '../../../routes/app_routes.dart';

class OrderDetailScreen extends StatefulWidget {
  final int orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  Order? _order;
  Customer? _customer;
  double _totalPaid = 0;
  List<Payment> _payments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrderDetails();
  }

  Future<void> _loadOrderDetails() async {
    setState(() => _isLoading = true);
    final order = await _db.getOrder(widget.orderId);
    if (order != null) {
      final customer = await _db.getCustomer(order.customerId);
      final totalPaid = await _db.getTotalPaidForOrder(order.id!);
      final payments = await _db.getPaymentsByOrder(order.id!);
      setState(() {
        _order = order;
        _customer = customer;
        _totalPaid = totalPaid;
        _payments = payments;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateStatus(String newStatus) async {
    if (_order == null) return;
    final updatedOrder = _order!.copyWith(status: newStatus);
    await _db.updateOrder(updatedOrder);
    _loadOrderDetails();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.orderUpdated)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.orderDetail)),
        body: const Center(child: Text('Pesanan tidak ditemukan')),
      );
    }

    final outstandingAmount = _order!.price - _totalPaid;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (!didPop) {
          Navigator.pop(context, true);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.orderDetail),
          actions: [
            IconButton(
              icon: const Icon(Icons.payment),
              onPressed: () async {
                final result = await Navigator.pushNamed(
                  context,
                  AppRoutes.paymentRecord,
                  arguments: widget.orderId,
                );
                if (result == true) _loadOrderDetails();
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informasi Pelanggan',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text('Nama: ${_customer?.name ?? 'Tidak diketahui'}'),
                      Text('Telepon: ${_customer?.phone ?? '-'}'),
                      Text('Alamat: ${_customer?.address ?? '-'}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Detail Pesanan',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      _buildInfoRow('Berat', '${_order!.weight} kg'),
                      _buildInfoRow('Jenis Layanan', _order!.serviceType),
                      _buildInfoRow(
                          'Harga', 'Rp ${_order!.price.toStringAsFixed(0)}'),
                      _buildInfoRow('Status', _order!.status),
                      _buildInfoRow('Tanggal',
                          '${_order!.date.day}/${_order!.date.month}/${_order!.date.year}'),
                    ],
                  ),
                ),
              ),
              if (_order!.photoUrl != null) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.photoDocumentation,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(_order!.photoUrl!),
                            width: double.infinity,
                            height: 200,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Informasi Pembayaran',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          if (outstandingAmount > 0) ...[
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () async {
                                final result = await Navigator.pushNamed(
                                  context,
                                  AppRoutes.paymentRecord,
                                  arguments: widget.orderId,
                                );
                                if (result == true) _loadOrderDetails();
                              },
                              icon: const Icon(Icons.add, size: 18),
                              label: const Text('Bayar',
                                  style: TextStyle(fontSize: 12)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 8),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Progress Pembayaran
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  'Progress Pembayaran',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${((_totalPaid / _order!.price) * 100).toStringAsFixed(0)}%',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: outstandingAmount > 0
                                          ? Colors.orange
                                          : Colors.green,
                                      fontSize: 13,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: _totalPaid / _order!.price,
                            minHeight: 8,
                            backgroundColor: Colors.grey[300],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              outstandingAmount > 0
                                  ? Colors.orange
                                  : Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Summary Pembayaran
                      _buildInfoRow('Total Harga',
                          'Rp ${_order!.price.toStringAsFixed(0)}'),
                      _buildInfoRow('Sudah Dibayar',
                          'Rp ${_totalPaid.toStringAsFixed(0)}'),
                      _buildInfoRow(
                        'Sisa Pembayaran',
                        'Rp ${outstandingAmount.toStringAsFixed(0)}',
                        isHighlight: outstandingAmount > 0,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: outstandingAmount > 0
                              ? Colors.orange.shade50
                              : Colors.green.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              outstandingAmount > 0
                                  ? Icons.warning
                                  : Icons.check_circle,
                              color: outstandingAmount > 0
                                  ? Colors.orange
                                  : Colors.green,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                outstandingAmount > 0
                                    ? 'Belum Lunas - Masih ada sisa pembayaran'
                                    : 'Lunas - Pembayaran sudah lengkap',
                                style: TextStyle(
                                  color: outstandingAmount > 0
                                      ? Colors.orange.shade900
                                      : Colors.green.shade900,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Riwayat Pembayaran
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Riwayat Pembayaran',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            '${_payments.length} transaksi',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_payments.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(Icons.payment_outlined,
                                    size: 48, color: Colors.grey[400]),
                                const SizedBox(height: 8),
                                Text(
                                  'Belum ada pembayaran',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ..._payments.map(
                            (payment) => _buildPaymentHistoryItem(payment)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Update Status',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildStatusButton(AppStrings.statusReceived),
                  _buildStatusButton(AppStrings.statusWashing),
                  _buildStatusButton(AppStrings.statusIroning),
                  _buildStatusButton(AppStrings.statusCompleted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isHighlight ? Colors.red : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusButton(String status) {
    final isActive = _order!.status == status;
    return ElevatedButton(
      onPressed: isActive
          ? null
          : () {
              _updateStatus(status);
            },
      style: ElevatedButton.styleFrom(
        backgroundColor: isActive ? Colors.grey : null,
      ),
      child: Text(status),
    );
  }

  Widget _buildPaymentHistoryItem(Payment payment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        Icons.payment,
                        size: 16,
                        color: Colors.green.shade700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Rp ${payment.amount.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            payment.paymentMethod,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    DateFormat('dd/MM/yyyy').format(payment.paidDate),
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    DateFormat('HH:mm').format(payment.paidDate),
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
