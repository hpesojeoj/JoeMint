import 'package:flutter/material.dart';

enum ExpenseCategory {
  food(
    label: 'Food & Dining',
    icon: Icons.restaurant_rounded,
    color: Color(0xFFFF6B6B),
  ),
  groceries(
    label: 'Groceries',
    icon: Icons.shopping_basket_rounded,
    color: Color(0xFF2EC4B6),
  ),
  transport(
    label: 'Transport',
    icon: Icons.directions_car_rounded,
    color: Color(0xFF4EA8DE),
  ),
  shopping(
    label: 'Shopping',
    icon: Icons.shopping_bag_rounded,
    color: Color(0xFFB565F7),
  ),
  bills(
    label: 'Bills & Utilities',
    icon: Icons.receipt_long_rounded,
    color: Color(0xFFFF9F1C),
  ),
  entertainment(
    label: 'Entertainment',
    icon: Icons.movie_rounded,
    color: Color(0xFFF72585),
  ),
  health(
    label: 'Health',
    icon: Icons.favorite_rounded,
    color: Color(0xFF06D6A0),
  ),
  other(
    label: 'Other',
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFF8D99AE),
  );

  const ExpenseCategory({
    required this.label,
    required this.icon,
    required this.color,
  });

  final String label;
  final IconData icon;
  final Color color;
}

enum PaymentMethod {
  card(label: 'Card', icon: Icons.credit_card_rounded),
  upi(label: 'Digital / UPI', icon: Icons.qr_code_2_rounded),
  cash(label: 'Cash', icon: Icons.payments_rounded);

  const PaymentMethod({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.paymentMethod = PaymentMethod.card,
    this.note = '',
  });

  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final PaymentMethod paymentMethod;
  final String note;

  Expense copyWith({
    String? id,
    String? title,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    PaymentMethod? paymentMethod,
    String? note,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category.name,
      'date': date.toIso8601String(),
      'paymentMethod': paymentMethod.name,
      'note': note,
    };
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: ExpenseCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => ExpenseCategory.other,
      ),
      date: DateTime.parse(json['date'] as String),
      paymentMethod: PaymentMethod.values.firstWhere(
        (m) => m.name == json['paymentMethod'],
        orElse: () => PaymentMethod.card,
      ),
      note: (json['note'] as String?) ?? '',
    );
  }
}
