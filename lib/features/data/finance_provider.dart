import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/domain/entities.dart';
import '../../core/theme/app_colors.dart';

// Monedas disponibles (CLP, ARS, BRL, USD, EUR)
final availableCurrencies = [
  const CurrencyEntity(code: 'CLP', name: 'Peso Chileno', symbol: 'CLP\$', decimalDigits: 0),
  const CurrencyEntity(code: 'ARS', name: 'Peso Argentino', symbol: 'ARS\$', decimalDigits: 2),
  const CurrencyEntity(code: 'BRL', name: 'Real Brasileño', symbol: 'R\$', decimalDigits: 2),
  const CurrencyEntity(code: 'USD', name: 'Dólar Estadounidense', symbol: 'US\$', decimalDigits: 2),
  const CurrencyEntity(code: 'EUR', name: 'Euro', symbol: '€', decimalDigits: 2),
];

// Categorías predefinidas iniciales
final defaultCategories = [
  const CategoryEntity(id: 'cat_food', name: 'Alimentación', icon: Icons.restaurant, color: Color(0xFFF59E0B), isExpense: true),
  const CategoryEntity(id: 'cat_trans', name: 'Transporte', icon: Icons.directions_subway, color: Color(0xFF3B82F6), isExpense: true),
  const CategoryEntity(id: 'cat_health', name: 'Salud', icon: Icons.favorite, color: Color(0xFFEF4444), isExpense: true),
  const CategoryEntity(id: 'cat_home', name: 'Hogar / Servicios', icon: Icons.home, color: Color(0xFF8B5CF6), isExpense: true),
  const CategoryEntity(id: 'cat_subs', name: 'Suscripciones', icon: Icons.subscriptions, color: Color(0xFFE50914), isExpense: true),
  const CategoryEntity(id: 'cat_util_light', name: 'Luz / Electricidad', icon: Icons.lightbulb, color: Color(0xFFFACC15), isExpense: true),
  const CategoryEntity(id: 'cat_util_water', name: 'Agua potable', icon: Icons.water_drop, color: Color(0xFF0284C7), isExpense: true),
  const CategoryEntity(id: 'cat_util_net', name: 'Internet / Wifi', icon: Icons.wifi, color: Color(0xFF6366F1), isExpense: true),
  const CategoryEntity(id: 'cat_ent', name: 'Entretenimiento', icon: Icons.movie, color: Color(0xFFEC4899), isExpense: true),
  const CategoryEntity(id: 'cat_edu', name: 'Educación', icon: Icons.school, color: Color(0xFF10B981), isExpense: true),
  const CategoryEntity(id: 'cat_travel', name: 'Viajes', icon: Icons.flight, color: Color(0xFF06B6D4), isExpense: true),
  const CategoryEntity(id: 'cat_shop', name: 'Compras', icon: Icons.shopping_bag, color: Color(0xFF6366F1), isExpense: true),
  const CategoryEntity(id: 'cat_serv', name: 'Servicios Básicos', icon: Icons.receipt_long, color: Color(0xFF64748B), isExpense: true),
  
  // Categorías de Ingresos
  const CategoryEntity(id: 'cat_salary', name: 'Sueldo', icon: Icons.account_balance_wallet, color: Color(0xFF10B981), isExpense: false),
  const CategoryEntity(id: 'cat_freelance', name: 'Freelance', icon: Icons.laptop_mac, color: Color(0xFF3B82F6), isExpense: false),
  const CategoryEntity(id: 'cat_invest', name: 'Inversiones', icon: Icons.trending_up, color: Color(0xFF8B5CF6), isExpense: false),
  const CategoryEntity(id: 'cat_business', name: 'Negocio', icon: Icons.storefront, color: Color(0xFFF59E0B), isExpense: false),
];

class BudgetHistoryEntry {
  final String id;
  final double amount;
  final DateTime date;
  final String currencySymbol;

