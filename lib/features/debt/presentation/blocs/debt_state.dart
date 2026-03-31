import 'package:equatable/equatable.dart';
import '../../data/models/debt_model.dart';

abstract class DebtState extends Equatable {
  const DebtState();
  
  @override
  List<Object?> get props => [];
}

class DebtInitial extends DebtState {}

class DebtLoading extends DebtState {}

class DebtLoaded extends DebtState {
  final List<DebtModel> debts;

  const DebtLoaded(this.debts);

  @override
  List<Object?> get props => [debts];
}

class DebtError extends DebtState {
  final String message;

  const DebtError(this.message);

  @override
  List<Object?> get props => [message];
}
