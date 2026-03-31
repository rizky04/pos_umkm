import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'core/di/injection.dart' as di;
import 'features/product/presentation/blocs/category/category_bloc.dart';
import 'features/product/presentation/blocs/product/product_bloc.dart';
import 'features/transaction/presentation/blocs/cart/cart_bloc.dart';
import 'features/transaction/presentation/blocs/history/transaction_history_bloc.dart';
import 'features/debt/presentation/blocs/debt_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  di.init(); // Initialize Dependency Injection
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => di.locator<CategoryBloc>()..add(LoadCategories())),
        BlocProvider(create: (_) => di.locator<ProductBloc>()..add(LoadProducts())),
        BlocProvider(create: (_) => di.locator<CartBloc>()),
        BlocProvider(create: (_) => di.locator<TransactionHistoryBloc>()),
        BlocProvider(create: (_) => di.locator<DebtBloc>()),
      ],
      child: MaterialApp.router(
        title: 'POS UMKM',
        theme: AppTheme.lightTheme,
        routerConfig: AppRouter.router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
