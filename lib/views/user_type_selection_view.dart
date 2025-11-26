import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';
import 'home_view.dart';

class UserTypeSelectionView extends StatefulWidget {
  const UserTypeSelectionView({super.key});

  @override
  State<UserTypeSelectionView> createState() => _UserTypeSelectionViewState();
}

class _UserTypeSelectionViewState extends State<UserTypeSelectionView> {
  final storage = LocalStorageService();
  bool _isLoading = false;

  Future<void> _selectUserType(String userType) async {
    setState(() => _isLoading = true);

    // Guardar tipo de usuario
    await storage.saveUserType(userType);

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeView(userType: userType),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Logo/Título
              Text(
                'FINANZIATE+',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E3A8A),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Tu Asesor Financiero Inteligente',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 48),

              // Texto introductorio
              Text(
                'Selecciona tu tipo de perfil',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Esto nos ayudará a personalizar tus recomendaciones financieras',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 32),

              // Opción 1: Personal
              _buildOptionCard(
                title: 'Uso Personal',
                description: 'Gestiona tus finanzas personales y presupuesto familiar',
                icon: Icons.person,
                onTap: () => _selectUserType('personal'),
                color: const Color(0xFF3B82F6),
              ),
              const SizedBox(height: 16),

              // Opción 2: Emprendedor
              _buildOptionCard(
                title: 'Emprendedor',
                description: 'Administra las finanzas de tu pequeño negocio',
                icon: Icons.business,
                onTap: () => _selectUserType('entrepreneur'),
                color: const Color(0xFF10B981),
              ),

              const Spacer(),

              // Footer
              Text(
                'Puedes cambiar esta selección en configuración más adelante',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: _isLoading ? null : onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withOpacity(0.3),
              width: 2,
            ),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.bottomRight,
                child: Icon(
                  Icons.arrow_forward,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
