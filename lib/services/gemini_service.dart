// lib/services/gemini_service.dart
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  late final GenerativeModel _model;
  late final ChatSession _chat;

  GeminiService(String apiKey) {
    _model = GenerativeModel(
      model: 'gemini-2.0-flash',  // ✅ Disponible en nivel gratuito
      apiKey: apiKey,
    );
    _chat = _model.startChat();
  }

  // Enviar mensaje al chatbot
  Future<String> sendMessage(String message, {String? context}) async {
    try {
      final prompt = context != null 
          ? '$context\n\nUsuario: $message'
          : message;
      
      final response = await _chat.sendMessage(Content.text(prompt));
      return response.text ?? 'Sin respuesta';
    } catch (e) {
      return 'Error: ${e.toString()}';
    }
  }

  // Analizar finanzas (función especializada)
  Future<String> analyzeFinances({
    required double income,
    required double expenses,
    required double debts,
  }) async {
    final prompt = '''
Eres un asesor financiero experto. Analiza esta situación:

💰 Ingreso mensual: \$${income.toStringAsFixed(2)}
💸 Gastos mensuales: \$${expenses.toStringAsFixed(2)}
💳 Deudas totales: \$${debts.toStringAsFixed(2)}

Responde en máximo 150 palabras con:
1. Un diagnóstico breve
2. Una recomendación práctica
3. Un plan de ahorro específico
''';

    return sendMessage(prompt);
  }
}