import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/product.dart';

// ---------- События ----------
abstract class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

class AddProductEvent extends CartEvent {
  final Product product;
  const AddProductEvent(this.product);

  @override
  List<Object?> get props => [product];
}

class RemoveProductEvent extends CartEvent {
  final int productId;
  const RemoveProductEvent(this.productId);

  @override
  List<Object?> get props => [productId];
}

class ClearCartEvent extends CartEvent {
  const ClearCartEvent();
}

// ---------- Состояние ----------
class CartState extends Equatable {
  final List<Product> items;
  final double totalPrice;
  final int count;

  const CartState({
    required this.items,
    required this.totalPrice,
    required this.count,
  });

  const CartState.empty()
      : items = const [],
        totalPrice = 0,
        count = 0;

  factory CartState.fromItems(List<Product> items) {
    return CartState(
      items: List.unmodifiable(items),
      totalPrice: items.fold<double>(0, (sum, p) => sum + p.price),
      count: items.length,
    );
  }

  @override
  List<Object?> get props => [items, totalPrice, count];
}

// ---------- Bloc ----------
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState.empty()) {
    on<AddProductEvent>(_onAdd);
    on<RemoveProductEvent>(_onRemove);
    on<ClearCartEvent>(_onClear);
  }

  void _onAdd(AddProductEvent event, Emitter<CartState> emit) {
    emit(CartState.fromItems([...state.items, event.product]));
  }

  void _onRemove(RemoveProductEvent event, Emitter<CartState> emit) {
    final updated = [...state.items];
    final index = updated.indexWhere((p) => p.id == event.productId);
    if (index == -1) return;

    updated.removeAt(index);
    emit(CartState.fromItems(updated));
  }

  void _onClear(ClearCartEvent event, Emitter<CartState> emit) {
    emit(const CartState.empty());
  }
}