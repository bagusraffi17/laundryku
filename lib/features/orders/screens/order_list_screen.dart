import 'package:flutter/material.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/database/database_helper.dart';
import '../../../shared/models/order.dart';
import '../../../shared/models/customer.dart';
import '../../../shared/widgets/main_layout.dart';
import '../../../routes/app_routes.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<Order> _orders = [];
  List<Customer> _customers = [];
  bool _isLoading = true;
  String _selectedStatus = 'all';

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);
    final orders = await _db.getAllOrders();
    final customers = await _db.getAllCustomers();
    setState(() {
      _orders = orders;
      _customers = customers;
      _isLoading = false;
    });
  }

  String _getStatusColor(String status) {
    switch (status) {
      case 'Diterima':
        return 'orange';
      case 'Dicuci':
        return 'blue';
      case 'Disetrika':
        return 'purple';
      case 'Selesai':
        return 'green';
      default:
        return 'grey';
    }
  }

  Customer? _getCustomer(int customerId) {
    try {
      return _customers.firstWhere((c) => c.id == customerId);
    } catch (e) {
      return null;
    }
  }

  List<Order> get _filteredOrders {
    if (_selectedStatus == 'all') return _orders;
    return _orders.where((o) => o.status == _selectedStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      title: AppStrings.orderList,
      currentIndex: 1,
      actions: [
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () => Navigator.pushNamed(context, AppRoutes.newOrder)
              .then((_) => _loadOrders()),
        ),
      ],
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Filter Status',
                      border: OutlineInputBorder(),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: [
                      const DropdownMenuItem(value: 'all', child: Text('Semua')),
                      const DropdownMenuItem(
                          value: 'Diterima', child: Text('Diterima')),
                      const DropdownMenuItem(
                          value: 'Dicuci', child: Text('Dicuci')),
                      const DropdownMenuItem(
                          value: 'Disetrika', child: Text('Disetrika')),
                      const DropdownMenuItem(
                          value: 'Selesai', child: Text('Selesai')),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedStatus = value ?? 'all');
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredOrders.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.receipt_long_outlined,
                                size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              AppStrings.noOrders,
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadOrders,
                        child: ListView.builder(
                          itemCount: _filteredOrders.length,
                          padding: const EdgeInsets.all(8),
                          itemBuilder: (context, index) {
                            final order = _filteredOrders[index];
                            final customer = _getCustomer(order.customerId);
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: _getStatusColor(order.status) ==
                                          'green'
                                      ? Colors.green
                                      : Colors.orange,
                                  child: const Icon(Icons.local_laundry_service,
                                      color: Colors.white, size: 20),
                                ),
                                title: Text(
                                  customer?.name ?? 'Pelanggan Tidak Diketahui',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${order.serviceType} - ${order.weight} kg'),
                                    Text(
                                      'Rp ${order.price.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                trailing: Chip(
                                  label: Text(
                                    order.status,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  backgroundColor: _getStatusColor(order.status) ==
                                          'green'
                                      ? Colors.green.shade100
                                      : Colors.orange.shade100,
                                ),
                                onTap: () async {
                                  final result = await Navigator.pushNamed(
                                    context,
                                    AppRoutes.orderDetail,
                                    arguments: order.id,
                                  );
                                  if (result == true) _loadOrders();
                                },
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

