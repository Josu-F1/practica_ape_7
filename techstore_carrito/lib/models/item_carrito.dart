import 'producto.dart';

class ItemCarrito {
  final Producto producto;
  int cantidad;
  ItemCarrito({required this.producto, this.cantidad = 1});
  double get subtotal => producto.precio * cantidad;
  Map<String, dynamic> toJsonFactura() {
    return {
      "nombre": producto.nombre,
      "cantidad": cantidad,
      "precio_unitario": producto.precio,
    };
  }
}
