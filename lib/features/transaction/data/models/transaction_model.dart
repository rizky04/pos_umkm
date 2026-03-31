import 'package:equatable/equatable.dart';
import '../../../../core/constants/database_constants.dart';
import 'transaction_item_model.dart';

class TransactionModel extends Equatable {
  final int? id;
  final double totalAmount;
  final double discount;
  final double tax;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  final List<TransactionItemModel>? items;

  const TransactionModel({
    this.id,
    required this.totalAmount,
    required this.discount,
    required this.tax,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.items,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) DatabaseConstants.colId: id,
      DatabaseConstants.colTransactionTotalAmount: totalAmount,
      DatabaseConstants.colTransactionDiscount: discount,
      DatabaseConstants.colTransactionTax: tax,
      DatabaseConstants.colTransactionPaymentMethod: paymentMethod,
      DatabaseConstants.colTransactionStatus: status,
      DatabaseConstants.colCreatedAt: createdAt.toIso8601String(),
      DatabaseConstants.colUpdatedAt: updatedAt.toIso8601String(),
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map, {List<TransactionItemModel>? items}) {
    return TransactionModel(
      id: map[DatabaseConstants.colId],
      totalAmount: map[DatabaseConstants.colTransactionTotalAmount],
      discount: map[DatabaseConstants.colTransactionDiscount],
      tax: map[DatabaseConstants.colTransactionTax],
      paymentMethod: map[DatabaseConstants.colTransactionPaymentMethod],
      status: map[DatabaseConstants.colTransactionStatus],
      createdAt: DateTime.parse(map[DatabaseConstants.colCreatedAt]),
      updatedAt: DateTime.parse(map[DatabaseConstants.colUpdatedAt]),
      items: items,
    );
  }

  @override
  List<Object?> get props => [id, totalAmount, discount, tax, paymentMethod, status, createdAt, updatedAt, items];
}
