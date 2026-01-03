import 'package:hive/hive.dart';

part 'expense.g.dart';

@HiveType(typeId: 1)
enum Category {
  @HiveField(0)
  food,
  @HiveField(1)
  transport,
  @HiveField(2)
  education,
  @HiveField(3)
  entertainment,
  @HiveField(4)
  other,
}

extension CategoryExtension on Category {
  String get displayName {
    switch (this) {
      case Category.food:
        return 'Food';
      case Category.transport:
        return 'Transport';
      case Category. education:
        return 'Education';
      case Category.entertainment:
        return 'Entertainment';
      case Category.other:
        return 'Other';
    }
  }

  String get icon {
    switch (this) {
      case Category.food:
        return '🍔';
      case Category.transport:
        return '🚗';
      case Category. education:
        return '📚';
      case Category.entertainment:
        return '🎮';
      case Category.other:
        return '📦';
    }
  }
}

@HiveType(typeId: 0)
class Expense extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  double amount;

  @HiveField(3)
  Category category;

  @HiveField(4)
  DateTime date;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  Expense copyWith({
    String? id,
    String? title,
    double? amount,
    Category?  category,
    DateTime? date,
  }) {
    return Expense(
      id: id ??  this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this. category,
      date: date ??  this.date,
    );
  }
}