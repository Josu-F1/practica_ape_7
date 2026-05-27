import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../models/item_carrito.dart';
import '../services/api_service.dart';

class CarritoPage extends StatefulWidget {
  const CarritoPage({super.key});

  @override
  State<CarritoPage> createState() => _CarritoPageState();
}

class _CarritoPageState extends State<CarritoPage> {
  final ApiService apiService = ApiService();
  List<Producto> productos = [];
  List<ItemCarrito> carrito = [];
  bool cargandoProductos = true;
  bool generandoFactura = false;
  String resultadoXml = "";
  String mensajeError = "";
  @override
  void initState() {
    super.initState();
    cargarProductos();
  }

  Future<void> cargarProductos() async {
    try {
      final data = await apiService.obtenerProductos();
      setState(() {
        productos = data;
        cargandoProductos = false;
      });
    } catch (e) {
      setState(() {
        mensajeError = e.toString();
        cargandoProductos = false;
      });
    }
  }

  void agregarAlCarrito(Producto producto) {
    final index = carrito.indexWhere((item) => item.producto.id == producto.id);
    setState(() {
      if (index >= 0) {
        carrito[index].cantidad++;
      } else {
        carrito.add(ItemCarrito(producto: producto));
      }
    });
  }

  void quitarDelCarrito(ItemCarrito item) {
    final index = carrito.indexWhere(
      (elemento) => elemento.producto.id == item.producto.id,
    );
    setState(() {
      if (carrito[index].cantidad > 1) {
        carrito[index].cantidad--;
      } else {
        carrito.removeAt(index);
      }
    });
  }

  void limpiarCarrito() {
    setState(() {
      carrito.clear();
      resultadoXml = "";
    });
  }

  double get subtotal {
    return carrito.fold(0, (total, item) => total + item.subtotal);
  }

  double get iva {
    return subtotal * 0.15;
  }

  double get total {
    return subtotal + iva;
  }

  Future<void> generarFactura() async {
    if (carrito.isEmpty) {
      setState(() {
        resultadoXml = "Debe agregar al menos un producto al carrito.";
      });
      return;
    }
    setState(() {
      generandoFactura = true;
      resultadoXml = "";
    });
    try {
      final respuesta = await apiService.generarFactura(carrito);
      setState(() {
        resultadoXml = respuesta;
        generandoFactura = false;
      });
    } catch (e) {
      setState(() {
        resultadoXml = "Error al conectar con el servidor: $e";
        generandoFactura = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("TechStore 360 - Carrito SOA"),
        centerTitle: true,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 850) {
            return _vistaMovil();
          }
          return Row(
            children: [
              Expanded(flex: 2, child: _panelProductos()),
              Expanded(flex: 2, child: _panelCarrito()),
              Expanded(flex: 3, child: _panelFactura()),
            ],
          );
        },
      ),
    );
  }

  Widget _vistaMovil() {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 380, child: _panelProductos()),
          SizedBox(height: 380, child: _panelCarrito()),
          SizedBox(height: 420, child: _panelFactura()),
        ],
      ),
    );
  }

  Widget _panelProductos() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey.shade100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Productos desde SQL",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (cargandoProductos)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (mensajeError.isNotEmpty)
            Expanded(child: Center(child: Text(mensajeError)))
          else
            Expanded(
              child: ListView.builder(
                itemCount: productos.length,
                itemBuilder: (context, index) {
                  final producto = productos[index];
                  return Card(
                    child: ListTile(
                      leading: producto.imagenUrl.isNotEmpty
                          ? Image.network(
                              producto.imagenUrl,
                              width: 45,
                              height: 45,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) {
                                return const Icon(Icons.image_not_supported);
                              },
                            )
                          : const Icon(Icons.devices),
                      title: Text(producto.nombre),
                      subtitle: Text(
                        "Precio: \$${producto.precio.toStringAsFixed(2)} | Stock: ${producto.stock}",
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.add_shopping_cart),
                        onPressed: () => agregarAlCarrito(producto),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _panelCarrito() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Carrito de compras",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: carrito.isEmpty
                ? const Center(child: Text("No hay productos en el carrito."))
                : ListView.builder(
                    itemCount: carrito.length,
                    itemBuilder: (context, index) {
                      final item = carrito[index];
                      return Card(
                        child: ListTile(
                          title: Text(item.producto.nombre),
                          subtitle: Text(
                            "Cantidad: ${item.cantidad} | Precio: \$${item.producto.precio.toStringAsFixed(2)}",
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text("\$${item.subtotal.toStringAsFixed(2)}"),
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () => quitarDelCarrito(item),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const Divider(),
          Text("Subtotal: \$${subtotal.toStringAsFixed(2)}"),
          Text("IVA 15%: \$${iva.toStringAsFixed(2)}"),
          Text(
            "Total: \$${total.toStringAsFixed(2)}",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: generandoFactura ? null : generarFactura,
                  icon: const Icon(Icons.receipt_long),
                  label: Text(
                    generandoFactura ? "Generando..." : "Generar factura",
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: limpiarCarrito,
                icon: const Icon(Icons.delete),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _panelFactura() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.black87,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Factura XML",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                resultadoXml.isEmpty
                    ? "Aquí aparecerá la factura XML generada por el servicio REST..."
                    : resultadoXml,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: "monospace",
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
