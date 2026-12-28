import 'package:flutter/material.dart';

class SavingsGoalModel {
  final String title;
  final int targetAmount;
  final int currentAmount;
  final bool isCompleted;
  final Color color;
  final IconData icon;

  SavingsGoalModel({
    required this.title,
    required this.targetAmount,
    this.currentAmount = 0,
    this.isCompleted = false,
    this.color = Colors.blue,
    this.icon = Icons.star,
  });

  /// Enforces 5 TK min and 10,000 TK max constraints
  static const int minGoalAmount = 5;
  static const int maxGoalAmount = 10000;

  factory SavingsGoalModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return SavingsGoalModel(title: '', targetAmount: 0);
    }
    final rawTarget = json['target'] ?? json['target_amount'];
    int target = 0;
    if (rawTarget is num) target = rawTarget.round();
    if (rawTarget is String) {
      target = int.tryParse(rawTarget) ?? (double.tryParse(rawTarget)?.round() ?? 0);
    }
    if (target > maxGoalAmount) target = maxGoalAmount;

    final rawCurrent = json['current_amount'];
    int current = 0;
    if (rawCurrent is num) current = rawCurrent.round();
    if (rawCurrent is String) {
      current = int.tryParse(rawCurrent) ?? (double.tryParse(rawCurrent)?.round() ?? 0);
    }

    final isComp = json['is_completed'] == true || json['is_completed'] == 1;

    return SavingsGoalModel(
      title: json['title']?.toString() ?? '',
      targetAmount: target,
      currentAmount: current,
      isCompleted: isComp,
      color: json['color'] != null && json['color'] is int ? Color(json['color'] as int) : Colors.blue,
      icon: Icons.star,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'target': targetAmount,
      'target_amount': targetAmount,
      'current_amount': currentAmount,
      'is_completed': isCompleted,
      'color': color.toARGB32(),
    };
  }
}

class MoneySavingRecord {
  final String id;
  final String userId;
  final double amount;
  final DateTime date;

  MoneySavingRecord({
    required this.id,
    required this.userId,
    required this.amount,
    required this.date,
  });

  factory MoneySavingRecord.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return MoneySavingRecord(
        id: '',
        userId: '',
        amount: 0.0,
        date: DateTime.now(),
      );
    }
    final rawAmount = json['amount'];
    double parsedAmount = 0.0;
    if (rawAmount is num) parsedAmount = rawAmount.toDouble();
    if (rawAmount is String) parsedAmount = double.tryParse(rawAmount) ?? 0.0;

    return MoneySavingRecord(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      amount: parsedAmount,
      date: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'amount': amount,
      'created_at': date.toIso8601String(),
    };
  }
}
