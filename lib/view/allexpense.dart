// lib/view/all_expenses_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:rbrickstest2/model/expense_model.dart';
import 'package:rbrickstest2/service/expense_service.dart';

class AllExpensesScreen extends StatefulWidget {
  const AllExpensesScreen({super.key});
  @override
  State<AllExpensesScreen> createState() => _AllExpensesScreenState();
}

class _AllExpensesScreenState extends State<AllExpensesScreen> {
  final ExpenseService _service = ExpenseService();
  List<UserExpense> _list = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _list = await _service.getAll();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _confirmDelete(UserExpense e) async {
    final ok = await showDialog<bool>(
      context: context,
      builder:
          (c) => AlertDialog(
            title: const Text('Delete'),
            content: Text('Delete "${e.name}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Yes'),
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

  Icon _iconForCategory(String cat) {
    switch (cat) {
      case 'Food':
        return const Icon(Icons.fastfood);
      case 'Transport':
        return const Icon(Icons.directions_car);
      case 'Shopping':
        return const Icon(Icons.shopping_bag);
      case 'Bills':
        return const Icon(Icons.receipt_long);
      case 'Entertainment':
        return const Icon(Icons.movie);
      default:
        return const Icon(Icons.category);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Expenses')),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _list.isEmpty
              ? const Center(child: Text('No expenses yet'))
              : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _list.length,
                itemBuilder: (ctx, i) {
                  final e = _list[i];
                  return Slidable(
                    key: ValueKey(e.id),
                    endActionPane: ActionPane(
                      motion: const ScrollMotion(),
                      children: [
                        SlidableAction(
                          onPressed: (ctx) => _confirmDelete(e),
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          icon: Icons.delete,
                          label: 'Delete',
                        ),
                      ],
                    ),
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: _iconForCategory(e.category),
                        ),
                        title: Text(e.name),
                        subtitle: Text(DateFormat.yMMMd().format(e.date)),
                        trailing: Text('₹ ${e.amount.toStringAsFixed(2)}'),
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
