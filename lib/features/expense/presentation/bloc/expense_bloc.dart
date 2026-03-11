import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_expenses.dart';
import '../../domain/usecases/add_expense.dart';
import '../../domain/usecases/delete_expense.dart';
import '../../domain/usecases/categorize_expense.dart';
import 'expense_event.dart';
import 'expense_state.dart';

class ExpenseBloc extends Bloc<ExpenseEvent, ExpenseState> {
  final GetExpenses getExpenses;
  final AddExpense addExpense;
  final DeleteExpense deleteExpense;
  final CategorizeExpense categorizeExpense;

  ExpenseBloc({
    required this.getExpenses,
    required this.addExpense,
    required this.deleteExpense,
    required this.categorizeExpense,
  }) : super(ExpenseInitial()) {
    on<LoadExpenses>(_onLoadExpenses);
    on<AddExpenseEvent>(_onAddExpense);
    on<DeleteExpenseEvent>(_onDeleteExpense);
    on<CategorizeExpenseEvent>(_onCategorizeExpense);
  }

  Future<void> _onLoadExpenses(LoadExpenses event, Emitter<ExpenseState> emit) async {
    emit(ExpenseLoading());
    final result = await getExpenses();
    result.fold(
      (failure) => emit(ExpenseError(failure.message)),
      (expenses) => emit(ExpenseLoaded(expenses)),
    );
  }

  Future<void> _onAddExpense(AddExpenseEvent event, Emitter<ExpenseState> emit) async {
    emit(ExpenseLoading());
    final result = await addExpense(event.expense);
    result.fold(
      (failure) => emit(ExpenseError(failure.message)),
      (_) {
        emit(ExpenseAddedSuccess());
        add(LoadExpenses()); // Reload expenses after addition
      },
    );
  }

  Future<void> _onDeleteExpense(DeleteExpenseEvent event, Emitter<ExpenseState> emit) async {
    final result = await deleteExpense(event.id);
    result.fold(
      (failure) => emit(ExpenseError(failure.message)),
      (_) => add(LoadExpenses()), // Reload expenses after deletion
    );
  }

  Future<void> _onCategorizeExpense(CategorizeExpenseEvent event, Emitter<ExpenseState> emit) async {
    emit(ExpenseLoading());
    final result = await categorizeExpense(event.text);
    result.fold(
      (failure) => emit(ExpenseError(failure.message)),
      (category) => emit(ExpenseCategoryLoaded(category)),
    );
  }
}
