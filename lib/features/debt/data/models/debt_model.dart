import 'package:equatable/equatable.dart';
import '../../../../core/constants/database_constants.dart';

class DebtModel extends Equatable {
  final int? id;
  final String customerName;
  final double amount;
  final double remainingAmount;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime dueDate;

  const DebtModel({
    this.id,
    required this.customerName,
    required this.amount,
    required this.remainingAmount,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.dueDate,
  });

  DebtModel copyWith({
    int? id,
    String? customerName,
    double? amount,
    double? remainingAmount,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? dueDate,
  }) {
    return DebtModel(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      amount: amount ?? this.amount,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) DatabaseConstants.colId: id,
      DatabaseConstants.colDebtCustomerName: customerName,
      DatabaseConstants.colDebtAmount: amount,
      DatabaseConstants.colDebtRemainingAmount: remainingAmount,
      DatabaseConstants.colDebtStatus: status,
      DatabaseConstants.colCreatedAt: createdAt.toIso8601String(),
      DatabaseConstants.colUpdatedAt: updatedAt.toIso8601String(),
      DatabaseConstants.colDebtDueDate: dueDate.toIso8601String(),
    };
  }

  factory DebtModel.fromMap(Map<String, dynamic> map) {
    return DebtModel(
      id: map[DatabaseConstants.colId],
      customerName: map[DatabaseConstants.colDebtCustomerName],
      amount: map[DatabaseConstants.colDebtAmount],
      remainingAmount: map[DatabaseConstants.colDebtRemainingAmount],
      status: map[DatabaseConstants.colDebtStatus],
      createdAt: DateTime.parse(map[DatabaseConstants.colCreatedAt]),
      updatedAt: DateTime.parse(map[DatabaseConstants.colUpdatedAt]),
      dueDate: DateTime.parse(map[DatabaseConstants.colDebtDueDate]),
    );
  }

  @override
  List<Object?> get props => [
        id,
        customerName,
        amount,
        remainingAmount,
        status,
        createdAt,
        updatedAt,
        dueDate,
      ];
}
