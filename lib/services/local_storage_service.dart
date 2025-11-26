import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';

class LocalStorageService {
  static const _keyTransactions = 'transactions';
  static const _keyIncome = 'monthly_income';
  static const _keyDebts = 'total_debts';
  static const _keyUserType = 'user_type';

  // Guardar tipo de usuario
  Future<void> saveUserType(String userType) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserType, userType);
  }

  Future<String?> loadUserType() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserType);
  }

  // Guardar transacciones
  Future<void> saveTransactions(List<Transaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = transactions.map((t) => t.toJson()).toList();
    await prefs.setString(_keyTransactions, jsonEncode(jsonList));
  }

  // Cargar transacciones
  Future<List<Transaction>> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyTransactions);
    if (jsonString == null) return [];
    
    final jsonList = jsonDecode(jsonString) as List;
    return jsonList.map((j) => Transaction.fromJson(j)).toList();
  }

  // Guardar ingreso mensual
  Future<void> saveIncome(double income) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyIncome, income);
  }

  Future<double> loadIncome() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keyIncome) ?? 0.0;
  }

  // Guardar deudas
  Future<void> saveDebts(double debts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyDebts, debts);
  }

  Future<double> loadDebts() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keyDebts) ?? 0.0;
  }
}
