import 'package:flutter/material.dart';

enum TransactionType { expense, income }

class CurrencyEntity {
  final String code; // CLP, ARS, BRL, USD, EUR
  final String name;
  final String symbol;
  final int decimalDigits;

  const CurrencyEntity({
    required this.code,
    required this.name,
    required this.symbol,
    required this.decimalDigits,
  });
}

class CategoryEntity {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final bool isExpense;
  final bool isCustom;

  const CategoryEntity({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.isExpense,
    this.isCustom = false,
  });

  CategoryEntity copyWith({
    String? id,
    String? name,
    IconData? icon,
    Color? color,
    bool? isExpense,
    bool? isCustom,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isExpense: isExpense ?? this.isExpense,
      isCustom: isCustom ?? this.isCustom,
    );
  }
}

class TransactionEntity {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final String categoryId;
  final String categoryName;
  final IconData categoryIcon;
  final Color categoryColor;
  final TransactionType type;
  final String? note;
  final String paymentMethod;
  final String? receiptPath;

  const TransactionEntity({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    required this.type,
    this.note,
    this.paymentMethod = 'Efectivo',
    this.receiptPath,
  });
}

class BudgetEntity {
  final String id;
  final String categoryId;
  final String categoryName;
  final double limitAmount;
  final int month;
  final int year;

  const BudgetEntity({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.limitAmount,
    required this.month,
    required this.year,
  });

  BudgetEntity copyWith({
    String? id,
    String? categoryId,
    String? categoryName,
    double? limitAmount,
    int? month,
    int? year,
  }) {
    return BudgetEntity(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      limitAmount: limitAmount ?? this.limitAmount,
      month: month ?? this.month,
      year: year ?? this.year,
    );
  }
}

class SavingGoalEntity {
  final String id;
  final String title;
  final double targetAmount;
  final double currentAmount;
  final DateTime targetDate;
  final IconData icon;
  final Color color;

  const SavingGoalEntity({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.currentAmount,
    required this.targetDate,
    required this.icon,
    required this.color,
  });

  double get progress => (currentAmount / targetAmount).clamp(0.0, 1.0);
  double get remainingAmount => (targetAmount - currentAmount).clamp(0.0, targetAmount);
}

enum SubscriptionBillingCycle { monthly, yearly, weekly }

class SubscriptionEntity {
  final String id;
  final String name; // ej. Netflix, Spotify, Luz, Agua, Internet
  final double amount;
  final SubscriptionBillingCycle cycle;
  final int dueDay; // Día del mes en que se paga (1 a 31)
  final String categoryId;
  final String categoryName;
  final IconData icon;
  final Color color;
  final bool isActive;
  final String? notes;

  const SubscriptionEntity({
    required this.id,
    required this.name,
    required this.amount,
    this.cycle = SubscriptionBillingCycle.monthly,
    required this.dueDay,
    required this.categoryId,
    required this.categoryName,
    required this.icon,
    required this.color,
    this.isActive = true,
    this.notes,
  });

  SubscriptionEntity copyWith({
    String? id,
    String? name,
    double? amount,
    SubscriptionBillingCycle? cycle,
    int? dueDay,
    String? categoryId,
    String? categoryName,
    IconData? icon,
    Color? color,
    bool? isActive,
    String? notes,
  }) {
    return SubscriptionEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      cycle: cycle ?? this.cycle,
      dueDay: dueDay ?? this.dueDay,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      isActive: isActive ?? this.isActive,
      notes: notes ?? this.notes,
    );
  }

  int get daysUntilDue {
    final now = DateTime.now();
    var dueDate = DateTime(now.year, now.month, dueDay.clamp(1, 28));
    if (dueDate.isBefore(DateTime(now.year, now.month, now.day))) {
      dueDate = DateTime(now.year, now.month + 1, dueDay.clamp(1, 28));
    }
    return dueDate.difference(DateTime(now.year, now.month, now.day)).inDays;
  }
}
