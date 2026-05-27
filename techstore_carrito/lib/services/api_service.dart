import 'dart:convert';
import 'package:http/http.dart' as http;
import '../main.dart';
import '../models/producto.dart';
import '../models/item_carrito.dart';

class ApiService {
  static const String baseUrl = "http://10.79.23.55:5001";
  static const String baseUrl1 = "http://10.79.23.55:5000";


  Future<List<Producto>> obtenerProductos() async {
    final url = Uri.parse("$baseUrl/api/productos");
    // Se importa tokenGlobal de main.dart si es necesario, 
    // pero aquí asumimos que ya tienes acceso a él.
    final response = await http.get(url, headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer $tokenGlobal"
    });

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((item) => Producto.fromJson(item)).toList();
    } else {
      throw Exception("No se pudieron obtener los productos.");
    }
  }
  

  Future<String> generarFactura(List<ItemCarrito> carrito) async {
    final url = Uri.parse("$baseUrl1/api/factura");
    final datosCompra = {
      "numero": "F1004",
      "fecha": "2026-05-21",
      "cliente": {
        "nombre": "josue",
        "cedula_ruc": "1728394056",
        "correo": "carlos.andrade@example.com",
        "direccion": "Av. Los Shyris 789, Quito",
      },
      "productos": carrito.map((item) => item.toJsonFactura()).toList(),
    };
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(datosCompra),
    );
    if (response.statusCode == 200) {
      return response.body;
    } else {
      return "Error ${response.statusCode}:\n${response.body}";
    }
  }
}
