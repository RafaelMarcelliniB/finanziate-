// lib/services/gemini_service.dart
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  late final GenerativeModel _model;
  late final ChatSession _chat;
  final String _userType;

  GeminiService(String apiKey, {String userType = 'personal'}) : _userType = userType {
    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: apiKey,
    );
    _chat = _model.startChat();
  }

  // Enviar mensaje al chatbot con restricciones
  Future<String> sendMessage(String message, {String? context}) async {
    try {
      final systemPrompt = _buildSystemPrompt(context);
      final prompt = '$systemPrompt\n\nPregunta del usuario: $message';
      
      final response = await _chat.sendMessage(Content.text(prompt));
      return _cleanResponse(response.text ?? 'Sin respuesta');
    } catch (e) {
      return 'Disculpa, no pude procesar tu pregunta. Por favor intenta de nuevo con una pregunta sobre finanzas.';
    }
  }

  String _buildSystemPrompt(String? context) {
    final typeGuidance = _userType == 'personal'
        ? 'Soy un asesor para finanzas personales'
        : 'Soy un asesor para pequeños negocios y emprendimientos';

    return '''Eres un asesor financiero profesional y amable. Tu nombre es FINANZIATE+.

COMPORTAMIENTO:
- $typeGuidance
- Responde SOLO preguntas sobre: presupuestos, gastos, ahorro, deudas, inversión, ingresos, flujo de caja
- Si la pregunta NO es sobre finanzas, di: "Disculpa, solo puedo ayudarte con preguntas sobre finanzas y presupuestos."
- IMPORTANTE: Usa siempre "S/" para moneda. NUNCA uses "formato dolares"
- Responde en texto PLANO sin asteriscos, sin markdown, sin emojis especiales
- Sé claro, conciso y práctico
- Proporciona consejos útiles y específicos

${context ?? ''}

Recuerda: Sin asteriscos, sin markdown, texto plano solamente.''';
  }

  // Analizar finanzas (función especializada)
  Future<String> analyzeFinances({
    required double income,
    required double expenses,
    required double debts,
  }) async {
    final context = '''CONTEXTO FINANCIERO DEL USUARIO:
Ingreso mensual: S/ ${income.toStringAsFixed(2)}
Gastos mensuales: S/ ${expenses.toStringAsFixed(2)}
Deudas totales: S/ ${debts.toStringAsFixed(2)}
Disponible: S/ ${(income - expenses - (debts / 12)).toStringAsFixed(2)}''';

    final prompt = '''$context

Proporciona un análisis conciso (máximo 150 palabras) con:
1. Estado actual de las finanzas
2. Una recomendación práctica
3. Un consejo de ahorro

Responde en texto plano, sin asteriscos.''';

    return sendMessage(prompt);
  }

  // Limpiar respuestas
  String _cleanResponse(String text) {
    // Eliminar asteriscos usados para markdown
    text = text.replaceAll(RegExp(r'\*+'), '');
    // Eliminar almohadillas de headers
    text = text.replaceAll(RegExp(r'^#+\s', multiLine: true), '');
    // Eliminar guiones al inicio de línea (para listas)
    text = text.replaceAll(RegExp(r'^-\s', multiLine: true), '• ');
    text = text.replaceAll(RegExp(r'^\d+\.\s', multiLine: true), '• ');
    // Reemplazar $ con S/ si aparece
    text = text.replaceAll('\$', 'S/');
    // Eliminar saltos de línea excesivos
    text = text.replaceAll('\n\n\n+', '\n\n');
    // Limpiar espacios en blanco extras
    text = text.trim();
    
    return text;
  }
}
