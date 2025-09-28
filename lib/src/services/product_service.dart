import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductService {
  static const String baseUrl = "https://dummyjson.com/products";
  final Map<String, String> _headers = {
    "Content-Type": "application/json",
    "Accept": "application/json",
  };

  // GET lista de productos
  Future<List<Product>> getProducts() async {
    final res = await http.get(Uri.parse(baseUrl));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final List list = data['products'];
      return list.map((e) => Product.fromJson(e)).toList();
    } else {
      throw Exception("Error al obtener productos (${res.statusCode})");
    }
  }

  // GET detalle
  Future<Product> getProduct(int id) async {
    final res = await http.get(Uri.parse("$baseUrl/$id"));
    if (res.statusCode == 200) {
      return Product.fromJson(jsonDecode(res.body));
    } else {
      throw Exception("Error al obtener producto (${res.statusCode})");
    }
  }

  // POST crear (se quita 'id' del body para que lo genere el servidor de prueba)
  Future<Product> createProduct(Product product) async {
    final body = product.toJson();
    if (body['id'] == 0) body.remove('id'); // que el servidor asigne id
    final res = await http.post(
      Uri.parse("$baseUrl/add"),
      headers: _headers,
      body: jsonEncode(body),
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      return Product.fromJson(jsonDecode(res.body));
    } else {
      throw Exception("Error al crear producto (${res.statusCode})");
    }
  }

  // PATCH editar (patch suele ser más confiable para APIs de prueba)
  Future<Product> updateProduct(Product product) async {
    final body = {
      "title": product.title,
      "description": product.description,
      "price": product.price,
      "thumbnail": product.thumbnail,
    };
    final res = await http.patch(
      Uri.parse("$baseUrl/${product.id}"),
      headers: _headers,
      body: jsonEncode(body),
    );
    if (res.statusCode == 200) {
      return Product.fromJson(jsonDecode(res.body));
    } else {
      throw Exception("Error al actualizar producto (${res.statusCode})");
    }
  }


  // DELETE eliminar
  Future<void> deleteProduct(int id) async {
    final res = await http.delete(Uri.parse("$baseUrl/$id"));
    if (res.statusCode != 200) {
      throw Exception("Error al eliminar producto (${res.statusCode})");
    }
  }
}