  BudgetHistoryEntry({
    required this.id,
    required this.amount,
    required this.date,
    required this.currencySymbol,
  });
}

class FinanceState {
  final List<TransactionEntity> transactions;
  final double monthlyBudget;
  final List<BudgetHistoryEntry> budgetHistory;
  final List<BudgetEntity> categoryBudgets;
  final List<SavingGoalEntity> savingGoals;
  final List<SubscriptionEntity> subscriptions;
  final List<CategoryEntity> categories;
  final CurrencyEntity selectedCurrency;
  final AppThemeType currentTheme;
  final bool isPremium;
  final bool biometricsEnabled;
  final bool cloudSyncEnabled;

  FinanceState({
    required this.transactions,
    required this.monthlyBudget,
    this.budgetHistory = const [],
    required this.categoryBudgets,
    required this.savingGoals,
    this.subscriptions = const [],
    required this.categories,
    required this.selectedCurrency,
    this.currentTheme = AppThemeType.dark,
    this.isPremium = false,
    this.biometricsEnabled = true,
    this.cloudSyncEnabled = true,
  });

  NumberFormat get currencyFormatter => NumberFormat.currency(
    locale: 'es_CL',
    symbol: '${selectedCurrency.symbol} ',
    decimalDigits: selectedCurrency.decimalDigits,
  );

  double get totalIncome => transactions
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (acc, item) => acc + item.amount);

  double get totalExpenses => transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (acc, item) => acc + item.amount);

  double get currentBalance => totalIncome - totalExpenses;
  
  double get remainingMonthlyBudget => (monthlyBudget - totalExpenses);
  double get monthlyBudgetProgress => monthlyBudget > 0 ? (totalExpenses / monthlyBudget).clamp(0.0, 1.0) : 0.0;
  bool get isMonthlyBudgetExceeded => monthlyBudget > 0 && totalExpenses > monthlyBudget;

  double get totalMonthlySubscriptions => subscriptions
      .where((s) => s.isActive)
      .fold(0.0, (acc, item) => acc + (item.cycle == SubscriptionBillingCycle.yearly ? (item.amount / 12) : item.amount));

  double getSpentForCategory(String categoryId) {
    return transactions
        .where((t) => t.type == TransactionType.expense && t.categoryId == categoryId)
        .fold(0.0, (acc, item) => acc + item.amount);
  }

  FinanceState copyWith({
    List<TransactionEntity>? transactions,
    double? monthlyBudget,
    List<BudgetHistoryEntry>? budgetHistory,
    List<BudgetEntity>? categoryBudgets,
    List<SavingGoalEntity>? savingGoals,
    List<SubscriptionEntity>? subscriptions,
    List<CategoryEntity>? categories,
    CurrencyEntity? selectedCurrency,
    AppThemeType? currentTheme,
    bool? isPremium,
    bool? biometricsEnabled,
    bool? cloudSyncEnabled,
  }) {
    return FinanceState(
      transactions: transactions ?? this.transactions,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      budgetHistory: budgetHistory ?? this.budgetHistory,
      categoryBudgets: categoryBudgets ?? this.categoryBudgets,
      savingGoals: savingGoals ?? this.savingGoals,
      subscriptions: subscriptions ?? this.subscriptions,
      categories: categories ?? this.categories,
      selectedCurrency: selectedCurrency ?? this.selectedCurrency,
      currentTheme: currentTheme ?? this.currentTheme,
      isPremium: isPremium ?? this.isPremium,
      biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
      cloudSyncEnabled: cloudSyncEnabled ?? this.cloudSyncEnabled,
    );
  }
}

class FinanceNotifier extends StateNotifier<FinanceState> {
  FinanceNotifier()
      : super(FinanceState(
          selectedCurrency: availableCurrencies[0], // CLP por defecto
          currentTheme: AppThemeType.dark,
          monthlyBudget: 0.0, // Inicia en 0 para que el usuario configure su presupuesto
          categories: defaultCategories,
          transactions: const [],
          categoryBudgets: const [],
          savingGoals: const [],
          subscriptions: const [],
        )) {
    _loadFromStorage();
  }

