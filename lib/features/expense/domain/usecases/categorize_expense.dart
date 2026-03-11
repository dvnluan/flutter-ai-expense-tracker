import '../repositories/expense_repository.dart';
import '../../../../core/error/failures.dart';
import 'package:dartz/dartz.dart';

class CategorizeExpense {
  final ExpenseRepository repository;

  CategorizeExpense(this.repository);

  Future<Either<Failure, String>> call(String text) async {
    return await repository.categorizeExpense(text);
  }
}
