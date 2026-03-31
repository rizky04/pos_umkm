import 'package:equatable/equatable.dart';
import '../../data/models/debt_model.dart';

abstract class DebtEvent extends Equatable {
  const DebtEvent();

  @override
  List<Object?> get props => [];
}

class LoadDebts extends DebtEvent {}

class AddDebt extends DebtEvent {
  final DebtModel debt;
  const AddDebt(this.debt);
  @override
  List<Object?> get props => [debt];
}

class PayDebtInstallment extends DebtEvent {
  final int debtId;
  final double paymentAmount;
  const PayDebtInstallment(this.debtId, this.paymentAmount);
  @override
  List<Object?> get props => [debtId, paymentAmount];
}

class DeleteDebt extends DebtEvent {
  final int id;
  const DeleteDebt(this.id);
  @override
  List<Object?> get props => [id];
}
