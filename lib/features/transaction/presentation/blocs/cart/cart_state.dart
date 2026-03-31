import 'package:equatable/equatable.dart';
import '../../../data/models/transaction_item_model.dart';

enum CartStatus { initial, updated, loading, success, error }

class CartState extends Equatable {
  final List<TransactionItemModel> items;
  final double discount;
  final double tax;
  final CartStatus status;
  final String? errorMessage;

  const CartState({
    this.items = const [],
    this.discount = 0.0,
    this.tax = 0.0,
    this.status = CartStatus.initial,
    this.errorMessage,
  });

  double get subtotalAmount {
    return items.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  double get totalAmount {
    // Formula sederhana: (Subtotal - Diskon) + Tax
    // Bisa disesuaikan tipe tax nominal atau persen
    final total = subtotalAmount - discount + tax;
    return total > 0 ? total : 0;
  }

  CartState copyWith({
    List<TransactionItemModel>? items,
    double? discount,
    double? tax,
    CartStatus? status,
    String? errorMessage,
  }) {
    return CartState(
      items: items ?? this.items,
      discount: discount ?? this.discount,
      tax: tax ?? this.tax,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [items, discount, tax, status, errorMessage];
}
