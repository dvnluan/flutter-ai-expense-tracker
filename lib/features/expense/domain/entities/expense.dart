import 'package:equatable/equatable.dart';

class Expense extends Equatable {
  final int id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;

  const Expense({
    this.id = 0,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  @override
  List<Object> get props => [id, title, amount, category, date];
}
