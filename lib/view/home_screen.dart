// lib/view/home_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:fl_chart/fl_chart.dart';
import 'package:rbrickstest2/model/expense_model.dart';
import 'package:rbrickstest2/service/expense_service.dart';
import 'package:rbrickstest2/view/addExpense_screen.dart';
import 'package:rbrickstest2/view/allexpense.dart'; // optional; used if you want chart

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ExpenseService _service = ExpenseService();
  List<UserExpense> _recent = [];
  double _weeklyTotal = 0.0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _recent = await _service.getLatest10();
      // compute weekly total from recent or fetch all if you prefer server-side
      final now = DateTime.now();
      final weekStart = now.subtract(Duration(days: now.weekday - 1));
      _weeklyTotal = _recent
          .where((e) => e.date.isAfter(weekStart))
          .fold(0.0, (s, e) => s + e.amount);
    } catch (e) {
      debugPrint('Load error: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Icon _iconForCategory(String cat) {
    switch (cat) {
      case 'Food':
        return const Icon(Icons.fastfood, color: Colors.white);
      case 'Transport':
        return const Icon(Icons.directions_car, color: Colors.white);
      case 'Shopping':
        return const Icon(Icons.shopping_bag, color: Colors.white);
      case 'Bills':
        return const Icon(Icons.receipt_long, color: Colors.white);
      case 'Entertainment':
        return const Icon(Icons.movie, color: Colors.white);
      default:
        return const Icon(Icons.category, color: Colors.white);
    }
  }

  Future<void> _onDelete(UserExpense e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder:
          (c) => AlertDialog(
            title: const Text('Delete expense'),
            content: Text('Delete "${e.name}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
    if (ok == true) {
      try {
        await _service.delete(e.id!);
        await _load();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Deleted')));
      } catch (err) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Delete failed: $err')));
      }
    }
  }

  // optional: basic weekly bar chart data creator (last 7 days)
  List<BarChartGroupData> _makeWeeklyBars() {
    final now = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day - (6 - i)),
    );
    final totals =
        days.map((d) {
          return _recent
              .where(
                (e) =>
                    e.date.year == d.year &&
                    e.date.month == d.month &&
                    e.date.day == d.day,
              )
              .fold(0.0, (s, e) => s + e.amount);
        }).toList();
    return List.generate(
      7,
      (i) => BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(fromY: 0, toY: totals[i], color: Colors.blueAccent),
        ],
      ),
    );
    ;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AllExpensesScreen()),
              );
              _load();
            },
          ),
        ],
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                onRefresh: _load,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Weekly Total',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '₹ ${_weeklyTotal.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              ElevatedButton.icon(
                                onPressed: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const AllExpensesScreen(),
                                    ),
                                  );
                                  _load();
                                },
                                icon: const Icon(Icons.open_in_new),
                                label: const Text('View All'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Optional: weekly bar chart (simple)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Last 7 days',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 140,
                                child: BarChart(
                                  BarChartData(
                                    alignment: BarChartAlignment.spaceAround,
                                    barTouchData: BarTouchData(enabled: false),
                                    titlesData: FlTitlesData(
                                      leftTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: false,
                                        ),
                                      ),
                                      topTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: false,
                                        ),
                                      ),
                                      rightTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: false,
                                        ),
                                      ),
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          getTitlesWidget: (value, meta) {
                                            final labels = [
                                              'Sun',
                                              'Mon',
                                              'Tue',
                                              'Wed',
                                              'Thu',
                                              'Fri',
                                              'Sat',
                                            ];
                                            final index = value.toInt().clamp(
                                              0,
                                              6,
                                            );
                                            return SideTitleWidget(
                                              child: Text(
                                                labels[index],
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                ),
                                              ),
                                              axisSide: AxisSide.bottom,
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                    gridData: FlGridData(show: false),
                                    borderData: FlBorderData(show: false),
                                    barGroups: _makeWeeklyBars(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Recent Transactions',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(height: 8),

                      if (_recent.isEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('No transactions yet. Tap + to add.'),
                        ),
                      ] else
                        ..._recent.map((e) {
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.blueAccent,
                                child: _iconForCategory(e.category),
                              ),
                              title: Text(
                                e.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(DateFormat.yMMMd().format(e.date)),
                              trailing: Text(
                                '₹ ${e.amount.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onLongPress: () => _onDelete(e),
                            ),
                          );
                        }).toList(),
                    ],
                  ),
                ),
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
          );
          if (added == true) _load();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
