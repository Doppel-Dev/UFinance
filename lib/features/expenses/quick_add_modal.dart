import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../features/domain/entities.dart';
import '../../features/data/finance_provider.dart';
import '../../core/theme/app_colors.dart';

class QuickAddExpenseModal extends ConsumerStatefulWidget {
  final TransactionType defaultType;
  const QuickAddExpenseModal({super.key, this.defaultType = TransactionType.expense});

  @override
  ConsumerState<QuickAddExpenseModal> createState() => _QuickAddExpenseModalState();
}

class _QuickAddExpenseModalState extends ConsumerState<QuickAddExpenseModal> {
  String _amountStr = '0';
  late TransactionType _type;
  CategoryEntity? _selectedCategory;
  final TextEditingController _noteController = TextEditingController();
  bool _isMonthlyRecurring = false;

  @override
  void initState() {
    super.initState();
    _type = widget.defaultType;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _onKeyPress(String val) {
    setState(() {
      if (val == '⌫') {
        if (_amountStr.length > 1) {
          _amountStr = _amountStr.substring(0, _amountStr.length - 1);
        } else {
          _amountStr = '0';
        }
      } else if (val == '.') {
        if (!_amountStr.contains('.')) {
          _amountStr += '.';
        }
      } else {
        if (_amountStr == '0') {
          _amountStr = val;
        } else {
          if (_amountStr.contains('.') && _amountStr.split('.')[1].length >= 2) {
            return;
          }
          if (_amountStr.length < 12) {
            _amountStr += val;
          }
        }
      }
    });
  }

  void _addQuickAmount(int value) {
    setState(() {
      final current = int.tryParse(_amountStr.replaceAll('.', '')) ?? 0;
      final sum = current + value;
      _amountStr = sum.toString();
    });
  }

  String _formatWithThousandSeparator(String rawValue) {
    if (rawValue.isEmpty || rawValue == '0') return '0';
    final parts = rawValue.split('.');
    final integerPart = parts[0];
    final numVal = int.tryParse(integerPart) ?? 0;
    final formattedInt = NumberFormat('#,##0', 'es_CL').format(numVal);
    if (parts.length > 1) {
      return '$formattedInt.${parts[1]}';
    }
    return formattedInt;
  }

  void _saveTransaction() {
    final amount = double.tryParse(_amountStr) ?? 0.0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor ingresa un monto válido mayor a 0')),
      );
      return;
    }

    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una categoría')),
      );
      return;
    }

    final newTx = TransactionEntity(
      id: const Uuid().v4(),
      title: _noteController.text.trim().isNotEmpty 
          ? _noteController.text.trim() 
          : _selectedCategory!.name,
      amount: amount,
      date: DateTime.now(),
      categoryId: _selectedCategory!.id,
      categoryName: _selectedCategory!.name,
      categoryIcon: _selectedCategory!.icon,
      categoryColor: _selectedCategory!.color,
      type: _type,
      note: _noteController.text.trim(),
      paymentMethod: 'Tarjeta / Efectivo',
    );

    ref.read(financeProvider.notifier).addTransaction(newTx);
    if (_type == TransactionType.expense && _isMonthlyRecurring) {
      final subName = _noteController.text.trim().isNotEmpty
          ? _noteController.text.trim()
          : _selectedCategory!.name;
      final newSub = SubscriptionEntity(
        id: 'sub_${DateTime.now().millisecondsSinceEpoch}',
        name: subName,
        amount: amount,
        dueDay: DateTime.now().day,
        categoryId: _selectedCategory!.id,
        categoryName: _selectedCategory!.name,
        icon: _selectedCategory!.icon,
        color: _selectedCategory!.color,
      );
      ref.read(financeProvider.notifier).addSubscription(newSub);
    }
    Navigator.of(context).pop();
  }

  void _showCreateCategoryDialog(BuildContext context, bool isExpense, bool isDark) {
    final nameCtrl = TextEditingController();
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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Nueva Categoría', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Nombre de la categoría:', style: TextStyle(color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      hintText: 'Ej. Gimnasio, Mascotas, etc.',
                      filled: true,
                      fillColor: isDark ? AppColors.darkCard : const Color(0xFFF1F5F9),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Selecciona un icono:', style: TextStyle(color: Colors.grey, fontSize: 13)),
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
                  const SizedBox(height: 16),
                  const Text('Selecciona un color:', style: TextStyle(color: Colors.grey, fontSize: 13)),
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
                    setState(() => _selectedCategory = newCat);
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

  @override
  Widget build(BuildContext context) {
    final financeState = ref.watch(financeProvider);
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isExpense = _type == TransactionType.expense;
    final availableCategories = financeState.categories
        .where((c) => isExpense ? c.isExpense : !c.isExpense)
        .toList();

    if (_selectedCategory == null || !availableCategories.any((c) => c.id == _selectedCategory!.id)) {
      _selectedCategory = availableCategories.isNotEmpty ? availableCategories.first : null;
    }

    final currencySymbol = financeState.selectedCurrency.symbol;
    final formattedAmount = _formatWithThousandSeparator(_amountStr);

    return SafeArea(
      bottom: true,
      child: Container(
        padding: EdgeInsets.only(
          top: 16,
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 14),

              // Selector Gasto / Ingreso
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildTypeSwitch('Gasto', TransactionType.expense, isDark),
                  const SizedBox(width: 12),
                  _buildTypeSwitch('Ingreso', TransactionType.income, isDark),
                ],
              ),
              if (isExpense) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildServicePresetChip('Netflix', Icons.movie_outlined, availableCategories, isDark),
                      _buildServicePresetChip('Spotify', Icons.music_note_outlined, availableCategories, isDark),
                      _buildServicePresetChip('Luz', Icons.bolt_outlined, availableCategories, isDark),
                      _buildServicePresetChip('Agua', Icons.water_drop_outlined, availableCategories, isDark),
                      _buildServicePresetChip('Internet', Icons.wifi, availableCategories, isDark),
                      _buildServicePresetChip('Gas', Icons.local_fire_department_outlined, availableCategories, isDark),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _isMonthlyRecurring
                        ? AppColors.primary.withValues(alpha: 0.12)
                        : (isDark ? AppColors.darkCardElevation : const Color(0xFFF1F5F9)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.repeat,
                            size: 18,
                            color: _isMonthlyRecurring ? AppColors.primary : (isDark ? Colors.white70 : const Color(0xFF475569)),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Repetir todos los meses',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                      Switch.adaptive(
                        value: _isMonthlyRecurring,
                        activeTrackColor: AppColors.primary,
                        onChanged: (val) => setState(() => _isMonthlyRecurring = val),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),

              // Monto en moneda seleccionada
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$currencySymbol $formattedAmount',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: isExpense ? AppColors.error : AppColors.success,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Botones de monto rápido (+1.000, +5.000, +10.000, Limpiar)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildQuickChip('+1.000', () => _addQuickAmount(1000), colors, isDark),
                    const SizedBox(width: 6),
                    _buildQuickChip('+5.000', () => _addQuickAmount(5000), colors, isDark),
                    const SizedBox(width: 6),
                    _buildQuickChip('+10.000', () => _addQuickAmount(10000), colors, isDark),
                    const SizedBox(width: 6),
                    _buildQuickChip('+50.000', () => _addQuickAmount(50000), colors, isDark),
                    const SizedBox(width: 6),
                    _buildQuickChip('Cero', () => setState(() => _amountStr = '0'), colors, isDark, isClear: true),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Fila de Categorías
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Categoría:', style: TextStyle(color: isDark ? Colors.white70 : const Color(0xFF475569), fontSize: 13, fontWeight: FontWeight.bold)),
                  TextButton.icon(
                    onPressed: () => _showCreateCategoryDialog(context, isExpense, isDark),
                    icon: const Icon(Icons.add_circle_outline, size: 16, color: AppColors.primary),
                    label: const Text('Nueva', style: TextStyle(color: AppColors.primary, fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: availableCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final cat = availableCategories[index];
                    final isSelected = _selectedCategory?.id == cat.id;
                    return ChoiceChip(
                      avatar: Icon(cat.icon, size: 18, color: isSelected ? Colors.white : cat.color),
                      label: Text(cat.name),
                      selected: isSelected,
                      selectedColor: cat.color,
                      backgroundColor: colors.card,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : (isDark ? Colors.white70 : const Color(0xFF334155)),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (val) {
                        if (val) setState(() => _selectedCategory = cat);
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              // Campo de Nota Opcional
              TextField(
                controller: _noteController,
                decoration: InputDecoration(
                  hintText: 'Nota o detalle (opcional)',
                  hintStyle: TextStyle(color: isDark ? Colors.white38 : const Color(0xFF94A3B8), fontSize: 13),
                  filled: true,
                  fillColor: colors.card,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
              const SizedBox(height: 10),

              // Teclado numérico in-app
              _buildCustomNumericKeypad(isDark, colors),
              const SizedBox(height: 14),

              // Botón de Guardado
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isExpense ? colors.primary : AppColors.success,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  onPressed: _saveTransaction,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        isExpense ? 'REGISTRAR GASTO' : 'REGISTRAR INGRESO',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickChip(String label, VoidCallback onTap, ThemeColors colors, bool isDark, {bool isClear = false}) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isClear
              ? (isDark ? Colors.white10 : const Color(0xFFE2E8F0))
              : colors.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isClear ? Colors.transparent : colors.primary.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isClear ? (isDark ? Colors.white70 : Colors.black54) : colors.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildServicePresetChip(
    String serviceName,
    IconData icon,
    List<CategoryEntity> categories,
    bool isDark,
  ) {
    final isSelected = _noteController.text.trim().toLowerCase() == serviceName.toLowerCase();
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () {
          setState(() {
            _noteController.text = serviceName;
            _isMonthlyRecurring = true;
            final match = categories.where((c) {
              final n = c.name.toLowerCase();
              if (serviceName == 'Netflix' || serviceName == 'Spotify') {
                return n.contains('entreten') || n.contains('suscrip') || n.contains('servic');
              }
              return n.contains('servic') || n.contains('hogar') || n.contains('casa');
            });
            if (match.isNotEmpty) {
              _selectedCategory = match.first;
            }
          });
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.2)
                : (isDark ? AppColors.darkCardElevation : const Color(0xFFF1F5F9)),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: isSelected ? AppColors.primary : (isDark ? Colors.white70 : const Color(0xFF475569))),
              const SizedBox(width: 6),
              Text(
                serviceName,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? AppColors.primary : (isDark ? Colors.white : const Color(0xFF0F172A)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSwitch(String title, TransactionType type, bool isDark) {
    final isSelected = _type == type;
    return GestureDetector(
      onTap: () {
        setState(() {
          _type = type;
          _selectedCategory = null;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : (isDark ? AppColors.darkCard : const Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : (isDark ? Colors.white60 : const Color(0xFF64748B)),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildCustomNumericKeypad(bool isDark, ThemeColors colors) {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['.', '0', '⌫'],
    ];

    return Column(
      children: keys.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: row.map((key) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _onKeyPress(key),
                child: Container(
                  width: 85,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.cardElevation,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    key,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}
