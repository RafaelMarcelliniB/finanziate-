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
      final typeGuidance = _userType == 'personal'
          ? 'Estoy gestionando mis finanzas personales'
          : 'Estoy administrando un negocio pequeño/emprendimiento';

      final systemPrompt = '''Eres un asesor financiero profesional.

REGLAS ESTRICTAS:
1. Solo responde preguntas sobre: presupuestos, gastos, ahorro, deudas, inversión, ingresos, cash flow
2. Si la pregunta NO es sobre finanzas, responde: "Disculpa, solo puedo ayudarte con preguntas relacionadas con finanzas y presupuestos."
3. Usa "S/" para moneda, NUNCA "\$"
4. NO uses asteriscos, markdown, ni formatos especiales
5. Responde en texto plano, claro y conciso
6. Sé empático y práctico

$typeGuidance

${context ?? ''}''';

      final prompt = '$systemPrompt\n\nPregunta: $message';
      final response = await _chat.sendMessage(Content.text(prompt));
      return _cleanResponse(response.text ?? 'Sin respuesta');
    } catch (e) {
      return 'Error: No pude procesar tu pregunta. Por favor, intenta de nuevo.';
    }
  }

  // Analizar finanzas (función especializada)
  Future<String> analyzeFinances({
    required double income,
    required double expenses,
    required double debts,
  }) async {
    final typePrompt = _userType == 'personal'
        ? 'personas con finanzas personales'
        : 'emprendedores y pequeños negocios';

    final prompt = '''Eres un asesor financiero experto especializado en $typePrompt.

CONTEXTO IMPORTANTE:
- Solo responde preguntas relacionadas con finanzas
- Usa "S/" para soles (moneda peruana)
- Sé conciso y práctico
- NO uses asteriscos, markdown ni formatos especiales
- Responde en texto plano legible

Situación financiera:
- Ingreso mensual: S/ ${income.toStringAsFixed(2)}
- Gastos mensuales: S/ ${expenses.toStringAsFixed(2)}
- Deudas totales: S/ ${debts.toStringAsFixed(2)}

Proporciona análisis útil y recomendaciones prácticas en máximo 150 palabras.''';

    return sendMessage(prompt);
  }

  // Limpiar respuestas de asteriscos y markdown
  String _cleanResponse(String text) {
    // Eliminar asteriscos de markdown
    text = text.replaceAll('**', '');
    text = text.replaceAll('*', '');
    text = text.replaceAll('##', '');
    text = text.replaceAll('#', '');
    // Eliminar saltos de línea excesivos
    text = text.replaceAll('\n\n\n', '\n\n');
    return text.trim();
  }
}
