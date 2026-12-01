import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../features/domain/entities.dart';
import '../../features/data/finance_provider.dart';
import '../../core/theme/app_colors.dart';
import '../expenses/quick_add_modal.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  void _showCurrencySelector(BuildContext context, WidgetRef ref, CurrencyEntity current) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Seleccionar Moneda', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Escoge tu divisa principal de trabajo:', style: TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 16),
              ...availableCurrencies.map((c) {
                final isSelected = c.code == current.code;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  tileColor: isSelected ? AppColors.primary.withValues(alpha: 0.15) : null,
                  leading: CircleAvatar(
                    backgroundColor: isSelected ? AppColors.primary : Colors.grey.withValues(alpha: 0.2),
                    child: Text(c.code, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.black87)),
                  ),
                  title: Text(c.name, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                  trailing: Text(c.symbol, style: TextStyle(color: isSelected ? AppColors.secondaryLight : Colors.grey, fontWeight: FontWeight.bold)),
                  onTap: () {
                    ref.read(financeProvider.notifier).setCurrency(c);
                    Navigator.of(ctx).pop();
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showAllTransactionsModal(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollCtrl) {
            final currentState = ref.watch(financeProvider);
            final formatter = currentState.currencyFormatter;
            final txs = currentState.transactions;

            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Historial de Movimientos (${txs.length})',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Todos tus ingresos y gastos registrados. Puedes eliminar cualquier registro.',
                    style: TextStyle(color: isDark ? Colors.white60 : Colors.black54, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: txs.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.receipt_long_outlined, size: 48, color: isDark ? Colors.white30 : Colors.black26),
                                const SizedBox(height: 12),
                                Text('No hay movimientos registrados aún.', style: TextStyle(color: isDark ? Colors.white54 : Colors.black45)),
                              ],
                            ),
                          )
                        : ListView.separated(
                            controller: scrollCtrl,
                            itemCount: txs.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final tx = txs[index];
                              final isExpense = tx.type == TransactionType.expense;
                              final dateFormatted = DateFormat('dd/MM/yyyy HH:mm').format(tx.date);

                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.darkCard : const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFE2E8F0)),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: tx.categoryColor.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(tx.categoryIcon, color: tx.categoryColor, size: 22),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(tx.title, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87, fontSize: 15)),
                                          const SizedBox(height: 3),
                                          Text('${tx.categoryName} • $dateFormatted', style: TextStyle(fontSize: 11, color: isDark ? Colors.white54 : Colors.black54)),
                                          if (tx.note != null && tx.note!.isNotEmpty && tx.note != tx.title) ...[
                                            const SizedBox(height: 2),
                                            Text(tx.note!, style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey)),
                                          ],
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '${isExpense ? '-' : '+'} ${formatter.format(tx.amount)}',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14,
                                            color: isExpense ? (isDark ? Colors.white : Colors.black87) : AppColors.success,
                                          ),
                                        ),
                                        IconButton(
                                          constraints: const BoxConstraints(),
                                          padding: const EdgeInsets.only(top: 4),
                                          icon: const Icon(Icons.delete_outline, size: 18, color: Colors.grey),
                                          tooltip: 'Eliminar movimiento',
                                          onPressed: () {
                                            ref.read(financeProvider.notifier).deleteTransaction(tx.id);
                                          },
                                        ),
                                      ],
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

  void _showEditBudgetDialog(BuildContext context, WidgetRef ref, double currentBudget, CurrencyEntity currency) {
    final thousandFormatter = NumberFormat('#,##0', 'es_CL');
    final controller = TextEditingController(text: currentBudget > 0 ? thousandFormatter.format(currentBudget) : '');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.edit_calendar, color: AppColors.primary),
              SizedBox(width: 10),
              Text('Presupuesto Mensual', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Límite de gasto para este mes en ${currency.name}:', style: const TextStyle(fontSize: 13, color: Colors.grey)),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                autofocus: true,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                decoration: InputDecoration(
                  prefixText: '${currency.symbol} ',
                  prefixStyle: const TextStyle(color: AppColors.primary, fontSize: 18, fontWeight: FontWeight.bold),
                  filled: true,
                  fillColor: isDark ? AppColors.darkCard : const Color(0xFFF1F5F9),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  hintText: 'Ej. 650.000',
                ),
                onChanged: (value) {
                  final cleanStr = value.replaceAll(RegExp(r'[^0-9]'), '');
                  if (cleanStr.isNotEmpty) {
                    final numVal = int.tryParse(cleanStr);
                    if (numVal != null) {
                      final formatted = thousandFormatter.format(numVal);
                      if (formatted != value) {
                        controller.value = TextEditingValue(
                          text: formatted,
                          selection: TextSelection.collapsed(offset: formatted.length),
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
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                final cleanDigits = controller.text.replaceAll(RegExp(r'[^0-9]'), '');
                final parsedValue = double.tryParse(cleanDigits) ?? 0.0;
                ref.read(financeProvider.notifier).updateMonthlyBudget(parsedValue);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Presupuesto actualizado a ${currency.symbol} ${thousandFormatter.format(parsedValue)}'),
                    duration: const Duration(seconds: 2),
                  ),
                );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Guardar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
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
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('UFinance', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: isDark ? Colors.white : const Color(0xFF0F172A))),
                Text('Finanzas Personales', style: TextStyle(fontSize: 11, color: isDark ? Colors.white54 : const Color(0xFF64748B))),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _showCurrencySelector(context, ref, state.selectedCurrency),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCardElevation : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.currency_exchange, size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      state.selectedCurrency.code,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isDark ? Colors.white : Colors.black),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(Icons.notifications_none, color: isDark ? Colors.white70 : const Color(0xFF64748B)),
            onPressed: () {},
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => await Future.delayed(const Duration(milliseconds: 300)),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Balance Total
              _buildHeroBalanceCard(state, formatter, isDark),
              const SizedBox(height: 14),

              // 1.5 Accesos Rápidos Intuitivos
              _buildQuickActionsBar(context, ref, state, isDark),
              const SizedBox(height: 16),

              // Guía inicial si no hay movimientos ni presupuesto
              if (state.transactions.isEmpty && state.monthlyBudget == 0.0) ...[
                _buildOnboardingBanner(context, ref, state, isDark),
                const SizedBox(height: 16),
              ],

              // 2. Presupuesto Mensual Dinámico
              _buildDynamicMonthlyBudgetCard(context, ref, state, formatter, isDark),
              const SizedBox(height: 16),

              // 3. Resumen de Ingresos y Gastos
              _buildMetricsSummary(state, formatter, isDark),
              const SizedBox(height: 24),

              // 4. Presupuestos por Categoría
              if (state.categoryBudgets.isNotEmpty) ...[
                _buildCategoryBudgetsSnapshot(context, ref, state, formatter, isDark),
                const SizedBox(height: 24),
              ],

              // 5. Últimos Movimientos
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Últimos Movimientos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A))),
                  TextButton.icon(
                    onPressed: () => _showAllTransactionsModal(context, ref),
                    icon: const Icon(Icons.list_alt, size: 16, color: AppColors.primary),
                    label: const Text('Ver todos', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildTransactionsList(context, ref, state, formatter, isDark),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => const QuickAddExpenseModal(),
          );
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('REGISTRAR MOVIMIENTO', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }

  Widget _buildQuickActionsBar(BuildContext context, WidgetRef ref, FinanceState state, bool isDark) {
    final colors = AppColors.of(context);
    return Row(
      children: [
        Expanded(
          child: _buildQuickActionButton(
            context: context,
            icon: Icons.remove_circle_outline,
            label: 'Gasto',
            color: AppColors.error,
            bgColor: colors.card,
            isDark: isDark,
            onTap: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const QuickAddExpenseModal(defaultType: TransactionType.expense),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildQuickActionButton(
            context: context,
            icon: Icons.add_circle_outline,
            label: 'Ingreso',
            color: AppColors.success,
            bgColor: colors.card,
            isDark: isDark,
            onTap: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const QuickAddExpenseModal(defaultType: TransactionType.income),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildQuickActionButton(
            context: context,
            icon: Icons.pie_chart_outline,
            label: 'Presupuesto',
            color: AppColors.primary,
            bgColor: colors.card,
            isDark: isDark,
            onTap: () => _showEditBudgetDialog(context, ref, state.monthlyBudget, state.selectedCurrency),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOnboardingBanner(BuildContext context, WidgetRef ref, FinanceState state, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lightbulb_outline, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¡Empieza en 2 pasos!',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '1. Fija tu presupuesto mensual.\n2. Registra tu primer gasto o ingreso arriba.',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white70 : const Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBalanceCard(FinanceState state, NumberFormat formatter, bool isDark) {
    // Si el usuario configuró un presupuesto mensual y sus gastos están dentro del presupuesto
    // mostramos de forma clara su estado financiero
    final hasIncome = state.totalIncome > 0;
    final hasBudget = state.monthlyBudget > 0;
    
    // Si tiene ingresos: Balance = Ingresos - Gastos
    // Si no tiene ingresos pero tiene presupuesto: Disponible = Presupuesto - Gastos
    // Si no tiene nada: Total gastado
    final double netBalance = hasIncome 
        ? state.currentBalance 
        : (hasBudget ? state.remainingMonthlyBudget : (state.totalExpenses > 0 ? -state.totalExpenses : 0.0));

    final String balanceTitle = hasIncome 
        ? 'Balance Total Neto' 
        : (hasBudget ? 'Disponible de Presupuesto' : 'Balance Disponible');

    final bool isPositive = netBalance >= 0;
    final Color statusColor = isPositive ? AppColors.success : AppColors.error;

    final String statusBadge = isPositive 
        ? (hasIncome ? 'Superávit' : 'En Presupuesto') 
        : 'Déficit / Superado';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: isDark 
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
              )
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Color(0xFFF8FAFC)],
              ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark 
              ? AppColors.primary.withValues(alpha: 0.25) 
              : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark 
                ? AppColors.primary.withValues(alpha: 0.18) 
                : Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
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
                balanceTitle, 
                style: TextStyle(
                  color: isDark ? Colors.white70 : const Color(0xFF64748B), 
                  fontSize: 13, 
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      isPositive ? Icons.check_circle_outline : Icons.warning_amber_rounded, 
                      size: 13, 
                      color: statusColor,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      statusBadge, 
                      style: TextStyle(
                        fontSize: 11, 
                        color: statusColor, 
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              netBalance < 0 
                  ? '- ${formatter.format(netBalance.abs())}' 
                  : formatter.format(netBalance),
              style: TextStyle(
                fontSize: 34, 
                fontWeight: FontWeight.w900, 
                color: isDark ? Colors.white : const Color(0xFF0F172A), 
                letterSpacing: -0.5,
              ),
            ),
          ),
          if (hasBudget && !hasIncome) ...[
            const SizedBox(height: 6),
            Text(
              'Calculado desde tu límite de ${formatter.format(state.monthlyBudget)}',
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.white54 : const Color(0xFF64748B),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDynamicMonthlyBudgetCard(BuildContext context, WidgetRef ref, FinanceState state, NumberFormat formatter, bool isDark) {
    final progress = state.monthlyBudgetProgress;
    final isExceeded = state.isMonthlyBudgetExceeded;
    final remaining = state.remainingMonthlyBudget;

    Color progressColor;
    if (isExceeded) {
      progressColor = AppColors.error;
    } else if (progress >= 0.8) {
      progressColor = AppColors.warning;
    } else {
      progressColor = AppColors.primary;
    }

    if (state.monthlyBudget == 0.0) {
      return InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => _showEditBudgetDialog(context, ref, state.monthlyBudget, state.selectedCurrency),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: isDark ? AppColors.primary.withValues(alpha: 0.3) : const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.add_chart, color: AppColors.primary, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Fijar Presupuesto Mensual', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A))),
                    const SizedBox(height: 3),
                    Text('Toca aquí para definir tu límite de gasto de este mes', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.primary),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isExceeded 
              ? AppColors.error.withValues(alpha: 0.5) 
              : (isDark ? AppColors.primary.withValues(alpha: 0.3) : const Color(0xFFE2E8F0)),
        ),
        boxShadow: isDark ? null : [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: progressColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.pie_chart, color: progressColor, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Text('Presupuesto Mensual', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A))),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.edit, size: 20, color: AppColors.primary),
                tooltip: 'Editar Presupuesto',
                onPressed: () => _showEditBudgetDialog(context, ref, state.monthlyBudget, state.selectedCurrency),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Gastado', style: TextStyle(color: isDark ? Colors.white54 : const Color(0xFF64748B), fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(formatter.format(state.totalExpenses), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: isDark ? Colors.white : const Color(0xFF0F172A))),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(isExceeded ? 'Excedido por' : 'Disponible restante', style: TextStyle(color: isExceeded ? AppColors.error : (isDark ? Colors.white54 : const Color(0xFF64748B)), fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    formatter.format(isExceeded ? (state.totalExpenses - state.monthlyBudget) : remaining),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: isExceeded ? AppColors.error : AppColors.success,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Límite: ${formatter.format(state.monthlyBudget)}',
                style: TextStyle(color: isDark ? Colors.white60 : const Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w500),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: TextStyle(color: progressColor, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsSummary(FinanceState state, NumberFormat formatter, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.arrow_downward, color: AppColors.success, size: 16),
                    SizedBox(width: 6),
                    Text('Ingresos', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatter.format(state.totalIncome),
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.arrow_upward, color: AppColors.error, size: 16),
                    SizedBox(width: 6),
                    Text('Gastos', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatter.format(state.totalExpenses),
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryBudgetsSnapshot(BuildContext context, WidgetRef ref, FinanceState state, NumberFormat formatter, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Presupuestos por Rubro', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A))),
        const SizedBox(height: 12),
        ...state.categoryBudgets.map((b) {
          final spent = state.getSpentForCategory(b.categoryId);
          final progress = b.limitAmount > 0 ? (spent / b.limitAmount).clamp(0.0, 1.0) : 0.0;
          final isExceeded = spent > b.limitAmount;
          final color = isExceeded ? AppColors.error : (progress >= 0.8 ? AppColors.warning : AppColors.primary);

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? Colors.transparent : const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(b.categoryName, style: TextStyle(fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF0F172A))),
                    Text('${formatter.format(spent)} / ${formatter.format(b.limitAmount)}',
                        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTransactionsList(BuildContext context, WidgetRef ref, FinanceState state, NumberFormat formatter, bool isDark) {
    final displayTransactions = state.transactions.take(5).toList();

    if (displayTransactions.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Icon(Icons.receipt_long_outlined, size: 36, color: isDark ? Colors.white30 : Colors.black26),
            const SizedBox(height: 8),
            Text(
              'No hay movimientos recientes.',
              style: TextStyle(fontWeight: FontWeight.w600, color: isDark ? Colors.white70 : Colors.black87),
            ),
            const SizedBox(height: 4),
            Text(
              'Toca en "REGISTRAR MOVIMIENTO" para añadir tu primer gasto o ingreso.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: isDark ? Colors.white38 : Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: displayTransactions.length,
      itemBuilder: (context, index) {
        final tx = displayTransactions[index];
        final isExpense = tx.type == TransactionType.expense;
        final formattedDate = DateFormat('dd MMM, HH:mm').format(tx.date);

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? Colors.transparent : const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: tx.categoryColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(tx.categoryIcon, color: tx.categoryColor, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tx.title, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A))),
                    const SizedBox(height: 4),
                    Text('${tx.paymentMethod} • $formattedDate', style: TextStyle(fontSize: 11, color: isDark ? Colors.white54 : const Color(0xFF64748B))),
                  ],
                ),
              ),
              Text(
                '${isExpense ? '-' : '+'} ${formatter.format(tx.amount)}',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: isExpense ? (isDark ? Colors.white : const Color(0xFF0F172A)) : AppColors.success,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}



