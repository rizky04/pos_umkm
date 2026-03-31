import 'package:equatable/equatable.dart';

abstract class TransactionHistoryEvent extends Equatable {
  const TransactionHistoryEvent();

  @override
  List<Object?> get props => [];
}

class LoadTransactions extends TransactionHistoryEvent {
  final DateTime? filterDate;
  const LoadTransactions({this.filterDate});

  @override
  List<Object?> get props => [filterDate];
}
