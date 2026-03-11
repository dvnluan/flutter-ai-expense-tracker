import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/error/exceptions.dart';
import '../models/expense_model.dart';
import '../../domain/entities/expense.dart';

abstract class ExpenseRemoteDataSource {
  Future<List<ExpenseModel>> getExpenses();
  Future<ExpenseModel> addExpense(Expense expense);
  Future<void> deleteExpense(int id);
  Future<String> categorizeExpense(String text);
}

class ExpenseRemoteDataSourceImpl implements ExpenseRemoteDataSource {
  final ApiClient apiClient;

  ExpenseRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<ExpenseModel>> getExpenses() async {
    try {
      final response = await apiClient.dio.get('expenses');
      if (response.statusCode == 200) {
        final List<dynamic> jsonList = response.data;
        return jsonList.map((json) => ExpenseModel.fromJson(json)).toList();
      } else {
        throw ServerException();
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Unknown error');
    }
  }

  @override
  Future<ExpenseModel> addExpense(Expense expense) async {
    try {
      final expenseModel = ExpenseModel.fromEntity(expense);
      final response = await apiClient.dio.post(
        'expenses',
        data: expenseModel.toJson(),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return ExpenseModel.fromJson(response.data);
      } else {
        throw ServerException();
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Unknown error');
    }
  }

  @override
  Future<void> deleteExpense(int id) async {
    try {
      final response = await apiClient.dio.delete('expenses/$id');
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw ServerException();
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Unknown error');
    }
  }

  @override
  Future<String> categorizeExpense(String text) async {
    try {
      final response = await apiClient.dio.post(
        'ai/categorize',
        data: {'text': text},
      );
      if (response.statusCode == 200) {
        return response.data['category'] as String;
      } else {
        throw ServerException();
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Unknown error');
    }
  }
}
