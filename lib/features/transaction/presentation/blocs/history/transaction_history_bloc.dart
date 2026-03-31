import 'package:flutter_bloc/flutter_bloc.dart';
import 'transaction_history_event.dart';
import 'transaction_history_state.dart';
import '../../../data/repositories/transaction_repository.dart';

class TransactionHistoryBloc extends Bloc<TransactionHistoryEvent, TransactionHistoryState> {
  final TransactionRepository repository;

  TransactionHistoryBloc({required this.repository}) : super(TransactionHistoryInitial()) {
    on<LoadTransactions>(_onLoadTransactions);
  }

  Future<void> _onLoadTransactions(LoadTransactions event, Emitter<TransactionHistoryState> emit) async {
    emit(TransactionHistoryLoading());
    try {
      final transactions = await repository.getAllTransactions(filterDate: event.filterDate);
      emit(TransactionHistoryLoaded(transactions));
    } catch (e) {
      emit(TransactionHistoryError(e.toString()));
    }
  }
}
