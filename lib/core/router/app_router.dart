import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/expense/presentation/pages/add_expense_page.dart';
import '../../features/main/presentation/pages/main_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../di/service_locator.dart';
import '../auth/auth_service.dart';
import '../../features/expense/presentation/bloc/expense_bloc.dart';
import '../../features/expense/presentation/bloc/expense_event.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) async {
    final isLoggedIn = await sl<AuthService>().isLoggedIn();
    final isGoingToAuth =
        state.matchedLocation == '/login' ||
        state.matchedLocation == '/register';

    if (!isLoggedIn && !isGoingToAuth) {
      return '/login';
    }
    if (isLoggedIn && isGoingToAuth) {
      return '/';
    }
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterPage(),
    ),
    ShellRoute(
      builder: (context, state, child) {
        return BlocProvider(
          create: (context) => sl<ExpenseBloc>()..add(LoadExpenses()),
          child: child,
        );
      },
      routes: [
        GoRoute(path: '/', builder: (context, state) => const MainPage()),
        GoRoute(
          path: '/add-expense',
          builder: (context, state) => const AddExpensePage(),
        ),
      ],
    ),
  ],
);
