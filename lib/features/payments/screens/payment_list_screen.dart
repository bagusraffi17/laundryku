import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/database/database_helper.dart';
import '../../../shared/models/payment.dart';
import '../../../shared/models/order.dart';
import '../../../shared/models/customer.dart';
import '../../../shared/widgets/main_layout.dart';
import '../../../routes/app_routes.dart';

class PaymentListScreen extends StatefulWidget {
  const PaymentListScreen({super.key});

  @override
  State<PaymentListScreen> createState() => _PaymentListScreenState();
}

class _PaymentListScreenState extends State<PaymentListScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final TextEditingController _searchController = TextEditingController();

  List<Payment> _payments = [];
  List<Order> _orders = [];
  List<Customer> _customers = [];
  bool _isLoading = true;

  // Search & Filter
  String _searchQuery = '';
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPayments() async {
    setState(() => _isLoading = true);
    final payments = await _db.getAllPayments();
    final orders = await _db.getAllOrders();
    final customers = await _db.getAllCustomers();
    setState(() {
      _payments = payments;
      _orders = orders;
      _customers = customers;
      _isLoading = false;
    });
  }

  Order? _getOrder(int orderId) {
    try {
      return _orders.firstWhere((o) => o.id == orderId);
    } catch (e) {
      return null;
    }
  }

  Customer? _getCustomer(int customerId) {
    try {
      return _customers.firstWhere((c) => c.id == customerId);
    } catch (e) {
      return null;
    }
  }

  Future<void> _selectStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  Future<void> _selectEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _endDate = picked);
    }
  }

  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _startDate = null;
      _endDate = null;
      _searchController.clear();
    });
  }

  bool _isPaymentInDateRange(Payment payment) {
    if (_startDate == null && _endDate == null) return true;

    final paymentDate = DateTime(
      payment.paidDate.year,
      payment.paidDate.month,
      payment.paidDate.day,
    );

    if (_startDate != null) {
      final start =
          DateTime(_startDate!.year, _startDate!.month, _startDate!.day);
      if (paymentDate.isBefore(start)) return false;
    }

    if (_endDate != null) {
      final end = DateTime(_endDate!.year, _endDate!.month, _endDate!.day);
      if (paymentDate.isAfter(end)) return false;
    }

    return true;
  }

  bool _isOrderInDateRange(Order order) {
    if (_startDate == null && _endDate == null) return true;

    final orderDate =
        DateTime(order.date.year, order.date.month, order.date.day);

    if (_startDate != null) {
      final start =
          DateTime(_startDate!.year, _startDate!.month, _startDate!.day);
      if (orderDate.isBefore(start)) return false;
    }

    if (_endDate != null) {
      final end = DateTime(_endDate!.year, _endDate!.month, _endDate!.day);
      if (orderDate.isAfter(end)) return false;
    }

    return true;
  }

  List<Payment> get _filteredPayments {
    return _payments.where((payment) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final order = _getOrder(payment.orderId);
        final customer = order != null ? _getCustomer(order.customerId) : null;
        if (customer == null ||
            !customer.name.toLowerCase().contains(_searchQuery)) {
          return false;
        }
      }

      // Date filter
      if (!_isPaymentInDateRange(payment)) return false;

      return true;
    }).toList();
  }

  List<Order> get _filteredReadyOrders {
    return _orders.where((order) {
      // Status filter
      if (order.status != AppStrings.statusCompleted) return false;

      // Search filter
      if (_searchQuery.isNotEmpty) {
        final customer = _getCustomer(order.customerId);
        if (customer == null ||
            !customer.name.toLowerCase().contains(_searchQuery)) {
          return false;
        }
      }

      // Date filter
      if (!_isOrderInDateRange(order)) return false;

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      title: AppStrings.payments,
      currentIndex: 2,
      child: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            // Search & Filter Section
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.toLowerCase();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari nama pelanggan...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Date Filters
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: _selectStartDate,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey[300]!),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.calendar_today,
                                    size: 18, color: Colors.grey[600]),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _startDate == null
                                        ? 'Tanggal Mulai'
                                        : DateFormat('dd/MM/yyyy')
                                            .format(_startDate!),
                                    style: TextStyle(
                                      color: _startDate == null
                                          ? Colors.grey[600]
                                          : Colors.black,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: InkWell(
                          onTap: _selectEndDate,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey[300]!),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.calendar_today,
                                    size: 18, color: Colors.grey[600]),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _endDate == null
                                        ? 'Tanggal Akhir'
                                        : DateFormat('dd/MM/yyyy')
                                            .format(_endDate!),
                                    style: TextStyle(
                                      color: _endDate == null
                                          ? Colors.grey[600]
                                          : Colors.black,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (_startDate != null ||
                          _endDate != null ||
                          _searchQuery.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.clear_all),
                          onPressed: _clearFilters,
                          tooltip: 'Hapus Filter',
                          color: Colors.grey[700],
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const TabBar(
              tabs: [
                Tab(text: 'Semua'),
                Tab(text: 'Siap Diambil'),
                Tab(text: 'Tertunda'),
              ],
            ),
            Expanded(
              child: KeyedSubtree(
                key: ValueKey('tabs_$_searchQuery$_startDate$_endDate'),
                child: TabBarView(
                  children: [
                    _buildAllPaymentsTab(),
                    _buildReadyForPickupTab(),
                    _buildOutstandingTab(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAllPaymentsTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final filtered = _filteredPayments;

    if (_payments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.payment_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              AppStrings.noData,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Tidak ada data yang sesuai filter',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _clearFilters,
              child: const Text('Hapus Filter'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPayments,
      child: ListView.builder(
        itemCount: filtered.length,
        padding: const EdgeInsets.all(8),
        itemBuilder: (context, index) {
          final payment = filtered[index];
          final order = _getOrder(payment.orderId);
          final customer =
              order != null ? _getCustomer(order.customerId) : null;

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.green,
                child: const Icon(Icons.payment, color: Colors.white, size: 20),
              ),
              title: Text(
                customer?.name ?? 'Pelanggan Tidak Diketahui',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rp ${payment.amount.toStringAsFixed(0)}'),
                  Text(
                    DateFormat('dd/MM/yyyy').format(payment.paidDate),
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
              trailing: Chip(
                label: Text(
                  payment.paymentMethod,
                  style: const TextStyle(fontSize: 12),
                ),
                backgroundColor: Colors.blue.shade100,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildReadyForPickupTab() {
    final readyOrders = _filteredReadyOrders;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final allReadyOrders = _orders.where((order) {
      return order.status == AppStrings.statusCompleted;
    }).toList();

    if (allReadyOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Tidak ada pesanan siap diambil',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    if (readyOrders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Tidak ada data yang sesuai filter',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _clearFilters,
              child: const Text('Hapus Filter'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPayments,
      child: ListView.builder(
        itemCount: readyOrders.length,
        padding: const EdgeInsets.all(8),
        itemBuilder: (context, index) {
          final order = readyOrders[index];
          final customer = _getCustomer(order.customerId);

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.green,
                child: const Icon(Icons.check, color: Colors.white),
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
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () async {
                final result = await Navigator.pushNamed(
                  context,
                  AppRoutes.orderDetail,
                  arguments: order.id,
                );
                if (result == true) _loadPayments();
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildOutstandingTab() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadPayments,
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _getOutstandingList(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final outstandingList = snapshot.data!;

          if (outstandingList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, size: 64, color: Colors.green[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Tidak ada pembayaran tertunda',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: outstandingList.length,
            padding: const EdgeInsets.all(8),
            itemBuilder: (context, index) {
              final item = outstandingList[index];
              final order = item['order'] as Order;
              final customer = item['customer'] as Customer?;
              final outstanding = item['outstanding'] as double;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.red,
                    child: const Icon(Icons.warning, color: Colors.white),
                  ),
                  title: Text(
                    customer?.name ?? 'Pelanggan Tidak Diketahui',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total: Rp ${order.price.toStringAsFixed(0)}'),
                      Text(
                        'Tertunda: Rp ${outstanding.toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.red),
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () async {
                    final result = await Navigator.pushNamed(
                      context,
                      AppRoutes.paymentRecord,
                      arguments: order.id,
                    );
                    if (result == true) _loadPayments();
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _getOutstandingList() async {
    final outstandingList = <Map<String, dynamic>>[];

    for (final order in _orders) {
      // Apply filters
      if (_searchQuery.isNotEmpty) {
        final customer = _getCustomer(order.customerId);
        if (customer == null ||
            !customer.name.toLowerCase().contains(_searchQuery)) {
          continue;
        }
      }

      if (!_isOrderInDateRange(order)) continue;

      final totalPaid = await _db.getTotalPaidForOrder(order.id!);
      final outstanding = order.price - totalPaid;
      if (outstanding > 0) {
        final customer = _getCustomer(order.customerId);
        outstandingList.add({
          'order': order,
          'customer': customer,
          'outstanding': outstanding,
          'paid': totalPaid,
        });
      }
    }

    return outstandingList;
  }
}
