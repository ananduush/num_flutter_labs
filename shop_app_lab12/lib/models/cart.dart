import 'package:json_annotation/json_annotation.dart';

part 'cart.g.dart';

@JsonSerializable()
class Cart {
  final int id;
  final int userId;
  @JsonKey(name: 'date')
  final DateTime date;
  final List<CartItem> products;

  Cart({
    required this.id,
    required this.userId,
    required this.date,
    required this.products,
  });

  factory Cart.fromJson(Map<String, dynamic> json) => _$CartFromJson(json);
  Map<String, dynamic> toJson() => _$CartToJson(this);

  /// Calculate total quantity of items in cart
  int get totalQuantity {
    return products.fold(0, (total, item) => total + item.quantity);
  }

  /// Check if cart is empty
  bool get isEmpty => products.isEmpty;

  /// Check if cart is not empty
  bool get isNotEmpty => products.isNotEmpty;
}

@JsonSerializable()
class CartItem {
  final int productId;
  final int quantity;

  CartItem({
    required this.productId,
    required this.quantity,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) => _$CartItemFromJson(json);
  Map<String, dynamic> toJson() => _$CartItemToJson(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem && other.productId == productId;
  }

  @override
  int get hashCode => productId.hashCode;

  /// Create a copy of this cart item with updated quantity
  CartItem copyWith({int? quantity}) {
    return CartItem(
      productId: productId,
      quantity: quantity ?? this.quantity,
    );
  }
}

/// Local cart item model that includes product details
/// Used for displaying cart items with full product information
class LocalCartItem {
  final int productId;
  final String title;
  final double price;
  final String image;
  final String category;
  int quantity;

  LocalCartItem({
    required this.productId,
    required this.title,
    required this.price,
    required this.image,
    required this.category,
    required this.quantity,
  });

  /// Calculate total price for this item
  double get totalPrice => price * quantity;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LocalCartItem && other.productId == productId;
  }

  @override
  int get hashCode => productId.hashCode;
}