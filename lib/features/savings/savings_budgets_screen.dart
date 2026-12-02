import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../features/data/finance_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../features/domain/entities.dart';

class SavingsAndBudgetsScreen extends ConsumerWidget {
  const SavingsAndBudgetsScreen({super.key});

  void _showCategoryManagerDialog(BuildContext context, WidgetRef ref, FinanceState state) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollCtrl) {
            final categories = ref.watch(financeProvider).categories;
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Administrar Categorías', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          _showCreateCategoryDialog(context, ref, isDark);
                        },
                        icon: const Icon(Icons.add, size: 18, color: AppColors.primary),
                        label: const Text('Crear Nueva', style: TextStyle(color: AppColors.primary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Puedes eliminar cualquier categoría creada o predefinida:', style: TextStyle(color: isDark ? Colors.white60 : Colors.black54, fontSize: 13)),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollCtrl,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkCard : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: isDark ? Colors.transparent : const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: cat.color.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(cat.icon, color: cat.color, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(cat.name, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                                    Text(cat.isExpense ? 'Gasto' : 'Ingreso', style: TextStyle(fontSize: 11, color: isDark ? Colors.white54 : Colors.black45)),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                                tooltip: 'Eliminar categoría',
                                onPressed: () {
                                  ref.read(financeProvider.notifier).removeCategory(cat.id);
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showCreateCategoryDialog(BuildContext context, WidgetRef ref, bool isDark) {
    final nameCtrl = TextEditingController();
    bool isExpense = true;
    Color selectedColor = const Color(0xFF3B82F6);
    IconData selectedIcon = Icons.star;

    final iconsList = [
      Icons.shopping_cart,
      Icons.coffee,
      Icons.sports_esports,
      Icons.directions_car,
      Icons.fitness_center,
      Icons.pets,
      Icons.medical_services,
      Icons.card_giftcard,
      Icons.work,
      Icons.savings,
    ];

    final colorsList = [
      const Color(0xFFEF4444),
      const Color(0xFFF59E0B),
      const Color(0xFF10B981),
      const Color(0xFF06B6D4),
      const Color(0xFF3B82F6),
      const Color(0xFF8B5CF6),
      const Color(0xFFEC4899),
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Nueva Categoría', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Nombre de la categoría:', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      hintText: 'Ej. Mascotas, Inversión, etc.',
                      filled: true,
                      fillColor: isDark ? AppColors.darkCard : const Color(0xFFF1F5F9),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Gasto'),
                        selected: isExpense,
                        onSelected: (val) => setDialogState(() => isExpense = true),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Ingreso'),
                        selected: !isExpense,
                        onSelected: (val) => setDialogState(() => isExpense = false),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text('Icono:', style: TextStyle(fontSize: 13, color: Colors.grey)),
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
                            color: isSel ? AppColors.primary : (isDark ? AppColors.darkCard : const Color(0xFFE2E8F0)),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(ic, color: isSel ? Colors.white : (isDark ? Colors.white70 : Colors.black87), size: 20),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  const Text('Color:', style: TextStyle(fontSize: 13, color: Colors.grey)),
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
                            border: isSel ? Border.all(color: isDark ? Colors.white : Colors.black, width: 2.5) : null,
                          ),
                        ),
                      );
                    }).toList(),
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
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  if (name.isNotEmpty) {
                    final newCat = CategoryEntity(
                      id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
                      name: name,
                      icon: selectedIcon,
                      color: selectedColor,
                      isExpense: isExpense,
                      isCustom: true,
                    );
                    ref.read(financeProvider.notifier).addCategory(newCat);
                  }
                  Navigator.of(ctx).pop();
                },
                child: const Text('Crear', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddGoalDialog(BuildContext context, WidgetRef ref, bool isDark, CurrencyEntity currency) {
    final thousandFormatter = NumberFormat('#,##0', 'es_CL');
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final initialCtrl = TextEditingController(text: '0');
    Color selectedColor = AppColors.primary;
    IconData selectedIcon = Icons.savings;

    final icons = [
      Icons.savings,
      Icons.shield,
      Icons.flight_takeoff,
      Icons.directions_car,
      Icons.home,
      Icons.laptop_chromebook,
      Icons.phone_android,
      Icons.school,
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Nueva Meta de Ahorro', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Título o propósito:', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      hintText: 'Ej. Viaje a Brasil, Auto nuevo',
                      filled: true,
                      fillColor: isDark ? AppColors.darkCard : const Color(0xFFF1F5F9),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('Monto meta en ${currency.name}:', style: const TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: targetCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      prefixText: '${currency.symbol} ',
                      hintText: '1.000.000',
                      filled: true,
                      fillColor: isDark ? AppColors.darkCard : const Color(0xFFF1F5F9),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    onChanged: (value) {
                      final clean = value.replaceAll(RegExp(r'[^0-9]'), '');
                      if (clean.isNotEmpty) {
                        final val = int.tryParse(clean);
                        if (val != null) {
                          final f = thousandFormatter.format(val);
                          if (f != value) {
                            targetCtrl.value = TextEditingValue(
                              text: f,
                              selection: TextSelection.collapsed(offset: f.length),
                            );
                          }
                        }
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text('Monto inicial ahorrado (opcional):', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: initialCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      prefixText: '${currency.symbol} ',
                      filled: true,
                      fillColor: isDark ? AppColors.darkCard : const Color(0xFFF1F5F9),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                    onChanged: (value) {
                      final clean = value.replaceAll(RegExp(r'[^0-9]'), '');
                      if (clean.isNotEmpty) {
                        final val = int.tryParse(clean);
                        if (val != null) {
                          final f = thousandFormatter.format(val);
                          if (f != value) {
                            initialCtrl.value = TextEditingValue(
                              text: f,
                              selection: TextSelection.collapsed(offset: f.length),
                            );
                          }
                        }
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text('Icono:', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: icons.map((ic) {
                      final isSel = selectedIcon == ic;
                      return InkWell(
                        onTap: () => setDialogState(() => selectedIcon = ic),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSel ? AppColors.primary : (isDark ? AppColors.darkCard : const Color(0xFFE2E8F0)),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(ic, color: isSel ? Colors.white : (isDark ? Colors.white70 : Colors.black87), size: 20),
                        ),
                      );
                    }).toList(),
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
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  final title = titleCtrl.text.trim();
                  final cleanTarget = targetCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
                  final cleanInitial = initialCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');

                  final target = double.tryParse(cleanTarget) ?? 0.0;
                  final initial = double.tryParse(cleanInitial) ?? 0.0;

                  if (title.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Por favor escribe un título para la meta')),
                    );
                    return;
                  }

                  if (target <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Por favor ingresa un monto meta válido')),
                    );
                    return;
                  }

                  final newGoal = SavingGoalEntity(
                    id: 'goal_${DateTime.now().millisecondsSinceEpoch}',
                    title: title,
                    targetAmount: target,
                    currentAmount: initial,
                    targetDate: DateTime.now().add(const Duration(days: 180)),
                    icon: selectedIcon,
                    color: selectedColor,
                  );
                  ref.read(financeProvider.notifier).addSavingGoal(newGoal);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Meta "$title" guardada con éxito'),
                      backgroundColor: AppColors.success,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                  Navigator.of(ctx).pop();
                },
                child: const Text('Guardar Meta', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showContributeDialog(BuildContext context, WidgetRef ref, SavingGoalEntity goal, bool isDark, CurrencyEntity currency) {
    final thousandFormatter = NumberFormat('#,##0', 'es_CL');
    final amountCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Aportar a ${goal.title}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ingresa cuánto dinero deseas sumar a esta meta:', style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : Colors.black87)),
              const SizedBox(height: 12),
              TextField(
                controller: amountCtrl,
                autofocus: true,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  prefixText: '${currency.symbol} ',
                  hintText: '50.000',
                  filled: true,
                  fillColor: isDark ? AppColors.darkCard : const Color(0xFFF1F5F9),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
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
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                final clean = amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
                final amount = double.tryParse(clean) ?? 0.0;
                if (amount > 0) {
                  ref.read(financeProvider.notifier).contributeToSavingGoal(goal.id, amount);
                }
                Navigator.of(ctx).pop();
              },
              child: const Text('Aportar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showCategoryBudgetDialog(BuildContext context, WidgetRef ref, FinanceState state, bool isDark, [String? initialCategoryId]) {
    final expenseCats = state.categories.where((c) => c.isExpense).toList();
    if (expenseCats.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Crea al menos una categoría de gasto primero')),
      );
      return;
    }

    final thousandFormatter = NumberFormat('#,##0', 'es_CL');
    String selectedCatId = initialCategoryId ?? expenseCats.first.id;
    final existingBudget = state.categoryBudgets.where((b) => b.categoryId == selectedCatId).firstOrNull;
    final controller = TextEditingController(
      text: existingBudget != null ? thousandFormatter.format(existingBudget.limitAmount) : '50.000',
    );

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final activeCat = state.categories.firstWhere((c) => c.id == selectedCatId);
            return AlertDialog(
              backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Row(
                children: [
                  Icon(Icons.tune, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text('Límite por Categoría', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Selecciona la categoría:', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedCatId,
                        dropdownColor: isDark ? AppColors.darkCard : Colors.white,
                        isExpanded: true,
                        items: expenseCats.map((c) {
                          return DropdownMenuItem<String>(
                            value: c.id,
                            child: Row(
                              children: [
                                Icon(c.icon, color: c.color, size: 20),
                                const SizedBox(width: 10),
                                Text(c.name, style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() {
                              selectedCatId = val;
                              final existing = state.categoryBudgets.where((b) => b.categoryId == val).firstOrNull;
                              if (existing != null) {
                                controller.text = thousandFormatter.format(existing.limitAmount);
                              }
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Límite en ${state.selectedCurrency.name}:', style: const TextStyle(fontSize: 13, color: Colors.grey)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller,
                    keyboardType: TextInputType.number,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(
                      prefixText: '${state.selectedCurrency.symbol} ',
                      prefixStyle: const TextStyle(color: AppColors.primary, fontSize: 18, fontWeight: FontWeight.bold),
                      filled: true,
                      fillColor: isDark ? AppColors.darkCard : const Color(0xFFF1F5F9),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                    ),
                    onChanged: (value) {
                      final clean = value.replaceAll(RegExp(r'[^0-9]'), '');
                      if (clean.isNotEmpty) {
                        final val = int.tryParse(clean);
                        if (val != null) {
                          final f = thousandFormatter.format(val);
                          if (f != value) {
                            controller.value = TextEditingValue(
                              text: f,
                              selection: TextSelection.collapsed(offset: f.length),
                            );
                          }
                        }
                      }
                    },
                  ),
                ],
              ),
              actions: [
                if (existingBudget != null)
                  TextButton(
                    onPressed: () {
                      ref.read(financeProvider.notifier).deleteCategoryBudget(selectedCatId);
                      Navigator.of(dialogCtx).pop();
                    },
                    child: const Text('Quitar', style: TextStyle(color: AppColors.error)),
                  ),
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    final clean = controller.text.replaceAll(RegExp(r'[^0-9]'), '');
                    final limit = double.tryParse(clean) ?? 0.0;
                    if (limit > 0) {
                      ref.read(financeProvider.notifier).setOrUpdateCategoryBudget(selectedCatId, activeCat.name, limit);
                    }
                    Navigator.of(dialogCtx).pop();
                  },
                  child: const Text('Guardar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(financeProvider);
    final formatter = state.currencyFormatter;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.darkBackground,
      appBar: AppBar(
        title: const Text('Presupuestos y Categorías', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.category, color: AppColors.primary),
            tooltip: 'Administrar Categorías',
            onPressed: () => _showCategoryManagerDialog(context, ref, state),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner de Acceso a Gestión de Categorías
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: isDark ? Colors.transparent : const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.grid_view, color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${state.categories.length} Categorías Activas', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87, fontSize: 14)),
                        const SizedBox(height: 2),
                        Text('Agrega personalizadas o quita las que no uses', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 11)),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 14)),
                    onPressed: () => _showCategoryManagerDialog(context, ref, state),
                    child: const Text('Gestionar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Historial de Presupuestos Guardados
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Historial de Presupuestos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                const Icon(Icons.history, size: 20, color: AppColors.primary),
              ],
            ),
            const SizedBox(height: 8),
            if (state.budgetHistory.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isDark ? Colors.transparent : const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  'Aún no hay presupuestos guardados en tu historial. Cuando fijes tu presupuesto mensual en Inicio, aparecerá aquí.',
                  style: TextStyle(color: isDark ? Colors.white54 : Colors.black45, fontSize: 13),
                ),
              )
            else
              ...state.budgetHistory.asMap().entries.map((entryMap) {
                final idx = entryMap.key;
                final entry = entryMap.value;
                final isLatest = idx == 0;
                final dateStr = DateFormat('dd/MM/yyyy · HH:mm').format(entry.date);
                final amountStr = '${entry.currencySymbol} ${NumberFormat('#,##0', 'es_CL').format(entry.amount)}';
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isLatest
                          ? AppColors.primary.withValues(alpha: 0.5)
                          : (isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFE2E8F0)),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.savings_outlined, color: AppColors.primary, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                amountStr,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              Text(
                                dateStr,
                                style: TextStyle(fontSize: 11, color: isDark ? Colors.white54 : Colors.black45),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (isLatest)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Actual',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                        ),
                    ],
                  ),
                );
              }),
            const SizedBox(height: 24),

            // Límites por Categoría
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Límites por Categoría', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                TextButton.icon(
                  onPressed: () => _showCategoryBudgetDialog(context, ref, state, isDark),
                  icon: const Icon(Icons.add, size: 16, color: AppColors.primary),
                  label: const Text('Fijar Límite', style: TextStyle(color: AppColors.primary)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (state.categoryBudgets.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text('No tienes presupuestos por categoría fijados. Pulsa en "Fijar Límite".', style: TextStyle(color: isDark ? Colors.white54 : Colors.black45, fontSize: 13)),
              )
            else
              ...state.categoryBudgets.map((b) {
                final spent = state.getSpentForCategory(b.categoryId);
                final progress = b.limitAmount > 0 ? (spent / b.limitAmount).clamp(0.0, 1.0) : 0.0;
                final isExceeded = spent > b.limitAmount;
                final color = isExceeded ? AppColors.error : (progress >= 0.8 ? AppColors.warning : AppColors.primary);

                return GestureDetector(
                  onTap: () => _showCategoryBudgetDialog(context, ref, state, isDark, b.categoryId),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(b.categoryName, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87, fontSize: 15)),
                                const SizedBox(width: 8),
                                const Icon(Icons.edit, size: 14, color: Colors.grey),
                              ],
                            ),
                            Text('${formatter.format(spent)} de ${formatter.format(b.limitAmount)}',
                                style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isExceeded 
                              ? 'Has superado el límite en ${formatter.format(spent - b.limitAmount)}'
                              : 'Te quedan ${formatter.format(b.limitAmount - spent)} disponibles en este rubro',
                          style: TextStyle(color: isExceeded ? AppColors.error : (isDark ? Colors.white54 : Colors.black54), fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 24),

            // Metas de Ahorro
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Metas de Ahorro', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                TextButton.icon(
                  onPressed: () => _showAddGoalDialog(context, ref, isDark, state.selectedCurrency),
                  icon: const Icon(Icons.add, size: 16, color: AppColors.primary),
                  label: const Text('Nueva Meta', style: TextStyle(color: AppColors.primary)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (state.savingGoals.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text('No tienes metas de ahorro registradas. Crea una con "Nueva Meta".', style: TextStyle(color: isDark ? Colors.white54 : Colors.black45, fontSize: 13)),
              )
            else
              ...state.savingGoals.map((goal) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: goal.color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(goal.icon, color: goal.color, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(goal.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isDark ? Colors.white : Colors.black87)),
                                const SizedBox(height: 4),
                                Text('Meta: ${formatter.format(goal.targetAmount)}', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 12)),
                              ],
                            ),
                          ),
                          Text(
                            '${(goal.progress * 100).toInt()}%',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: goal.color),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: goal.progress,
                          minHeight: 8,
                          backgroundColor: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
                          valueColor: AlwaysStoppedAnimation<Color>(goal.color),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Ahorrado: ${formatter.format(goal.currentAmount)}', style: TextStyle(color: isDark ? Colors.white70 : Colors.black54, fontSize: 12)),
                          Text('Faltan: ${formatter.format(goal.remainingAmount)}', style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10)),
                            icon: const Icon(Icons.add_circle, size: 16, color: AppColors.success),
                            label: const Text('Aportar', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.bold, fontSize: 12)),
                            onPressed: () => _showContributeDialog(context, ref, goal, isDark, state.selectedCurrency),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 18, color: Colors.grey),
                            tooltip: 'Eliminar meta',
                            onPressed: () => ref.read(financeProvider.notifier).deleteSavingGoal(goal.id),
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



