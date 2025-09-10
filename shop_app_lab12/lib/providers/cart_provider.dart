import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/api_service.dart';
import '../models/cart.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<LocalCartItem> _cartItems = [];
  bool _isLoading = false;
  String? _error;
  int? _currentCartId;

  // Getters
  List<LocalCartItem> get cartItems => _cartItems;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);
  bool get isEmpty => _cartItems.isEmpty;
  bool get isNotEmpty => _cartItems.isNotEmpty;
  
  /// Calculate total price of all items in cart
  double get totalPrice => _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  
  /// Calculate total quantity of all items in cart
  int get totalQuantity => _cartItems.fold(0, (sum, item) => sum + item.quantity);

  /// Initialize cart by loading from server and local storage
  Future<void> initializeCart(int? userId, String? token) async {
    if (userId == null) return;
    
    _setLoading(true);
    try {
      // Try to load cart from server first
      await loadCartFromServer(userId, token);
    } catch (e) {
      // If server load fails, try to load from local storage
      await loadCartFromLocal();
      _setError('Failed to sync with server, using local cart: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Load cart from server
  Future<void> loadCartFromServer(int userId, String? token) async {
    try {
      final carts = await _apiService.getUserCart(userId, token: token);
      
      if (carts.isNotEmpty) {
        final cartData = carts.first;
        final cart = Cart.fromJson(cartData);
        _currentCartId = cart.id;
        
        // Convert CartItems to LocalCartItems by fetching product details
        _cartItems = [];
        for (var cartItem in cart.products) {
          try {
            final productData = await _apiService.getProduct(cartItem.productId);
            final product = Product.fromJson(productData);
            
            final localCartItem = LocalCartItem(
              productId: product.id,
              title: product.title,
              price: product.price,
              image: product.image,
              category: product.category,
              quantity: cartItem.quantity,
            );
            
            _cartItems.add(localCartItem);
          } catch (e) {
            // Skip items that can't be loaded
            print('Failed to load product ${cartItem.productId}: $e');
          }
        }
        
        // Save to local storage for offline access
        await saveCartToLocal();
      }
    } catch (e) {
      throw Exception('Failed to load cart from server: $e');
    }
  }

  /// Save cart to local storage
  Future<void> saveCartToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = _cartItems.map((item) => {
        'productId': item.productId,
        'title': item.title,
        'price': item.price,
        'image': item.image,
        'category': item.category,
        'quantity': item.quantity,
      }).toList();
      
      await prefs.setString('local_cart', jsonEncode(cartJson));
      if (_currentCartId != null) {
        await prefs.setInt('current_cart_id', _currentCartId!);
      }
    } catch (e) {
      print('Failed to save cart locally: $e');
    }
  }

  /// Load cart from local storage
  Future<void> loadCartFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJsonString = prefs.getString('local_cart');
      _currentCartId = prefs.getInt('current_cart_id');
      
      if (cartJsonString != null) {
        final cartJson = jsonDecode(cartJsonString) as List;
        _cartItems = cartJson.map((item) => LocalCartItem(
          productId: item['productId'],
          title: item['title'],
          price: (item['price'] as num).toDouble(),
          image: item['image'],
          category: item['category'],
          quantity: item['quantity'],
        )).toList();
      }
    } catch (e) {
      print('Failed to load cart from local storage: $e');
      _cartItems = [];
    }
  }

  /// Add item to cart
  Future<bool> addItem(Product product, {int quantity = 1}) async {
    _setLoading(true);
    _setError(null);
    
    try {
      // Check if item already exists in cart
      final existingIndex = _cartItems.indexWhere((item) => item.productId == product.id);
      
      if (existingIndex >= 0) {
        // Update quantity of existing item
        _cartItems[existingIndex].quantity += quantity;
      } else {
        // Add new item to cart
        final newItem = LocalCartItem(
          productId: product.id,
          title: product.title,
          price: product.price,
          image: product.image,
          category: product.category,
          quantity: quantity,
        );
        _cartItems.add(newItem);
      }

      // Save locally first (optimistic update)
      await saveCartToLocal();
      notifyListeners();

      // Try to sync with server
      await _syncCartWithServer();
      return true;
      
    } catch (e) {
      _setError('Failed to add item to cart: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Remove item from cart
  Future<bool> removeItem(int productId) async {
    _setLoading(true);
    _setError(null);
    
    try {
      _cartItems.removeWhere((item) => item.productId == productId);
      
      // Save locally first (optimistic update)
      await saveCartToLocal();
      notifyListeners();

      // Try to sync with server
      await _syncCartWithServer();
      return true;
      
    } catch (e) {
      _setError('Failed to remove item from cart: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Update item quantity in cart
  Future<bool> updateItemQuantity(int productId, int newQuantity) async {
    if (newQuantity <= 0) {
      return await removeItem(productId);
    }

    _setLoading(true);
    _setError(null);
    
    try {
      final itemIndex = _cartItems.indexWhere((item) => item.productId == productId);
      if (itemIndex >= 0) {
        _cartItems[itemIndex].quantity = newQuantity;
        
        // Save locally first (optimistic update)
        await saveCartToLocal();
        notifyListeners();

        // Try to sync with server
        await _syncCartWithServer();
        return true;
      }
      return false;
      
    } catch (e) {
      _setError('Failed to update item quantity: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Clear all items from cart
  Future<bool> clearCart() async {
    _setLoading(true);
    _setError(null);
    
    try {
      _cartItems.clear();
      
      // Save locally first (optimistic update)
      await saveCartToLocal();
      notifyListeners();

      // Try to sync with server
      await _syncCartWithServer();
      return true;
      
    } catch (e) {
      _setError('Failed to clear cart: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Sync cart with server
  Future<void> _syncCartWithServer() async {
    // This would be implemented based on user authentication state
    // For now, we'll just save locally since we need user ID and token
    print('Cart sync with server would happen here');
  }

  /// Get item quantity by product ID
  int getItemQuantity(int productId) {
    final item = _cartItems.firstWhere(
      (item) => item.productId == productId,
      orElse: () => LocalCartItem(
        productId: productId,
        title: '',
        price: 0,
        image: '',
        category: '',
        quantity: 0,
      ),
    );
    return item.quantity;
  }

  /// Check if product is in cart
  bool isInCart(int productId) {
    return _cartItems.any((item) => item.productId == productId);
  }

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Set error message
  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _setError(null);
  }
}