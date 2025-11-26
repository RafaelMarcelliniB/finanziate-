import 'package:flutter/material.dart';
import '../services/gemini_service.dart';
import '../services/local_storage_service.dart';
import 'chat_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final storage = LocalStorageService();
  late final GeminiService gemini;
  
  double income = 0;
  double expenses = 0;
  double debts = 0;

  @override
  void initState() {
    super.initState();
    gemini = GeminiService('AIzaSyDJexJMFACfiMJJaGQbZ3Gs5rMGqP4uBrI'); // ⚠️ CAMBIAR
    _loadData();
  }

  Future<void> _loadData() async {
    final loadedIncome = await storage.loadIncome();
    final loadedDebts = await storage.loadDebts();
    final transactions = await storage.loadTransactions();
    final loadedExpenses = transactions
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);

    setState(() {
      income = loadedIncome;
      debts = loadedDebts;
      expenses = loadedExpenses;
    });
  }

  @override
  Widget build(BuildContext context) {
    final available = income - expenses - (debts / 12);

    return Scaffold(
      appBar: AppBar(
        title: const Text('💰 FINANZIATE+'),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildCard('Ingreso Mensual', income, Colors.green),
            _buildCard('Gastos', expenses, Colors.orange),
            _buildCard('Deudas Totales', debts, Colors.red),
            _buildCard('Disponible', available, Colors.blue),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatView(
                      gemini: gemini,
                      storage: storage,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.chat),
              label: const Text('Hablar con el Asistente'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.all(16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(String title, double amount, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 16)),
            Text(
              '\$${amount.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}