import 'package:flutter/material.dart';
import '../services/gemini_service.dart';
import '../services/local_storage_service.dart';
import 'chat_view.dart';

class HomeView extends StatefulWidget {
  final String userType;

  const HomeView({required this.userType, super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final storage = LocalStorageService();
  late final GeminiService gemini;

  double income = 0;
  double expenses = 0;
  double debts = 0;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    gemini = GeminiService('AIzaSyCK0pKuOl2Z9o0igofNXNG8l8bLbOUHpRE', userType: widget.userType);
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

  void _onNavigation(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final available = income - expenses - (debts / 12);
    final savingRate = income > 0 ? ((available / income) * 100) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('FINANZIATE+',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                widget.userType == 'personal' ? 'Personal' : 'Emprendedor',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Resumen financiero principal
            _buildMainSummary(available, savingRate),
            const SizedBox(height: 24),

            // Grid de métricas
            _buildMetricsGrid(),
            const SizedBox(height: 24),

            // Análisis rápido
            _buildAnalysisCard(),
            const SizedBox(height: 24),

            // Botón de chat
            _buildChatButton(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavigation,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assessment),
            label: 'Análisis',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Configuración',
          ),
        ],
      ),
    );
  }

  Widget _buildMainSummary(double available, double savingRate) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [const Color(0xFF1E3A8A), const Color(0xFF3B82F6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Disponible Este Mes',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'S/ ${available.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: (available / income).clamp(0, 1),
              backgroundColor: Colors.white24,
              valueColor: AlwaysStoppedAnimation<Color>(
                savingRate > 0 ? (Colors.green[400] ?? Colors.green) : (Colors.orange[400] ?? Colors.orange),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Tasa de ahorro: ${savingRate.toStringAsFixed(1)}%',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: [
        _buildMetricCard(
          'Ingreso Mensual',
          'S/ ${income.toStringAsFixed(2)}',
          Icons.trending_up,
          const Color(0xFF10B981),
        ),
        _buildMetricCard(
          'Gastos',
          'S/ ${expenses.toStringAsFixed(2)}',
          Icons.trending_down,
          const Color(0xFFEF4444),
        ),
        _buildMetricCard(
          'Deudas Totales',
          'S/ ${debts.toStringAsFixed(2)}',
          Icons.credit_card,
          const Color(0xFFF59E0B),
        ),
        _buildMetricCard(
          'Pago Mensual Deuda',
          'S/ ${(debts / 12).toStringAsFixed(2)}',
          Icons.receipt,
          const Color(0xFF8B5CF6),
        ),
      ],
    );
  }

  Widget _buildMetricCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisCard() {
    final ratio = income > 0 ? (expenses / income) * 100 : 0;
    final status = ratio < 50 ? '✓ Excelente' : ratio < 70 ? '⚠ Moderado' : '✗ Crítico';
    final statusColor = ratio < 50 ? Colors.green : ratio < 70 ? Colors.orange : Colors.red;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Análisis de Gastos',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Chip(
                  label: Text(status),
                  backgroundColor: statusColor.withOpacity(0.2),
                  labelStyle: TextStyle(color: statusColor),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Porcentaje de Gastos',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${ratio.toStringAsFixed(1)}%',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (ratio / 100).clamp(0, 1),
                      minHeight: 8,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatButton() {
    return ElevatedButton.icon(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatView(
              gemini: gemini,
              storage: storage,
              userType: widget.userType,
            ),
          ),
        );
      },
      icon: const Icon(Icons.chat_outlined),
      label: const Text('Consulta con tu Asesor'),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }
}
