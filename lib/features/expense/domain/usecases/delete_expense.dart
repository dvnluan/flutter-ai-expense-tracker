import '../repositories/expense_repository.dart';
import '../../../../core/error/failures.dart';
import 'package:dartz/dartz.dart';

class DeleteExpense {
  final ExpenseRepository repository;

  DeleteExpense(this.repository);

  Future<Either<Failure, void>> call(int id) async {
    return await repository.deleteExpense(id);
  }
}
