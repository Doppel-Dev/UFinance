import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../features/data/finance_provider.dart';
import '../../features/domain/entities.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen>
    with TickerProviderStateMixin {
  int _selectedPeriod = 1; // 0: Semanal, 1: Mensual, 2: Anual
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 0);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeProvider);
    final formatter = state.currencyFormatter;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();

    // ── Filtrar por período
    final filteredTxs = state.transactions.where((t) {
      if (_selectedPeriod == 0) return t.date.isAfter(now.subtract(const Duration(days: 7)));
      if (_selectedPeriod == 1) return t.date.month == now.month && t.date.year == now.year;
      return t.date.year == now.year;
    }).toList();

    final expenses = filteredTxs.where((t) => t.type == TransactionType.expense).toList();
    final incomes  = filteredTxs.where((t) => t.type == TransactionType.income).toList();

    final double periodIncome  = incomes.fold(0.0,  (a, t) => a + t.amount);
    final double periodExpense = expenses.fold(0.0, (a, t) => a + t.amount);
    final double periodBalance = periodIncome - periodExpense;
    final double savingsRate   = periodIncome > 0 ? ((periodBalance / periodIncome) * 100).clamp(-999, 100) : 0;

    // ── Gastos por categoría
    final Map<String, _CatData> catMap = {};
    for (final tx in expenses) {
      catMap.update(
        tx.categoryName,
        (d) => _CatData(tx.categoryName, d.amount + tx.amount, tx.categoryColor),
        ifAbsent: () => _CatData(tx.categoryName, tx.amount, tx.categoryColor),
      );
    }
    final sortedCats = catMap.values.toList()..sort((a, b) => b.amount.compareTo(a.amount));

    // ── Pie sections
    final pieSections = <PieChartSectionData>[];
    for (int i = 0; i < sortedCats.length; i++) {
      final d = sortedCats[i];
      final pct = periodExpense > 0 ? (d.amount / periodExpense) * 100 : 0.0;
      pieSections.add(PieChartSectionData(
        value: d.amount,
        color: d.color,
        title: pct >= 8 ? '${pct.toStringAsFixed(0)}%' : '',
        radius: 52,
        titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 11),
      ));
    }

    // ── Gastos diarios (últimos 7 días para semanal; por día del mes actual para mensual)
    final dailyData = _buildDailyData(state.transactions, now, _selectedPeriod);

    // ── Top gasto único más grande
    final topTx = expenses.isNotEmpty
        ? expenses.reduce((a, b) => a.amount > b.amount ? a : b)
        : null;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.darkBackground,
      appBar: AppBar(
        title: const Text('Analítica y Estadísticas', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Selector de Período
            _buildPeriodSelector(isDark),
            const SizedBox(height: 20),

            // ── KPI Cards
            _buildKPICards(formatter, periodIncome, periodExpense, periodBalance, savingsRate, isDark),
            const SizedBox(height: 24),

            // ── Gráfica de tendencia diaria
            if (dailyData.isNotEmpty) ...[
              _sectionTitle('Tendencia de Gastos', isDark),
              const SizedBox(height: 12),
              _buildLineChart(dailyData, isDark),
              const SizedBox(height: 24),
            ],

            // ── Distribución por Categoría
            _sectionTitle('Distribución por Categoría', isDark),
            const SizedBox(height: 12),
            _buildPieSection(pieSections, sortedCats, periodExpense, formatter, isDark),
            const SizedBox(height: 24),

            // ── Balance Comparativo (barras)
            _sectionTitle('Ingresos vs Gastos', isDark),
            const SizedBox(height: 12),
            _buildBarChart(periodIncome, periodExpense, isDark),
            const SizedBox(height: 24),

            // ── Top categorías detalle
            if (sortedCats.isNotEmpty) ...[
              _sectionTitle('Ranking de Categorías', isDark),
              const SizedBox(height: 12),
              _buildCategoryRanking(sortedCats, periodExpense, formatter, isDark),
              const SizedBox(height: 24),
            ],

            // ── Gasto más grande del período
            if (topTx != null) ...[
              _sectionTitle('Mayor Gasto del Período', isDark),
              const SizedBox(height: 12),
              _buildTopTransaction(topTx, formatter, isDark),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  // ════════════════════════════════════════════
  // HELPERS DE DATOS
  // ════════════════════════════════════════════

  List<_DayPoint> _buildDailyData(
      List<TransactionEntity> all, DateTime now, int period) {
    final Map<DateTime, double> map = {};

    final expenses = all.where((t) => t.type == TransactionType.expense);

    if (period == 0) {
      for (int i = 6; i >= 0; i--) {
        final d = DateTime(now.year, now.month, now.day - i);
        map[d] = 0;
      }
      for (final tx in expenses) {
        final d = DateTime(tx.date.year, tx.date.month, tx.date.day);
        if (map.containsKey(d)) map[d] = (map[d] ?? 0) + tx.amount;
      }
    } else if (period == 1) {
      final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
      for (int i = 1; i <= daysInMonth; i++) {
        final d = DateTime(now.year, now.month, i);
        if (!d.isAfter(now)) map[d] = 0;
      }
      for (final tx in expenses) {
        if (tx.date.month == now.month && tx.date.year == now.year) {
          final d = DateTime(tx.date.year, tx.date.month, tx.date.day);
          if (map.containsKey(d)) map[d] = (map[d] ?? 0) + tx.amount;
        }
      }
    } else {
      for (int m = 1; m <= 12; m++) {
        final d = DateTime(now.year, m, 1);
        if (!d.isAfter(now)) map[d] = 0;
      }
      for (final tx in expenses) {
        if (tx.date.year == now.year) {
          final d = DateTime(now.year, tx.date.month, 1);
          if (map.containsKey(d)) map[d] = (map[d] ?? 0) + tx.amount;
        }
      }
    }

    final sorted = map.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    return sorted.map((e) => _DayPoint(e.key, e.value)).toList();
  }

  // ════════════════════════════════════════════
  // WIDGETS
  // ════════════════════════════════════════════

  Widget _sectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : const Color(0xFF0F172A),
      ),
    );
  }

  Widget _buildPeriodSelector(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isDark ? Colors.transparent : const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          _periodBtn('Semanal', 0, isDark),
          _periodBtn('Mensual', 1, isDark),
          _periodBtn('Anual',   2, isDark),
        ],
      ),
    );
  }

  Widget _periodBtn(String label, int idx, bool isDark) {
    final active = _selectedPeriod == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedPeriod = idx),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : (isDark ? Colors.white60 : const Color(0xFF64748B)),
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKPICards(NumberFormat fmt, double income, double expense,
      double balance, double savingsRate, bool isDark) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _kpiCard('Ingresos', fmt.format(income), AppColors.success, Icons.arrow_downward, isDark)),
            const SizedBox(width: 10),
            Expanded(child: _kpiCard('Gastos', fmt.format(expense), AppColors.error, Icons.arrow_upward, isDark)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _kpiCard(
              'Balance Neto',
              balance >= 0 ? fmt.format(balance) : '- ${fmt.format(balance.abs())}',
              balance >= 0 ? AppColors.success : AppColors.error,
              Icons.account_balance,
              isDark,
            )),
            const SizedBox(width: 10),
            Expanded(child: _kpiCard(
              'Tasa de Ahorro',
              income > 0 ? '${savingsRate.toStringAsFixed(1)}%' : '—',
              savingsRate >= 0 ? AppColors.primary : AppColors.warning,
              Icons.savings,
              isDark,
            )),
          ],
        ),
      ],
    );
  }

  Widget _kpiCard(String label, String value, Color color, IconData icon, bool isDark) {
    return Container(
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
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 14),
              ),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(fontSize: 11, color: isDark ? Colors.white54 : const Color(0xFF64748B))),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: isDark ? Colors.white : const Color(0xFF0F172A)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLineChart(List<_DayPoint> data, bool isDark) {
    if (data.every((d) => d.amount == 0)) {
      return _emptyChart('Sin gastos en este período.', isDark);
    }

    final maxY = data.map((d) => d.amount).reduce((a, b) => a > b ? a : b) * 1.3;

    final spots = data.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.amount);
    }).toList();

    final labelEvery = data.length > 14 ? (data.length / 7).ceil() : 1;

    return Container(
      height: 200,
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 0),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.transparent : const Color(0xFFE2E8F0)),
      ),
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxY > 0 ? maxY : 100,
          gridData: FlGridData(
            show: true,
            horizontalInterval: maxY > 0 ? maxY / 4 : 25,
            getDrawingHorizontalLine: (v) => FlLine(color: isDark ? Colors.white10 : const Color(0xFFE2E8F0), strokeWidth: 1),
            drawVerticalLine: false,
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: labelEvery.toDouble(),
                getTitlesWidget: (val, meta) {
                  final idx = val.toInt();
                  if (idx < 0 || idx >= data.length) return const SizedBox();
                  final d = data[idx].date;
                  final label = _selectedPeriod == 2
                      ? DateFormat('MMM', 'es').format(d)
                      : '${d.day}';
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(label, style: TextStyle(fontSize: 10, color: isDark ? Colors.white38 : const Color(0xFF94A3B8))),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.35,
              color: AppColors.primary,
              barWidth: 2.5,
              dotData: FlDotData(
                show: data.length <= 10,
                getDotPainter: (s, p, bar, i) => FlDotCirclePainter(radius: 4, color: AppColors.primary, strokeWidth: 2, strokeColor: isDark ? AppColors.darkCard : Colors.white),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.primary.withValues(alpha: 0.25), AppColors.primary.withValues(alpha: 0.0)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPieSection(
    List<PieChartSectionData> sections,
    List<_CatData> cats,
    double total,
    NumberFormat fmt,
    bool isDark,
  ) {
    if (sections.isEmpty) return _emptyChart('Sin gastos registrados.', isDark);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.transparent : const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 54,
                sections: sections,
                pieTouchData: PieTouchData(enabled: true),
              ),
            ),
          ),
          const SizedBox(height: 4),
          // Leyenda compacta
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: cats.map((d) {
              final pct = total > 0 ? (d.amount / total * 100) : 0.0;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: d.color, shape: BoxShape.circle)),
                  const SizedBox(width: 5),
                  Text('${d.name} ${pct.toStringAsFixed(0)}%',
                      style: TextStyle(fontSize: 11, color: isDark ? Colors.white70 : const Color(0xFF475569))),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart(double income, double expense, bool isDark) {
    final maxY = (income > expense ? income : expense) * 1.3;
    final hasData = income > 0 || expense > 0;

    return Container(
      height: 200,
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 0),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.transparent : const Color(0xFFE2E8F0)),
      ),
      child: hasData
          ? BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY > 0 ? maxY : 100,
                barTouchData: BarTouchData(enabled: true),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (v) => FlLine(color: isDark ? Colors.white10 : const Color(0xFFE2E8F0), strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (val, meta) {
                        if (val.toInt() == 0) return const Padding(padding: EdgeInsets.only(top: 6), child: Text('Ingresos', style: TextStyle(color: AppColors.success, fontSize: 11, fontWeight: FontWeight.bold)));
                        if (val.toInt() == 1) return const Padding(padding: EdgeInsets.only(top: 6), child: Text('Gastos', style: TextStyle(color: AppColors.error, fontSize: 11, fontWeight: FontWeight.bold)));
                        return const SizedBox();
                      },
                    ),
                  ),
                ),
                barGroups: [
                  BarChartGroupData(x: 0, barRods: [
                    BarChartRodData(
                      toY: income,
                      gradient: const LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Color(0xFF10B981), Color(0xFF34D399)],
                      ),
                      width: 40,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                    ),
                  ]),
                  BarChartGroupData(x: 1, barRods: [
                    BarChartRodData(
                      toY: expense,
                      gradient: const LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Color(0xFFEF4444), Color(0xFFF87171)],
                      ),
                      width: 40,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                    ),
                  ]),
                ],
              ),
            )
          : _emptyChart('Sin movimientos para graficar.', isDark),
    );
  }

  Widget _buildCategoryRanking(
      List<_CatData> cats, double total, NumberFormat fmt, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.transparent : const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: cats.asMap().entries.map((entry) {
          final i = entry.key;
          final d = entry.value;
          final pct = total > 0 ? d.amount / total : 0.0;
          final isLast = i == cats.length - 1;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text('${i + 1}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isDark ? Colors.white54 : Colors.black38)),
                            const SizedBox(width: 10),
                            Container(
                              width: 10, height: 10,
                              decoration: BoxDecoration(color: d.color, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 8),
                            Text(d.name, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: isDark ? Colors.white : Colors.black87)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(fmt.format(d.amount), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isDark ? Colors.white : Colors.black87)),
                            Text('${(pct * 100).toStringAsFixed(1)}%', style: TextStyle(fontSize: 11, color: d.color, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: pct,
                        minHeight: 6,
                        backgroundColor: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
                        valueColor: AlwaysStoppedAnimation<Color>(d.color),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast) Divider(height: 1, color: isDark ? Colors.white10 : const Color(0xFFE2E8F0)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTopTransaction(TransactionEntity tx, NumberFormat fmt, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Colors.transparent : const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: tx.categoryColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(tx.categoryIcon, color: tx.categoryColor, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isDark ? Colors.white : Colors.black87)),
                Text('${tx.categoryName} • ${DateFormat('dd MMM yyyy').format(tx.date)}', style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : Colors.black54)),
              ],
            ),
          ),
          Text(
            fmt.format(tx.amount),
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.error),
          ),
        ],
      ),
    );
  }

  Widget _emptyChart(String msg, bool isDark) {
    return Container(
      height: 100,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.transparent : const Color(0xFFE2E8F0)),
      ),
      child: Text(msg, style: TextStyle(color: isDark ? Colors.white38 : const Color(0xFF94A3B8))),
    );
  }
}

// ── Helpers de datos

class _CatData {
  final String name;
  final double amount;
  final Color color;
  _CatData(this.name, this.amount, this.color);
}

class _DayPoint {
  final DateTime date;
  final double amount;
  _DayPoint(this.date, this.amount);
}