  static const _kMonthlyBudget = 'ufinance_monthly_budget';
  static const _kCurrencyCode = 'ufinance_currency_code';
  static const _kTheme = 'ufinance_theme';
  static const _kTransactions = 'ufinance_transactions';
  static const _kCategoryBudgets = 'ufinance_category_budgets';
  static const _kSavingGoals = 'ufinance_saving_goals';
  static const _kSubscriptions = 'ufinance_subscriptions';
  static const _kCustomCategories = 'ufinance_custom_categories';
  static const _kRemovedDefaultCategories = 'ufinance_removed_default_categories';

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final budget = prefs.getDouble(_kMonthlyBudget) ?? 0.0;

      final currencyCode = prefs.getString(_kCurrencyCode);
      final currency = availableCurrencies.firstWhere(
        (c) => c.code == currencyCode,
        orElse: () => availableCurrencies[0],
      );

      final themeIndex = prefs.getInt(_kTheme);
      final theme = (themeIndex != null && themeIndex >= 0 && themeIndex < AppThemeType.values.length)
          ? AppThemeType.values[themeIndex]
          : AppThemeType.dark;

      final removedCatIds = prefs.getStringList(_kRemovedDefaultCategories) ?? [];
      var activeCategories = defaultCategories.where((c) => !removedCatIds.contains(c.id)).toList();

      final customCatsJson = prefs.getStringList(_kCustomCategories) ?? [];
      for (final catStr in customCatsJson) {
        try {
          final map = jsonDecode(catStr) as Map<String, dynamic>;
          activeCategories.add(CategoryEntity(
            id: map['id'] as String,
            name: map['name'] as String,
            icon: IconData(map['iconCode'] as int, fontFamily: 'MaterialIcons'),
            color: Color(map['color'] as int),
            isExpense: map['isExpense'] as bool,
            isCustom: true,
          ));
        } catch (_) {}
      }

      final txsJson = prefs.getStringList(_kTransactions) ?? [];
      final loadedTxs = <TransactionEntity>[];
      for (final txStr in txsJson) {
        try {
          final map = jsonDecode(txStr) as Map<String, dynamic>;
          loadedTxs.add(TransactionEntity(
            id: map['id'] as String,
            title: map['title'] as String,
            amount: (map['amount'] as num).toDouble(),
            date: DateTime.parse(map['date'] as String),
            categoryId: map['categoryId'] as String,
            categoryName: map['categoryName'] as String,
            categoryIcon: IconData(map['categoryIcon'] as int, fontFamily: 'MaterialIcons'),
            categoryColor: Color(map['categoryColor'] as int),
            type: (map['type'] as String) == 'income' ? TransactionType.income : TransactionType.expense,
            note: map['note'] as String?,
            paymentMethod: (map['paymentMethod'] as String?) ?? 'Efectivo',
          ));
        } catch (_) {}
      }

      final budgetsJson = prefs.getStringList(_kCategoryBudgets) ?? [];
      final loadedBudgets = <BudgetEntity>[];
      for (final bStr in budgetsJson) {
        try {
          final map = jsonDecode(bStr) as Map<String, dynamic>;
          loadedBudgets.add(BudgetEntity(
            id: map['id'] as String,
            categoryId: map['categoryId'] as String,
            categoryName: map['categoryName'] as String,
            limitAmount: (map['limitAmount'] as num).toDouble(),
            month: map['month'] as int,
            year: map['year'] as int,
          ));
        } catch (_) {}
      }

