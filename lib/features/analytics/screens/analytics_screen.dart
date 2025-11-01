import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/database/database_helper.dart';
import '../../../shared/widgets/main_layout.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final DatabaseHelper _db = DatabaseHelper.instance;
  bool _isLoading = true;

  // Daily Revenue Data
  List<Map<String, dynamic>> _dailyRevenue = [];

  // Service Breakdown Data
  Map<String, double> _serviceBreakdown = {};

  // Customer Frequency Data
  List<Map<String, dynamic>> _customerFrequency = [];

  // Monthly Summary
  double _monthlyRevenue = 0;
  int _totalOrders = 0;
  int _totalCustomers = 0;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() => _isLoading = true);

    try {
      // Get daily revenue for last 7 days
      final now = DateTime.now();
      final sevenDaysAgo = now.subtract(const Duration(days: 6));
      _dailyRevenue = [];
      for (int i = 0; i < 7; i++) {
        final date = sevenDaysAgo.add(Duration(days: i));
        final revenue = await _db.getRevenueByDateRange(date, date);
        _dailyRevenue.add({
          'date': date,
          'revenue': revenue,
        });
      }

      // Get service breakdown
      _serviceBreakdown = await _db.getServiceTypeBreakdown();

      // Get customer frequency
      _customerFrequency = await _db.getCustomerFrequency();

      // Get monthly summary
      final firstDayOfMonth = DateTime(now.year, now.month, 1);
      final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);
      _monthlyRevenue = await _db.getRevenueByDateRange(
          firstDayOfMonth, lastDayOfMonth);
      final orders = await _db.getAllOrders();
      _totalOrders = orders
          .where((o) =>
              o.date.isAfter(firstDayOfMonth) &&
              o.date.isBefore(lastDayOfMonth.add(const Duration(days: 1))))
          .length;
      final customers = await _db.getAllCustomers();
      _totalCustomers = customers.length;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading analytics: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      title: AppStrings.analytics,
      currentIndex: 3,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _loadAnalytics,
        ),
      ],
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAnalytics,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMonthlySummary(),
                    const SizedBox(height: 24),
                    _buildDailyRevenueChart(),
                    const SizedBox(height: 24),
                    _buildServiceBreakdown(),
                    const SizedBox(height: 24),
                    _buildCustomerFrequency(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildMonthlySummary() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.monthlySummary,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    'Pendapatan',
                    'Rp ${_monthlyRevenue.toStringAsFixed(0)}',
                    Icons.currency_exchange,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildSummaryItem(
                    'Pesanan',
                    _totalOrders.toString(),
                    Icons.receipt_long,
                    Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSummaryItem(
              'Total Pelanggan',
              _totalCustomers.toString(),
              Icons.people,
              Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 18, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyRevenueChart() {
    if (_dailyRevenue.isEmpty) {
      return const SizedBox.shrink();
    }

    final maxRevenue = _dailyRevenue
            .map((e) => e['revenue'] as double)
            .reduce((a, b) => a > b ? a : b) *
        1.2;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.dailyRevenue,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxRevenue,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= 0 &&
                              value.toInt() < _dailyRevenue.length) {
                            final date =
                                _dailyRevenue[value.toInt()]['date'] as DateTime;
                            return Text(
                              DateFormat('dd/MM').format(date),
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          if (value <= 0) return const Text('');
                          return Text(
                            '${(value / 1000).toStringAsFixed(0)}k',
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: _dailyRevenue.asMap().entries.map((entry) {
                    final index = entry.key;
                    final revenue = entry.value['revenue'] as double;
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: revenue,
                          color: Theme.of(context).colorScheme.primary,
                          width: 20,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceBreakdown() {
    if (_serviceBreakdown.isEmpty) {
      return const SizedBox.shrink();
    }

    final total = _serviceBreakdown.values.fold(0.0, (a, b) => a + b);
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.serviceBreakdown,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ..._serviceBreakdown.entries.toList().asMap().entries.map((entry) {
              final index = entry.key;
              final serviceEntry = entry.value;
              final percentage = (serviceEntry.value / total) * 100;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          serviceEntry.key,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Rp ${serviceEntry.value.toStringAsFixed(0)} (${percentage.toStringAsFixed(1)}%)',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: percentage / 100,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                          colors[index % colors.length]),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerFrequency() {
    if (_customerFrequency.isEmpty) {
      return const SizedBox.shrink();
    }

    final topCustomers = _customerFrequency.take(5).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.customerFrequency,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ...topCustomers.map((customer) {
              final orderCount = customer['order_count'] as int;
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  child: Text(
                    (customer['name'] as String).substring(0, 1).toUpperCase(),
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimaryContainer),
                  ),
                ),
                title: Text(customer['name'] as String),
                trailing: Chip(
                  label: Text('$orderCount pesanan'),
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

