import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://fakestoreapi.com/';

  /// Makes a GET request to the specified endpoint
  Future<dynamic> get(String endpoint, {String? token}) async {
    try {
      final headers = <String, String>{
        'Content-Type': 'application/json',
      };
      
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      );

      return _handleResponse(response);
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      throw Exception('Failed to perform GET request: $e');
    }
  }

  /// Makes a POST request to the specified endpoint
  Future<dynamic> post(String endpoint, Map<String, dynamic> body, {String? token}) async {
    try {
      final headers = <String, String>{
        'Content-Type': 'application/json',
      };
      
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      throw Exception('Failed to perform POST request: $e');
    }
  }

  /// Makes a PUT request to the specified endpoint
  Future<dynamic> put(String endpoint, Map<String, dynamic> body, {String? token}) async {
    try {
      final headers = <String, String>{
        'Content-Type': 'application/json',
      };
      
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      throw Exception('Failed to perform PUT request: $e');
    }
  }

  /// Makes a DELETE request to the specified endpoint
  Future<dynamic> delete(String endpoint, {String? token}) async {
    try {
      final headers = <String, String>{
        'Content-Type': 'application/json',
      };
      
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      );

      return _handleResponse(response);
    } on SocketException {
      throw Exception('No internet connection');
    } catch (e) {
      throw Exception('Failed to perform DELETE request: $e');
    }
  }

  /// Handles HTTP response and returns parsed JSON or throws appropriate exceptions
  dynamic _handleResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        try {
          return jsonDecode(response.body);
        } catch (e) {
          throw Exception('Failed to parse response JSON: $e');
        }
      case 400:
        throw Exception('Bad request: ${response.body}');
      case 401:
        throw Exception('Unauthorized access');
      case 403:
        throw Exception('Forbidden access');
      case 404:
        throw Exception('Resource not found');
      case 500:
        throw Exception('Internal server error');
      default:
        throw Exception('Request failed with status: ${response.statusCode}. ${response.reasonPhrase}');
    }
  }

  // Specific API methods for the shopping app

  /// Login with username and password
  Future<Map<String, dynamic>> login(String username, String password) async {
    return await post('auth/login', {
      'username': username,
      'password': password,
    });
  }

  /// Get all users (used to find user ID from username)
  Future<List<dynamic>> getUsers() async {
    return await get('users');
  }

  /// Get all products
  Future<List<dynamic>> getProducts() async {
    return await get('products');
  }

  /// Get user's cart by user ID
  Future<List<dynamic>> getUserCart(int userId, {String? token}) async {
    return await get('carts/user/$userId', token: token);
  }

  /// Add a new cart
  Future<Map<String, dynamic>> addCart(Map<String, dynamic> cartData, {String? token}) async {
    return await post('carts', cartData, token: token);
  }

  /// Update an existing cart
  Future<Map<String, dynamic>> updateCart(int cartId, Map<String, dynamic> cartData, {String? token}) async {
    return await put('carts/$cartId', cartData, token: token);
  }

  /// Get a single product by ID
  Future<Map<String, dynamic>> getProduct(int productId) async {
    return await get('products/$productId');
  }
}