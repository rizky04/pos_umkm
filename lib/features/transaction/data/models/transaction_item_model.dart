import 'package:equatable/equatable.dart';
import '../../../../core/constants/database_constants.dart';
import '../../../product/data/models/product_model.dart';

class TransactionItemModel extends Equatable {
  final int? id;
  final int? transactionId;
  final int productId;
  final String productName;
  final int quantity;
  final double price;
  final double subtotal;
  
  // Objek Produk Asli (hanya digunakan di memory untuk referensi)
  final ProductModel? product;

  const TransactionItemModel({
    this.id,
    this.transactionId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
    required this.subtotal,
    this.product,
  });

  Map<String, dynamic> toMap(int transId) {
    return {
      if (id != null) DatabaseConstants.colId: id,
      DatabaseConstants.colTransItemTransId: transId,
      DatabaseConstants.colTransItemProductId: productId,
      DatabaseConstants.colTransItemQuantity: quantity,
      DatabaseConstants.colTransItemPrice: price,
      DatabaseConstants.colTransItemSubtotal: subtotal,
    };
  }

  factory TransactionItemModel.fromMap(Map<String, dynamic> map) {
    return TransactionItemModel(
      id: map[DatabaseConstants.colId],
      transactionId: map[DatabaseConstants.colTransItemTransId],
      productId: map[DatabaseConstants.colTransItemProductId],
      productName: map['productName'] ?? '', // Mengambil hasil JOIN
      quantity: map[DatabaseConstants.colTransItemQuantity],
      price: map[DatabaseConstants.colTransItemPrice],
      subtotal: map[DatabaseConstants.colTransItemSubtotal],
    );
  }

  TransactionItemModel copyWith({
    int? id,
    int? transactionId,
    int? quantity,
    double? subtotal,
  }) {
    return TransactionItemModel(
      id: id ?? this.id,
      transactionId: transactionId ?? this.transactionId,
      productId: productId,
      productName: productName,
      quantity: quantity ?? this.quantity,
      price: price,
      subtotal: subtotal ?? this.subtotal,
      product: product,
    );
  }

  @override
  List<Object?> get props => [id, transactionId, productId, quantity, price, subtotal];
}
