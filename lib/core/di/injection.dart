import 'package:get_it/get_it.dart';
import '../../features/product/data/repositories/product_repository.dart';
import '../../features/product/presentation/blocs/category/category_bloc.dart';
import '../../features/product/presentation/blocs/product/product_bloc.dart';
import '../../features/transaction/data/repositories/transaction_repository.dart';
import '../../features/transaction/presentation/blocs/cart/cart_bloc.dart';
import '../../features/transaction/presentation/blocs/history/transaction_history_bloc.dart';
import '../../features/debt/data/repositories/debt_repository.dart';
import '../../features/debt/presentation/blocs/debt_bloc.dart';
import '../services/printer_service.dart';

final locator = GetIt.instance;

void init() {
  // Services
  locator.registerLazySingleton<PrinterService>(() => PrinterService());

  // Repositories
  locator.registerLazySingleton<ProductRepository>(() => ProductRepository());
  locator.registerLazySingleton<TransactionRepository>(() => TransactionRepository());
  locator.registerLazySingleton<DebtRepository>(() => DebtRepository());

  // BLoCs
  locator.registerFactory(() => CategoryBloc(repository: locator()));
  locator.registerFactory(() => ProductBloc(repository: locator()));
  locator.registerFactory(() => CartBloc(repository: locator(), debtRepository: locator()));
  locator.registerFactory(() => TransactionHistoryBloc(repository: locator()));
  locator.registerFactory(() => DebtBloc(repository: locator()));
}
