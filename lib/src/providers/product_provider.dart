import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _service = ProductService();

  // lista completa (mezcla de API + locales)
  List<Product> _products = [];

  Product? _selectedProduct;
  bool _isLoading = false;
  String? _error;

  // IDs locales empiezan aquí para no chocar con IDs de DummyJSON
  static const int _localIdStart = 10000;
  int _localIdCounter = _localIdStart;

  // getters
  List<Product> get products => _products;
  Product? get selectedProduct => _selectedProduct;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  /// FETCH LIST: trae desde API y preserva productos locales ya creados en memoria
  Future<void> fetchProducts() async {
    _setLoading(true);
    try {
      final apiList = await _service.getProducts(); // puede lanzar
      // extraer locales que ya tenga la lista actual (si existen)
      final localList = _products.where((p) => p.id >= _localIdStart).toList();
      // combinar: api primero, luego locales
      _products = [...apiList, ...localList];
      _error = null;
    } catch (e) {
      _error = e.toString();
      // si la llamada falla, no perder locales que pudiera haber
      // (mantener lo que ya estaba en _products)
    } finally {
      _setLoading(false);
    }
  }

  /// FETCH DETAIL: si es local, usarlo en memoria; si no, pedir a la API
  Future<void> fetchProduct(int id) async {
    _setLoading(true);
    try {
      if (id >= _localIdStart) {
        // producto creado localmente -> buscar en memoria
        _selectedProduct = _products.firstWhere(
              (p) => p.id == id,
          orElse: () => throw Exception('Producto local no encontrado'),
        );
      } else {
        // producto "API" -> pedir a servicio
        try {
          _selectedProduct = await _service.getProduct(id);
        } catch (e) {
          // fallback: por si está en memoria por alguna razón
          _selectedProduct = _products.firstWhere(
                (p) => p.id == id,
            orElse: () => throw Exception('Producto no encontrado (API error)'),
          );
        }
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
      _selectedProduct = null;
    } finally {
      _setLoading(false);
    }
  }

  /// ADD: ya no dependemos del POST de prueba; creamos localmente con ID único
  Future<Product?> addProduct(Product product) async {
    _setLoading(true);
    try {
      // siempre creamos localmente para evitar conflictos con la API de pruebas
      final Product newProduct = product.copyWith(id: _localIdCounter++);
      _products.insert(0, newProduct);
      _error = null;
      return newProduct;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// UPDATE: si es local -> actualizar en memoria. Si es API -> llamar al servicio.
  Future<Product?> updateProduct(Product product) async {
    _setLoading(true);
    try {
      Product updated;
      if (product.id >= _localIdStart) {
        // producto local -> actualizar en memoria
        updated = product;
      } else {
        // producto API -> llamar PATCH
        updated = await _service.updateProduct(product);
      }

      final index = _products.indexWhere((p) => p.id == updated.id);
      if (index != -1) {
        _products[index] = updated;
      } else {
        // si por alguna razón no estaba en lista, insertemos al inicio
        _products.insert(0, updated);
      }

      if (_selectedProduct != null && _selectedProduct!.id == updated.id) {
        _selectedProduct = updated;
      }

      _error = null;
      return updated;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// DELETE: si es local -> borrar en memoria; si es API -> pedir al servicio
  Future<bool> deleteProduct(int id) async {
    _setLoading(true);
    try {
      if (id >= _localIdStart) {
        // borrar local
        _products.removeWhere((p) => p.id == id);
        if (_selectedProduct != null && _selectedProduct!.id == id) {
          _selectedProduct = null;
        }
      } else {
        // pedir a API (DummyJSON acepta delete pero no persiste en su DB real)
        await _service.deleteProduct(id);
        _products.removeWhere((p) => p.id == id);
        if (_selectedProduct != null && _selectedProduct!.id == id) {
          _selectedProduct = null;
        }
      }
      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }
}
