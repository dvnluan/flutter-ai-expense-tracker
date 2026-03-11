import '../entities/expense.dart';
import '../repositories/expense_repository.dart';
import '../../../../core/error/failures.dart';
import 'package:dartz/dartz.dart';

class GetExpenses {
  final ExpenseRepository repository;

  GetExpenses(this.repository);

  Future<Either<Failure, List<Expense>>> call() async {
    return await repository.getExpenses();
  }
}
