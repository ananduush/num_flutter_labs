import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/api_service.dart';
import '../models/product.dart';

class ProductProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  List<String> _categories = ['All'];

  // Getters
  List<Product> get products => _filteredProducts;
  List<Product> get allProducts => _products;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  List<String> get categories => _categories;
  bool get hasProducts => _products.isNotEmpty;

  /// Initialize products by loading from cache or server
  Future<void> initializeProducts() async {
    _setLoading(true);
    try {
      // Try to load from cache first
      await loadProductsFromCache();
      
      // If no cached products or cache is old, fetch from server
      if (_products.isEmpty || await _isCacheExpired()) {
        await fetchProductsFromServer();
      } else {
        // Use cached products but update filtered list
        _applyFilters();
      }
    } catch (e) {
      _setError('Failed to load products: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Fetch products from server
  Future<void> fetchProductsFromServer() async {
    try {
      final productsData = await _apiService.getProducts();
      _products = productsData.map((data) => Product.fromJson(data)).toList();
      
      // Extract unique categories
      _extractCategories();
      
      // Apply current filters
      _applyFilters();
      
      // Cache products for offline use
      await _cacheProducts();
      
    } catch (e) {
      throw Exception('Failed to fetch products from server: $e');
    }
  }

  /// Refresh products from server
  Future<void> refreshProducts() async {
    _setLoading(true);
    _setError(null);
    
    try {
      await fetchProductsFromServer();
    } catch (e) {
      _setError('Failed to refresh products: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Load products from cache
  Future<void> loadProductsFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final productsJsonString = prefs.getString('cached_products');
      
      if (productsJsonString != null) {
        final productsJson = jsonDecode(productsJsonString) as List;
        _products = productsJson.map((data) => Product.fromJson(data)).toList();
        _extractCategories();
        _applyFilters();
      }
    } catch (e) {
      print('Failed to load products from cache: $e');
      _products = [];
    }
  }

  /// Cache products locally
  Future<void> _cacheProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final productsJson = _products.map((product) => product.toJson()).toList();
      await prefs.setString('cached_products', jsonEncode(productsJson));
      await prefs.setInt('products_cache_time', DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      print('Failed to cache products: $e');
    }
  }

  /// Check if cache is expired (older than 1 hour)
  Future<bool> _isCacheExpired() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheTime = prefs.getInt('products_cache_time') ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      const cacheExpiryDuration = 60 * 60 * 1000; // 1 hour in milliseconds
      
      return (now - cacheTime) > cacheExpiryDuration;
    } catch (e) {
      return true; // Consider expired if we can't check
    }
  }

  /// Extract unique categories from products
  void _extractCategories() {
    final categorySet = <String>{'All'};
    for (var product in _products) {
      categorySet.add(_capitalizeCategory(product.category));
    }
    _categories = categorySet.toList()..sort();
  }

  /// Capitalize category name for display
  String _capitalizeCategory(String category) {
    return category.split(' ').map((word) => 
      word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : ''
    ).join(' ');
  }

  /// Search products by query
  void searchProducts(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilters();
    notifyListeners();
  }

  /// Filter products by category
  void filterByCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  /// Apply search and category filters
  void _applyFilters() {
    _filteredProducts = _products.where((product) {
      // Category filter
      bool matchesCategory = _selectedCategory == 'All' || 
                            _capitalizeCategory(product.category) == _selectedCategory;
      
      // Search filter
      bool matchesSearch = _searchQuery.isEmpty ||
                          product.title.toLowerCase().contains(_searchQuery) ||
                          product.description.toLowerCase().contains(_searchQuery) ||
                          product.category.toLowerCase().contains(_searchQuery);
      
      return matchesCategory && matchesSearch;
    }).toList();
  }

  /// Get product by ID
  Product? getProductById(int id) {
    try {
      return _products.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get products by category
  List<Product> getProductsByCategory(String category) {
    if (category == 'All') return _products;
    return _products.where((product) => 
      _capitalizeCategory(product.category) == category
    ).toList();
  }

  /// Get featured products (highest rated)
  List<Product> getFeaturedProducts({int limit = 6}) {
    final sortedProducts = List<Product>.from(_products);
    sortedProducts.sort((a, b) => b.rating.rate.compareTo(a.rating.rate));
    return sortedProducts.take(limit).toList();
  }

  /// Get products on sale (random selection for demo)
  List<Product> getDiscountedProducts({int limit = 4}) {
    final shuffledProducts = List<Product>.from(_products);
    shuffledProducts.shuffle();
    return shuffledProducts.take(limit).toList();
  }

  /// Sort products
  void sortProducts(String sortBy) {
    switch (sortBy) {
      case 'name_asc':
        _filteredProducts.sort((a, b) => a.title.compareTo(b.title));
        break;
      case 'name_desc':
        _filteredProducts.sort((a, b) => b.title.compareTo(a.title));
        break;
      case 'price_asc':
        _filteredProducts.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        _filteredProducts.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'rating_desc':
        _filteredProducts.sort((a, b) => b.rating.rate.compareTo(a.rating.rate));
        break;
      case 'popularity':
        _filteredProducts.sort((a, b) => b.rating.count.compareTo(a.rating.count));
        break;
      default:
        // Default sorting (by ID)
        _filteredProducts.sort((a, b) => a.id.compareTo(b.id));
    }
    notifyListeners();
  }

  /// Clear all filters
  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = 'All';
    _applyFilters();
    notifyListeners();
  }

  /// Get product count for category
  int getCategoryCount(String category) {
    if (category == 'All') return _products.length;
    return _products.where((product) => 
      _capitalizeCategory(product.category) == category
    ).length;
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