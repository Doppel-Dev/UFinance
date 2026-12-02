import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class AIMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  AIMessage({required this.text, required this.isUser, required this.timestamp});
}

class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final TextEditingController _inputController = TextEditingController();
  final List<AIMessage> _messages = [
    AIMessage(
      text: '¡Hola! Soy tu asistente financiero impulsado por GPT-5. He analizado tus movimientos recientes de este mes.\n\n¿En qué puedo ayudarte hoy?',
      isUser: false,
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
  ];

  void _sendMessage([String? quickPrompt]) {
    final query = quickPrompt ?? _inputController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _messages.add(AIMessage(text: query, isUser: true, timestamp: DateTime.now()));
      if (quickPrompt == null) _inputController.clear();
    });

    // Inferencia IA Contextual Fintech
    Future.delayed(const Duration(milliseconds: 600), () {
      String aiReply = '';
      final lower = query.toLowerCase();

      if (lower.contains('dónde gasto') || lower.contains('donde gasto')) {
        aiReply = '📊 Según tu historial offline:\n\nEl 42% de tus gastos corresponden a Alimentación (\$342.50).\nLe siguen Transporte con un 23% y Hogar con 15%.';
      } else if (lower.contains('ahorrar más') || lower.contains('ahorrar')) {
        aiReply = '💡 Plan de Optimización Inteligente:\n\nSi reduces un 15% tus gastos en Restaurantes y Cafeterías, podrías ahorrar \$80.000 adicionales al mes, lo que aceleraría tu meta "Vacaciones Japón" en 2.3 meses.';
      } else if (lower.contains('predicción') || lower.contains('futuros')) {
        aiReply = '🔮 Proyección de Flujo de Caja:\n\nAl ritmo actual de gasto diario (\$42.30/día), proyectamos un balance positivo final de mes de \$2,240.00 disponible para canalizar a tu Fondo de Emergencia.';
      } else {
        aiReply = 'Entendido. He registrado esta variable en tu modelo predictivo local. Tu ratio de ahorro actual se mantiene en un saludable 48% de tus ingresos totales.';
      }

      setState(() {
        _messages.add(AIMessage(text: aiReply, isUser: false, timestamp: DateTime.now()));
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.of(context).background,
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: AppColors.secondary, size: 22),
            SizedBox(width: 8),
            Text('FinTrack AI Assistant', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
      ),
      body: Column(
        children: [
          // Quick prompt suggestion pills
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: [
                _buildQuickPill('¿Dónde gasto más dinero?'),
                _buildQuickPill('¿Cómo puedo ahorrar más?'),
                _buildQuickPill('Predicción de gastos futuros'),
              ],
            ),
          ),
          const Divider(height: 1, color: Colors.white12),

          // Message history
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return Align(
                  alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: msg.isUser ? AppColors.primary : AppColors.darkCard,
                      borderRadius: BorderRadius.circular(18).copyWith(
                        bottomRight: msg.isUser ? const Radius.circular(0) : const Radius.circular(18),
                        bottomLeft: !msg.isUser ? const Radius.circular(0) : const Radius.circular(18),
                      ),
                      border: msg.isUser ? null : Border.all(color: Colors.white10),
                    ),
                    child: Text(
                      msg.text,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.4,
                        fontWeight: msg.isUser ? FontWeight.w500 : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Input area
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.darkSurface,
              border: Border(top: BorderSide(color: Colors.white10)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Pregúntale a tu asistente financiero...',
                      hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
                      filled: true,
                      fillColor: AppColors.darkCard,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  style: IconButton.styleFrom(backgroundColor: AppColors.primary),
                  icon: const Icon(Icons.arrow_upward, color: Colors.white),
                  onPressed: () => _sendMessage(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickPill(String title) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        backgroundColor: AppColors.darkCardElevation,
        label: Text(title, style: const TextStyle(fontSize: 12, color: Colors.white70)),
        onPressed: () => _sendMessage(title),
      ),
    );
  }
}
