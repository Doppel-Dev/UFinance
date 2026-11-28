import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../features/data/finance_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../features/domain/entities.dart';

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  // Plantillas rápidas de servicios comunes para agregar en 1 clic
  final List<Map<String, dynamic>> _templates = [
    {
      'name': 'Netflix',
      'icon': Icons.movie_outlined,
      'color': const Color(0xFFE50914),
      'categoryId': 'cat_subs',
      'categoryName': 'Suscripciones',
      'amount': 9490.0,
      'dueDay': 5,
    },
    {
      'name': 'Spotify',
      'icon': Icons.music_note_outlined,
      'color': const Color(0xFF1DB954),
      'categoryId': 'cat_subs',
      'categoryName': 'Suscripciones',
      'amount': 4590.0,
      'dueDay': 10,
    },
    {
      'name': 'Luz Eléctrica',
      'icon': Icons.lightbulb_outline,
      'color': const Color(0xFFEAB308),
      'categoryId': 'cat_util_light',
      'categoryName': 'Luz / Electricidad',
      'amount': 25000.0,
      'dueDay': 15,
    },
    {
      'name': 'Agua Potable',
      'icon': Icons.water_drop_outlined,
      'color': const Color(0xFF0284C7),
      'categoryId': 'cat_util_water',
      'categoryName': 'Agua potable',
      'amount': 18000.0,
      'dueDay': 18,
    },
    {
      'name': 'Internet Hogar',
      'icon': Icons.wifi,
      'color': const Color(0xFF6366F1),
      'categoryId': 'cat_util_net',
      'categoryName': 'Internet / Wifi',
      'amount': 26990.0,
      'dueDay': 22,
    },
    {
      'name': 'Disney+ / Star+',
      'icon': Icons.smart_display_outlined,
      'color': const Color(0xFF113CCF),
      'categoryId': 'cat_subs',
      'categoryName': 'Suscripciones',
      'amount': 7990.0,
      'dueDay': 8,
    },
    {
      'name': 'YouTube Premium',
      'icon': Icons.play_circle_outline,
      'color': const Color(0xFFFF0000),
      'categoryId': 'cat_subs',
      'categoryName': 'Suscripciones',
      'amount': 5500.0,
      'dueDay': 12,
    },
    {
      'name': 'Gas de Cañería / Cilindro',
      'icon': Icons.local_fire_department_outlined,
      'color': const Color(0xFFEA580C),
      'categoryId': 'cat_serv',
      'categoryName': 'Servicios Básicos',
      'amount': 22000.0,
      'dueDay': 20,
    },
  ];

  void _showAddEditSubscriptionDialog(BuildContext context, {SubscriptionEntity? editSub}) {
    final state = ref.read(financeProvider);
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final thousandFormatter = NumberFormat('#,##0', 'es_CL');

    final nameCtrl = TextEditingController(text: editSub?.name ?? '');
    final amountCtrl = TextEditingController(
      text: editSub != null ? thousandFormatter.format(editSub.amount) : '',
    );
    final dayCtrl = TextEditingController(text: editSub?.dueDay.toString() ?? '1');
    final notesCtrl = TextEditingController(text: editSub?.notes ?? '');

    Color selectedColor = editSub?.color ?? const Color(0xFFE50914);
    IconData selectedIcon = editSub?.icon ?? Icons.subscriptions;
    String selectedCatId = editSub?.categoryId ?? 'cat_subs';

    final iconsList = [
      Icons.subscriptions,
      Icons.movie,
      Icons.music_note,
      Icons.lightbulb,
      Icons.water_drop,
      Icons.wifi,
      Icons.local_fire_department,
      Icons.fitness_center,
      Icons.school,
      Icons.cloud_outlined,
      Icons.newspaper,
      Icons.security,
    ];

    final colorsList = [
      const Color(0xFFE50914), // Netflix Red
      const Color(0xFF1DB954), // Spotify Green
      const Color(0xFFEAB308), // Light Yellow
      const Color(0xFF0284C7), // Water Blue
      const Color(0xFF6366F1), // Internet Indigo
      const Color(0xFF8B5CF6), // Purple
      const Color(0xFFEC4899), // Pink
      const Color(0xFF10B981), // Emerald
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            backgroundColor: colors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Row(
              children: [
                Icon(editSub != null ? Icons.edit_note : Icons.add_card, color: colors.primary),
                const SizedBox(width: 8),
                Text(
                  editSub != null ? 'Editar Suscripción' : 'Nueva Suscripción / Servicio',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Nombre del servicio:', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      hintText: 'Ej. Netflix, Luz Enel, Agua Andinas...',
                      filled: true,
                      fillColor: colors.card,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 14),

                  Text('Costo en ${state.selectedCurrency.name}:', style: const TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      prefixText: '${state.selectedCurrency.symbol} ',
                      hintText: 'Ej. 9.490',
                      filled: true,
                      fillColor: colors.card,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                    onChanged: (value) {
                      final clean = value.replaceAll(RegExp(r'[^0-9]'), '');
                      if (clean.isNotEmpty) {
                        final val = int.tryParse(clean);
                        if (val != null) {
                          final f = thousandFormatter.format(val);
                          if (f != value) {
                            amountCtrl.value = TextEditingValue(
                              text: f,
                              selection: TextSelection.collapsed(offset: f.length),
                            );
                          }
                        }
                      }
                    },
                  ),
                  const SizedBox(height: 14),

                  const Text('Día de vencimiento / cobro (1 al 31):', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: dayCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Día del mes (ej. 5 o 20)',
                      filled: true,
                      fillColor: colors.card,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 14),

                  const Text('Icono representativo:', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: iconsList.map((ic) {
                      final isSel = selectedIcon == ic;
                      return InkWell(
                        onTap: () => setDialogState(() => selectedIcon = ic),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSel ? colors.primary : (isDark ? colors.card : const Color(0xFFE2E8F0)),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(ic, color: isSel ? Colors.white : (isDark ? Colors.white70 : Colors.black87), size: 20),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  const Text('Color distintivo:', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: colorsList.map((col) {
                      final isSel = selectedColor == col;
                      return InkWell(
                        onTap: () => setDialogState(() => selectedColor = col),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: col,
                            shape: BoxShape.circle,
                            border: isSel ? Border.all(color: isDark ? Colors.white : Colors.black87, width: 2.5) : null,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  const Text('Nota o detalle opcional:', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: notesCtrl,
                    decoration: InputDecoration(
                      hintText: 'Ej. Plan familiar, Cuenta RUT...',
                      filled: true,
                      fillColor: colors.card,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  final cleanAmount = amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
                  final amount = double.tryParse(cleanAmount) ?? 0.0;
                  final day = (int.tryParse(dayCtrl.text.trim()) ?? 1).clamp(1, 31);

                  if (name.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ingresa el nombre del servicio')),
                    );
                    return;
                  }

                  if (amount <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ingresa un monto válido mayor a 0')),
                    );
                    return;
                  }

                  final cat = state.categories.firstWhere(
                    (c) => c.id == selectedCatId,
                    orElse: () => state.categories.first,
                  );

                  if (editSub != null) {
                    final updated = editSub.copyWith(
                      name: name,
                      amount: amount,
                      dueDay: day,
                      categoryId: cat.id,
                      categoryName: cat.name,
                      icon: selectedIcon,
                      color: selectedColor,
                      notes: notesCtrl.text.trim().isNotEmpty ? notesCtrl.text.trim() : null,
                    );
                    ref.read(financeProvider.notifier).updateSubscription(updated);
                  } else {
                    final newSub = SubscriptionEntity(
                      id: 'sub_${DateTime.now().millisecondsSinceEpoch}',
                      name: name,
                      amount: amount,
                      dueDay: day,
                      categoryId: cat.id,
                      categoryName: cat.name,
                      icon: selectedIcon,
                      color: selectedColor,
                      notes: notesCtrl.text.trim().isNotEmpty ? notesCtrl.text.trim() : null,
                    );
                    ref.read(financeProvider.notifier).addSubscription(newSub);
                  }

                  Navigator.of(ctx).pop();
                },
                child: Text(
                  editSub != null ? 'Guardar Cambios' : 'Agregar Servicio',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _addFromTemplate(Map<String, dynamic> tpl) {
    final sub = SubscriptionEntity(
      id: 'sub_${DateTime.now().millisecondsSinceEpoch}_${tpl['name']}',
      name: tpl['name'] as String,
      amount: tpl['amount'] as double,
      dueDay: tpl['dueDay'] as int,
      categoryId: tpl['categoryId'] as String,
      categoryName: tpl['categoryName'] as String,
      icon: tpl['icon'] as IconData,
      color: tpl['color'] as Color,
    );
    ref.read(financeProvider.notifier).addSubscription(sub);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${sub.name} agregado a tus suscripciones'),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeProvider);
    final colors = AppColors.of(context);
    final formatter = state.currencyFormatter;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subs = state.subscriptions;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Suscripciones y Servicios', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, color: AppColors.primary, size: 28),
            tooltip: 'Añadir suscripción',
            onPressed: () => _showAddEditSubscriptionDialog(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tarjeta Hero: Resumen de Gasto Fijo Mensual
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: colors.cardGradient,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: isDark ? colors.primary.withValues(alpha: 0.25) : const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? colors.primary.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.04),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Servicios Fijos / Mes',
                        style: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${subs.where((s) => s.isActive).length} Activas',
                          style: TextStyle(fontSize: 11, color: colors.primary, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatter.format(state.totalMonthlySubscriptions),
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Gastos recurrentes programados para el mes',
                    style: TextStyle(fontSize: 11, color: isDark ? Colors.white54 : const Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Plantillas rápidas de 1 clic si tiene pocas o ninguna
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Agregar Rápido (1 Clic)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _templates.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final tpl = _templates[index];
                  final alreadyAdded = subs.any((s) => s.name.toLowerCase() == (tpl['name'] as String).toLowerCase());

                  return ActionChip(
                    avatar: Icon(tpl['icon'] as IconData, size: 16, color: tpl['color'] as Color),
                    label: Text(tpl['name'] as String),
                    backgroundColor: alreadyAdded
                        ? (isDark ? colors.card.withValues(alpha: 0.5) : const Color(0xFFE2E8F0))
                        : (isDark ? colors.card : Colors.white),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                    side: BorderSide(color: (tpl['color'] as Color).withValues(alpha: 0.3)),
                    onPressed: alreadyAdded ? null : () => _addFromTemplate(tpl),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Lista de Suscripciones Activas
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tus Suscripciones y Pagos Fijos',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A)),
                ),
                TextButton.icon(
                  onPressed: () => _showAddEditSubscriptionDialog(context),
                  icon: const Icon(Icons.add, size: 16, color: AppColors.primary),
                  label: const Text('Personalizada', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (subs.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    Icon(Icons.subscriptions_outlined, size: 48, color: isDark ? Colors.white30 : Colors.black26),
                    const SizedBox(height: 12),
                    Text(
                      'No tienes servicios agregados aún',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isDark ? Colors.white70 : Colors.black87),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Usa los botones rápidos de arriba para añadir Netflix, Luz, Agua o Internet en 1 segundo.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: isDark ? Colors.white38 : Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              )
            else
              ...subs.map((sub) {
                final days = sub.daysUntilDue;
                String dueText;
                Color dueColor;
                if (days == 0) {
                  dueText = '¡Vence hoy!';
                  dueColor = AppColors.error;
                } else if (days <= 3) {
                  dueText = 'Vence en $days días';
                  dueColor = AppColors.warning;
                } else {
                  dueText = 'Vence día ${sub.dueDay} (en $days d)';
                  dueColor = isDark ? Colors.white54 : Colors.black54;
                }

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: sub.isActive
                          ? (isDark ? colors.primary.withValues(alpha: 0.15) : const Color(0xFFE2E8F0))
                          : (isDark ? Colors.white10 : Colors.black12),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: sub.color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(sub.icon, color: sub.color, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      sub.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                                        decoration: sub.isActive ? null : TextDecoration.lineThrough,
                                      ),
                                    ),
                                    if (!sub.isActive) ...[
                                      const SizedBox(width: 6),
                                      const Text('(Pausado)', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.calendar_today, size: 12, color: dueColor),
                                    const SizedBox(width: 4),
                                    Text(dueText, style: TextStyle(fontSize: 12, color: dueColor, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                                if (sub.notes != null && sub.notes!.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(sub.notes!, style: const TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic)),
                                ],
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                formatter.format(sub.amount),
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                                ),
                              ),
                              const Text('mensual', style: TextStyle(fontSize: 10, color: Colors.grey)),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Botón de Pagar Ahora / Registrar en Balance
                          TextButton.icon(
                            style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
                            icon: const Icon(Icons.check_circle_outline, size: 16, color: AppColors.success),
                            label: const Text('Registrar Pago', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 12)),
                            onPressed: () {
                              ref.read(financeProvider.notifier).registerSubscriptionPayment(sub);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Pago de ${sub.name} por ${formatter.format(sub.amount)} registrado en Gastos'),
                                  backgroundColor: AppColors.success,
                                ),
                              );
                            },
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(
                                  sub.isActive ? Icons.pause_circle_outline : Icons.play_circle_outline,
                                  size: 20,
                                  color: Colors.grey,
                                ),
                                tooltip: sub.isActive ? 'Pausar cobro' : 'Activar cobro',
                                onPressed: () => ref.read(financeProvider.notifier).toggleSubscriptionActive(sub.id),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20, color: Colors.grey),
                                tooltip: 'Editar',
                                onPressed: () => _showAddEditSubscriptionDialog(context, editSub: sub),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                                tooltip: 'Eliminar',
                                onPressed: () => ref.read(financeProvider.notifier).deleteSubscription(sub.id),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
