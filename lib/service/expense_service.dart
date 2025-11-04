// lib/services/expense_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:rbrickstest2/model/expense_model.dart';

class ExpenseService {
  // >> CHANGE THIS to match your environment:
  // - Android emulator: use http://10.0.2.2:8080
  // - iOS simulator: use http://localhost:8080
  // - Real device: use http://YOUR_PC_IP:8080 (e.g. http://192.168.1.10:8080)
  final String host = "http://localhost:9090";

  String get baseUrl => "$host/api/expenses";

  Future<List<UserExpense>> getAll() async {
    final res = await http.get(Uri.parse(baseUrl));
    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => UserExpense.fromJson(e)).toList();
    }
    throw Exception('Failed to load expenses (all). Status: ${res.statusCode}');
  }

  Future<List<UserExpense>> getLatest10() async {
    final res = await http.get(Uri.parse('$baseUrl/latest'));
    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => UserExpense.fromJson(e)).toList();
    }
    throw Exception(
      'Failed to load latest expenses. Status: ${res.statusCode}',
    );
  }

  Future<UserExpense> create(UserExpense expense) async {
    final res = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(expense.toJson()),
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      return UserExpense.fromJson(jsonDecode(res.body));
    }
    throw Exception(
      'Failed to create expense. Status: ${res.statusCode} Body: ${res.body}',
    );
  }

  Future<void> delete(int id) async {
    final res = await http.delete(Uri.parse('$baseUrl/$id'));
    if (res.statusCode == 200 || res.statusCode == 204) return;
    throw Exception('Failed to delete expense. Status: ${res.statusCode}');
  }
}