      final goalsJson = prefs.getStringList(_kSavingGoals) ?? [];
      final loadedGoals = <SavingGoalEntity>[];
      for (final gStr in goalsJson) {
        try {
          final map = jsonDecode(gStr) as Map<String, dynamic>;
          loadedGoals.add(SavingGoalEntity(
            id: map['id'] as String,
            title: map['title'] as String,
            targetAmount: (map['targetAmount'] as num).toDouble(),
            currentAmount: (map['currentAmount'] as num).toDouble(),
            targetDate: DateTime.parse(map['targetDate'] as String),
            icon: IconData(map['iconCode'] as int, fontFamily: 'MaterialIcons'),
            color: Color(map['color'] as int),
          ));
        } catch (_) {}
      }

      final subsJson = prefs.getStringList(_kSubscriptions) ?? [];
      final loadedSubs = <SubscriptionEntity>[];
      for (final sStr in subsJson) {
        try {
          final map = jsonDecode(sStr) as Map<String, dynamic>;
          loadedSubs.add(SubscriptionEntity(
            id: map['id'] as String,
            name: map['name'] as String,
            amount: (map['amount'] as num).toDouble(),
            dueDay: map['dueDay'] as int,
            categoryId: map['categoryId'] as String,
            categoryName: map['categoryName'] as String,
            icon: IconData(map['iconCode'] as int, fontFamily: 'MaterialIcons'),
            color: Color(map['color'] as int),
            cycle: map['cycle'] == 'yearly' ? SubscriptionBillingCycle.yearly : SubscriptionBillingCycle.monthly,
            isActive: map['isActive'] as bool? ?? true,
            notes: map['notes'] as String?,
          ));
        } catch (_) {}
      }

      final rawHistory = prefs.getStringList('ufinance_budget_history') ?? [];
      final loadedHistory = <BudgetHistoryEntry>[];
      for (final item in rawHistory) {
        try {
          final map = jsonDecode(item) as Map<String, dynamic>;
          loadedHistory.add(BudgetHistoryEntry(
            id: map['id'] as String,
            amount: (map['amount'] as num).toDouble(),
            date: DateTime.parse(map['date'] as String),
            currencySymbol: map['currencySymbol'] as String? ?? '\$',
          ));
        } catch (_) {}
      }

