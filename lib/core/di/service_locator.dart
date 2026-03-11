import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get_it/get_it.dart';
import '../network/api_client.dart';
import '../auth/auth_interceptor.dart';
import '../auth/auth_service.dart';
import '../../features/expense/data/datasources/expense_remote_data_source.dart';
import '../../features/expense/data/repositories/expense_repository_impl.dart';
import '../../features/expense/domain/repositories/expense_repository.dart';
import '../../features/expense/domain/usecases/get_expenses.dart';
import '../../features/expense/domain/usecases/add_expense.dart';
import '../../features/expense/domain/usecases/delete_expense.dart';
import '../../features/expense/domain/usecases/categorize_expense.dart';
import '../../features/expense/presentation/bloc/expense_bloc.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Core services
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(sharedPreferences);

  // BLoC
  sl.registerFactory(
    () => AuthBloc(authService: sl()),
  );
  sl.registerFactory(
    () => ExpenseBloc(
      getExpenses: sl(),
      addExpense: sl(),
      deleteExpense: sl(),
      categorizeExpense: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetExpenses(sl()));
  sl.registerLazySingleton(() => AddExpense(sl()));
  sl.registerLazySingleton(() => DeleteExpense(sl()));
  sl.registerLazySingleton(() => CategorizeExpense(sl()));

  // Repository
  sl.registerLazySingleton<ExpenseRepository>(
    () => ExpenseRepositoryImpl(remoteDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<ExpenseRemoteDataSource>(
    () => ExpenseRemoteDataSourceImpl(apiClient: sl()),
  );

  // Core
  sl.registerLazySingleton(() => const FlutterSecureStorage());
  sl.registerLazySingleton(() => AuthInterceptor(sl()));
  sl.registerLazySingleton(() => ApiClient(authInterceptor: sl()));
  sl.registerLazySingleton(() => AuthService(apiClient: sl(), secureStorage: sl(), sharedPreferences: sl()));
}
