import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/expense_bloc.dart';
import '../bloc/expense_event.dart';
import '../bloc/expense_state.dart';
import '../widgets/expense_list_item.dart';

class ExpenseListPage extends StatelessWidget {
  const ExpenseListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: Center(
          child: Text(
            'AI Expense Tracker',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: BlocConsumer<ExpenseBloc, ExpenseState>(
        listener: (context, state) {
          if (state is ExpenseError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Error: ${state.message}')));
          }
        },
        builder: (context, state) {
          if (state is ExpenseLoading && state is! ExpenseLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ExpenseLoaded) {
            final expenses = state.expenses;
            final totalSpending = expenses.fold(
              0.0,
              (sum, expense) => sum + expense.amount,
            );

            return RefreshIndicator(
              onRefresh: () async {
                context.read<ExpenseBloc>().add(LoadExpenses());
              },
              child: Column(
                children: [
                  Card(
                    margin: const EdgeInsets.all(16),
                    color: Theme.of(context).primaryColor,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          const Text(
                            'Total Spending',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '\$${totalSpending.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Show message if no expenses
                  if (expenses.isEmpty)
                    const Expanded(
                      child: Center(
                        child: Text(
                          'No expenses yet. Add one!',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    // Expense list
                    Expanded(
                      child: ListView.builder(
                        itemCount: expenses.length,
                        itemBuilder: (context, index) {
                          final expense = expenses[index];
                          return ExpenseListItem(
                            expense: expense,
                            onDelete: () {
                              context.read<ExpenseBloc>().add(
                                DeleteExpenseEvent(expense.id),
                              );
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          }

          return const Center(child: Text('Failed to load expenses.'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/add-expense');
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