      state = state.copyWith(
        monthlyBudget: budget,
        budgetHistory: loadedHistory,
        selectedCurrency: currency,
        currentTheme: theme,
        categories: activeCategories,
        transactions: loadedTxs,
        categoryBudgets: loadedBudgets,
        savingGoals: loadedGoals,
        subscriptions: loadedSubs,
      );
    } catch (e) {
      debugPrint('Error cargando almacenamiento local: $e');
    }
  }

  Future<void> _persistTransactions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = state.transactions.map((t) => jsonEncode({
        'id': t.id,
        'title': t.title,
        'amount': t.amount,
        'date': t.date.toIso8601String(),
        'categoryId': t.categoryId,
        'categoryName': t.categoryName,
        'categoryIcon': t.categoryIcon.codePoint,
        'categoryColor': t.categoryColor.toARGB32(),
        'type': t.type == TransactionType.income ? 'income' : 'expense',
        'note': t.note,
        'paymentMethod': t.paymentMethod,
      })).toList();
      await prefs.setStringList(_kTransactions, list);
    } catch (_) {}
  }

  Future<void> _persistCategoryBudgets() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = state.categoryBudgets.map((b) => jsonEncode({
        'id': b.id,
        'categoryId': b.categoryId,
        'categoryName': b.categoryName,
        'limitAmount': b.limitAmount,
        'month': b.month,
        'year': b.year,
      })).toList();
      await prefs.setStringList(_kCategoryBudgets, list);
    } catch (_) {}
  }

  Future<void> _persistSavingGoals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = state.savingGoals.map((g) => jsonEncode({
        'id': g.id,
        'title': g.title,
        'targetAmount': g.targetAmount,
        'currentAmount': g.currentAmount,
        'targetDate': g.targetDate.toIso8601String(),
        'iconCode': g.icon.codePoint,
        'color': g.color.toARGB32(),
      })).toList();
      await prefs.setStringList(_kSavingGoals, list);
    } catch (_) {}
  }

  Future<void> _persistSubscriptions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = state.subscriptions.map((s) => jsonEncode({
        'id': s.id,
        'name': s.name,
        'amount': s.amount,
        'dueDay': s.dueDay,
        'categoryId': s.categoryId,
        'categoryName': s.categoryName,
        'iconCode': s.icon.codePoint,
        'color': s.color.toARGB32(),
        'cycle': s.cycle == SubscriptionBillingCycle.yearly ? 'yearly' : 'monthly',
        'isActive': s.isActive,
        'notes': s.notes,
      })).toList();
      await prefs.setStringList(_kSubscriptions, list);
    } catch (_) {}
  }

  Future<void> _persistCategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final customCats = state.categories.where((c) => c.isCustom).map((c) => jsonEncode({
        'id': c.id,
        'name': c.name,
        'iconCode': c.icon.codePoint,
        'color': c.color.toARGB32(),
        'isExpense': c.isExpense,
      })).toList();
      await prefs.setStringList(_kCustomCategories, customCats);

      final currentIds = state.categories.map((c) => c.id).toSet();
      final removed = defaultCategories.where((dc) => !currentIds.contains(dc.id)).map((dc) => dc.id).toList();
      await prefs.setStringList(_kRemovedDefaultCategories, removed);
    } catch (_) {}
  }

  void addTransaction(TransactionEntity transaction) {
    state = state.copyWith(
      transactions: [transaction, ...state.transactions],
    );
    _persistTransactions();
  }

  void deleteTransaction(String id) {
    state = state.copyWith(
      transactions: state.transactions.where((t) => t.id != id).toList(),
    );
    _persistTransactions();
  }

  void updateMonthlyBudget(double newBudget) {
    final updatedHistory = List<BudgetHistoryEntry>.from(state.budgetHistory);
    if (newBudget > 0) {
      updatedHistory.insert(
        0,
        BudgetHistoryEntry(
          id: 'bh_${DateTime.now().millisecondsSinceEpoch}',
          amount: newBudget,
          date: DateTime.now(),
          currencySymbol: state.selectedCurrency.symbol,
        ),
      );
    }
    state = state.copyWith(monthlyBudget: newBudget, budgetHistory: updatedHistory);
    SharedPreferences.getInstance().then((prefs) {
      prefs.setDouble(_kMonthlyBudget, newBudget);
      final encoded = updatedHistory.map((e) => jsonEncode({
        'id': e.id,
        'amount': e.amount,
        'date': e.date.toIso8601String(),
        'currencySymbol': e.currencySymbol,
      })).toList();
      prefs.setStringList('ufinance_budget_history', encoded);
    });
  }

  void setOrUpdateCategoryBudget(String categoryId, String categoryName, double limitAmount) {
    final existingIndex = state.categoryBudgets.indexWhere((b) => b.categoryId == categoryId);
    if (existingIndex >= 0) {
      final updatedList = List<BudgetEntity>.from(state.categoryBudgets);
      updatedList[existingIndex] = updatedList[existingIndex].copyWith(limitAmount: limitAmount);
      state = state.copyWith(categoryBudgets: updatedList);
    } else {
      final newBudget = BudgetEntity(
        id: 'b_${DateTime.now().millisecondsSinceEpoch}',
        categoryId: categoryId,
        categoryName: categoryName,
        limitAmount: limitAmount,
        month: DateTime.now().month,
        year: DateTime.now().year,
      );
      state = state.copyWith(categoryBudgets: [...state.categoryBudgets, newBudget]);
    }
    _persistCategoryBudgets();
  }

  void deleteCategoryBudget(String categoryId) {
    state = state.copyWith(
      categoryBudgets: state.categoryBudgets.where((b) => b.categoryId != categoryId).toList(),
    );
    _persistCategoryBudgets();
  }

  void setThemeType(AppThemeType type) {
    state = state.copyWith(currentTheme: type);
    SharedPreferences.getInstance().then((prefs) => prefs.setInt(_kTheme, type.index));
  }

  void setCurrency(CurrencyEntity currency) {
    state = state.copyWith(selectedCurrency: currency);
    SharedPreferences.getInstance().then((prefs) => prefs.setString(_kCurrencyCode, currency.code));
  }

  void addCategory(CategoryEntity category) {
    state = state.copyWith(categories: [...state.categories, category]);
    _persistCategories();
  }

  void removeCategory(String categoryId) {
    final updatedCategories = state.categories.where((c) => c.id != categoryId).toList();
    final updatedBudgets = state.categoryBudgets.where((b) => b.categoryId != categoryId).toList();
    state = state.copyWith(
      categories: updatedCategories,
      categoryBudgets: updatedBudgets,
    );
    _persistCategories();
    _persistCategoryBudgets();
  }

  void addSavingGoal(SavingGoalEntity goal) {
    state = state.copyWith(
      savingGoals: [...state.savingGoals, goal],
    );
    _persistSavingGoals();
  }

  void deleteSavingGoal(String id) {
    state = state.copyWith(
      savingGoals: state.savingGoals.where((g) => g.id != id).toList(),
    );
    _persistSavingGoals();
  }

  void contributeToSavingGoal(String id, double amount) {
    final goals = state.savingGoals.map((g) {
      if (g.id == id) {
        return SavingGoalEntity(
          id: g.id,
          title: g.title,
          targetAmount: g.targetAmount,
          currentAmount: (g.currentAmount + amount).clamp(0.0, g.targetAmount),
          targetDate: g.targetDate,
          icon: g.icon,
          color: g.color,
        );
      }
      return g;
    }).toList();
    state = state.copyWith(savingGoals: goals);
    _persistSavingGoals();
  }

  // --- MÉTODOS DE SUSCRIPCIONES Y SERVICIOS FIJOS ---
  void addSubscription(SubscriptionEntity sub) {
    state = state.copyWith(
      subscriptions: [...state.subscriptions, sub],
    );
    _persistSubscriptions();
  }

  void updateSubscription(SubscriptionEntity sub) {
    final updated = state.subscriptions.map((s) => s.id == sub.id ? sub : s).toList();
    state = state.copyWith(subscriptions: updated);
    _persistSubscriptions();
  }

  void deleteSubscription(String id) {
    state = state.copyWith(
      subscriptions: state.subscriptions.where((s) => s.id != id).toList(),
    );
    _persistSubscriptions();
  }

  void toggleSubscriptionActive(String id) {
    final updated = state.subscriptions.map((s) {
      if (s.id == id) {
        return s.copyWith(isActive: !s.isActive);
      }
      return s;
    }).toList();
    state = state.copyWith(subscriptions: updated);
    _persistSubscriptions();
  }

  // Registra el pago mensual de la suscripción como un gasto directo
  void registerSubscriptionPayment(SubscriptionEntity sub) {
    final newTx = TransactionEntity(
      id: 'tx_sub_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Pago ${sub.name}',
      amount: sub.amount,
      date: DateTime.now(),
      categoryId: sub.categoryId,
      categoryName: sub.categoryName,
      categoryIcon: sub.icon,
      categoryColor: sub.color,
      type: TransactionType.expense,
      note: 'Pago periódico automático de servicio (${sub.name})',
      paymentMethod: 'Débito Automático / Suscripción',
    );
    addTransaction(newTx);
  }

  void togglePremium() {
    state = state.copyWith(isPremium: !state.isPremium);
  }

  void toggleBiometrics(bool val) {
    state = state.copyWith(biometricsEnabled: val);
  }

  void toggleCloudSync(bool val) {
    state = state.copyWith(cloudSyncEnabled: val);
  }
}

final financeProvider = StateNotifierProvider<FinanceNotifier, FinanceState>((ref) {
  return FinanceNotifier();
});
