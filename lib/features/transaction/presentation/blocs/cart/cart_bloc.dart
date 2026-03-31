import 'package:flutter_bloc/flutter_bloc.dart';
import 'cart_event.dart';
import 'cart_state.dart';
import '../../../data/models/transaction_item_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../../debt/data/repositories/debt_repository.dart';
import '../../../../debt/data/models/debt_model.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final TransactionRepository repository;
  final DebtRepository debtRepository;

  CartBloc({required this.repository, required this.debtRepository}) : super(const CartState()) {
    on<AddProductToCart>(_onAddProduct);
    on<RemoveItemFromCart>(_onRemoveItem);
    on<UpdateItemQuantity>(_onUpdateQuantity);
    on<SetDiscount>(_onSetDiscount);
    on<SetTax>(_onSetTax);
    on<ClearCart>(_onClearCart);
    on<CheckoutCart>(_onCheckoutCart);
  }

  void _onAddProduct(AddProductToCart event, Emitter<CartState> emit) {
    if (event.product.id == null) return;
    
    final currentItems = List<TransactionItemModel>.from(state.items);
    final existingIndex = currentItems.indexWhere((i) => i.productId == event.product.id);

    if (existingIndex >= 0) {
      // Jika sudah ada, tambah qty + 1
      final item = currentItems[existingIndex];
      // Pastikan stok cukup (optional validation di sini)
      if (item.quantity + 1 <= event.product.stock) {
        final newQty = item.quantity + 1;
        currentItems[existingIndex] = item.copyWith(
          quantity: newQty,
          subtotal: newQty * item.price,
        );
      } else {
        emit(state.copyWith(status: CartStatus.error, errorMessage: 'Stok tidak mencukupi!'));
        emit(state.copyWith(status: CartStatus.updated)); // Reset status error
        return;
      }
    } else {
      // Jika baru masukkan produk
      if (event.product.stock > 0) {
        currentItems.add(
          TransactionItemModel(
            productId: event.product.id!,
            productName: event.product.name,
            price: event.product.sellingPrice,
            quantity: 1,
            subtotal: event.product.sellingPrice,
            product: event.product,
          )
        );
      } else {
        emit(state.copyWith(status: CartStatus.error, errorMessage: 'Stok Habis!'));
        emit(state.copyWith(status: CartStatus.updated));
        return;
      }
    }

    emit(state.copyWith(items: currentItems, status: CartStatus.updated));
  }

  void _onRemoveItem(RemoveItemFromCart event, Emitter<CartState> emit) {
    final currentItems = state.items.where((i) => i.productId != event.productId).toList();
    emit(state.copyWith(items: currentItems, status: CartStatus.updated));
  }

  void _onUpdateQuantity(UpdateItemQuantity event, Emitter<CartState> emit) {
    final currentItems = List<TransactionItemModel>.from(state.items);
    final index = currentItems.indexWhere((i) => i.productId == event.productId);

    if (index >= 0) {
      if (event.quantity <= 0) {
        // Hapus jika qty 0
        currentItems.removeAt(index);
      } else {
        final item = currentItems[index];
        if (item.product != null && event.quantity <= item.product!.stock) {
          currentItems[index] = item.copyWith(
            quantity: event.quantity,
            subtotal: event.quantity * item.price,
          );
        } else {
          emit(state.copyWith(status: CartStatus.error, errorMessage: 'Jumlah melebihi stok tersedia.'));
          emit(state.copyWith(status: CartStatus.updated));
          return;
        }
      }
      emit(state.copyWith(items: currentItems, status: CartStatus.updated));
    }
  }

  void _onSetDiscount(SetDiscount event, Emitter<CartState> emit) {
    emit(state.copyWith(discount: event.discount, status: CartStatus.updated));
  }

  void _onSetTax(SetTax event, Emitter<CartState> emit) {
    emit(state.copyWith(tax: event.tax, status: CartStatus.updated));
  }

  void _onClearCart(ClearCart event, Emitter<CartState> emit) {
    // Reset to brand new state
    emit(const CartState());
  }

  Future<void> _onCheckoutCart(CheckoutCart event, Emitter<CartState> emit) async {
    if (state.items.isEmpty) return;
    
    emit(state.copyWith(status: CartStatus.loading));
    
    try {
      final transaction = TransactionModel(
        totalAmount: state.totalAmount,
        discount: state.discount,
        tax: state.tax,
        paymentMethod: event.paymentMethod,
        status: 'PAID', // Transaksi dicatat sebagai PAID karena sudah "diselesaikan" meskipun via Kasbon
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        items: state.items,
      );

      await repository.insertTransaction(transaction);

      // Jika pembayaran adalah Kasbon, buat entri di tabel debts
      if (event.paymentMethod == 'Kasbon' && event.customerName != null) {
        final debt = DebtModel(
          customerName: event.customerName!,
          amount: state.totalAmount,
          remainingAmount: state.totalAmount,
          status: 'pending',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          dueDate: DateTime.now().add(const Duration(days: 30)), // Default 30 hari
        );
        await debtRepository.insertDebt(debt);
      }
      
      emit(state.copyWith(status: CartStatus.success));
      // Reset is called by UI via ClearCart
    } catch (e) {
      emit(state.copyWith(status: CartStatus.error, errorMessage: e.toString()));
    }
  }
}
