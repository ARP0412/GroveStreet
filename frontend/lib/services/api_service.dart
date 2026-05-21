import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/session_manager.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  
  // Productos
  static Future<List<dynamic>> getProducts() async {
    final url = Uri.parse('$baseUrl/products/');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      return jsonDecode(resp.body);
    } else {
      throw Exception('Error cargando productos');
    }
  }

  // Autenticación
  static Future<Map<String, dynamic>> registerUser(
      String name, String email, String password) async {
        
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await SessionManager.saveUser(data['user']);
        return {'status': 200, 'data': data};
      } else {
        return {
          'status': response.statusCode,
          'message': jsonDecode(response.body)['detail'] ?? 'Error desconocido'
        };
      }
    } catch (e) {
      return {'status': 500, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> loginUser(
      String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await SessionManager.saveUser(data['user']);
        return {'status': 200, 'data': data};
      } else {
        return {
          'status': response.statusCode,
          'message': jsonDecode(response.body)['detail'] ?? 'Error en login'
        };
      }
    } catch (e) {
      return {'status': 500, 'message': e.toString()};
    }
  }

  // Carrito
  static Future<Map<String, dynamic>> getCart(int userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/cart/$userId/'),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> addToCart(
      int userId, int productId, int quantity) async {
    final response = await http.post(
      Uri.parse('$baseUrl/add-to-cart/'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "user_id": userId,
        "product_id": productId,
        "quantity": quantity,
      }),
    );

    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> removeCartItem(int itemId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/remove-cart-item/$itemId/'),
    );
    return jsonDecode(response.body);
  }

  // Checkout
static Future<Map<String, dynamic>> checkout(List<Map<String, dynamic>> items) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/checkout/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"items": items}),
    );

    return jsonDecode(response.body);
  } catch (e) {
    return {"error": e.toString()};
  }
}


  // Actualizar Datos Usuario 
  static Future<bool> updateUser(Map<String, dynamic> data) async {
  final response = await http.patch(
    Uri.parse("$baseUrl/update_user/"),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode(data),
  );

  return response.statusCode == 200;
}

static Future<List<dynamic>> getProductImages(
int productId
) async {

 final url = Uri.parse(
 '$baseUrl/products/$productId/images/'
 );

 final resp = await http.get(url);

 if(resp.statusCode==200){

   return jsonDecode(resp.body);

 }

 throw Exception(
 'Error cargando imágenes'
 );

}

























}
