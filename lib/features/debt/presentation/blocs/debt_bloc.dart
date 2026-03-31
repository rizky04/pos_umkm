import 'package:flutter_bloc/flutter_bloc.dart';
import 'debt_event.dart';
import 'debt_state.dart';
import '../../data/repositories/debt_repository.dart';

class DebtBloc extends Bloc<DebtEvent, DebtState> {
  final DebtRepository repository;

  DebtBloc({required this.repository}) : super(DebtInitial()) {
    on<LoadDebts>(_onLoadDebts);
    on<AddDebt>(_onAddDebt);
    on<PayDebtInstallment>(_onPayDebtInstallment);
    on<DeleteDebt>(_onDeleteDebt);
  }

  Future<void> _onLoadDebts(LoadDebts event, Emitter<DebtState> emit) async {
    emit(DebtLoading());
    try {
      final debts = await repository.getAllDebts();
      emit(DebtLoaded(debts));
    } catch (e) {
      emit(DebtError(e.toString()));
    }
  }

  Future<void> _onAddDebt(AddDebt event, Emitter<DebtState> emit) async {
    try {
      await repository.insertDebt(event.debt);
      add(LoadDebts()); // Reload setelah nambah kasbon baru
    } catch (e) {
      emit(DebtError(e.toString()));
    }
  }

  Future<void> _onPayDebtInstallment(PayDebtInstallment event, Emitter<DebtState> emit) async {
    try {
      await repository.payInstallment(event.debtId, event.paymentAmount);
      add(LoadDebts());
    } catch (e) {
      emit(DebtError(e.toString()));
    }
  }

  Future<void> _onDeleteDebt(DeleteDebt event, Emitter<DebtState> emit) async {
    try {
      await repository.deleteDebt(event.id);
      add(LoadDebts());
    } catch (e) {
      emit(DebtError(e.toString()));
    }
  }
}
