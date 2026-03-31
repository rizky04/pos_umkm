import 'package:equatable/equatable.dart';
import '../../../../product/data/models/product_model.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();
  
  @override
  List<Object?> get props => [];
}

class AddProductToCart extends CartEvent {
  final ProductModel product;
  const AddProductToCart(this.product);

  @override
  List<Object?> get props => [product];
}

class RemoveItemFromCart extends CartEvent {
  final int productId;
  const RemoveItemFromCart(this.productId);

  @override
  List<Object?> get props => [productId];
}

class UpdateItemQuantity extends CartEvent {
  final int productId;
  final int quantity;
  const UpdateItemQuantity(this.productId, this.quantity);

  @override
  List<Object?> get props => [productId, quantity];
}

class SetDiscount extends CartEvent {
  final double discount;
  const SetDiscount(this.discount);

  @override
  List<Object?> get props => [discount];
}

class SetTax extends CartEvent {
  final double tax;
  const SetTax(this.tax);

  @override
  List<Object?> get props => [tax];
}

class CheckoutCart extends CartEvent {
  final String paymentMethod;
  final String? customerName;
  const CheckoutCart({required this.paymentMethod, this.customerName});

  @override
  List<Object?> get props => [paymentMethod, customerName];
}

class ClearCart extends CartEvent {}
