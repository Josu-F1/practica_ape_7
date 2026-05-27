from flask import Flask, request, Response, jsonify
from flask_cors import CORS
import xml.etree.ElementTree as ET
from xml.dom import minidom

app = Flask(__name__)
CORS(app)

IVA_PORCENTAJE = 0.15

@app.route("/")
def inicio():
    return "Servicio de Facturación TechStore 360 funcionando"

@app.route("/api/productos")
def obtener_productos():
    productos = [
        {
            "id": 1,
            "nombre": "Laptop Pro 16",
            "precio": 1200.00,
            "stock": 10,
            "imagen_url": "https://images.unsplash.com/photo-1517336714731-489689fd1ca8?auto=format&fit=crop&q=80&w=250&h=250"
        },
        {
            "id": 2,
            "nombre": "Monitor 4K HDR",
            "precio": 350.00,
            "stock": 5,
            "imagen_url": "https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?auto=format&fit=crop&q=80&w=250&h=250"
        },
        {
            "id": 3,
            "nombre": "Teclado Mecánico RGB",
            "precio": 85.50,
            "stock": 20,
            "imagen_url": "https://images.unsplash.com/photo-1511467687858-23d96c32e4ae?auto=format&fit=crop&q=80&w=250&h=250"
        },
        {
            "id": 4,
            "nombre": "Mouse Gaming Inalámbrico",
            "precio": 45.00,
            "stock": 15,
            "imagen_url": "https://images.unsplash.com/photo-1527443195645-1133e7d2b33e?auto=format&fit=crop&q=80&w=250&h=250"
        },
        {
            "id": 5,
            "nombre": "Audífonos Noise Cancelling",
            "precio": 180.00,
            "stock": 8,
            "imagen_url": "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&q=80&w=250&h=250"
        }
    ]
    return jsonify(productos)

def validar_datos(datos):
    errores = []
    if datos is None:
        errores.append({
            "campo": "body",
            "error": "No se recibió un JSON válido."
        })
        return errores

    if not datos.get("numero"):
        errores.append({
            "campo": "numero",
            "error": "El número de factura es obligatorio."
        })

    if not datos.get("fecha"):
        errores.append({
            "campo": "fecha",
            "error": "La fecha es obligatoria."
        })

    cliente = datos.get("cliente")
    if not isinstance(cliente, dict):
        errores.append({
            "campo": "cliente",
            "error": "Los datos del cliente son obligatorios."
        })
    else:
        if not cliente.get("nombre"):
            errores.append({
                "campo": "cliente.nombre",
                "error": "El nombre del cliente es obligatorio."
            })
        if not cliente.get("cedula_ruc"):
            errores.append({
                "campo": "cliente.cedula_ruc",
                "error": "La cédula o RUC es obligatoria."
            })
        if not cliente.get("correo"):
            errores.append({
                "campo": "cliente.correo",
                "error": "El correo es obligatorio."
            })
        if not cliente.get("direccion"):
            errores.append({
                "campo": "cliente.direccion",
                "error": "La dirección es obligatoria."
            })

    productos = datos.get("productos")
    if not isinstance(productos, list) or len(productos) == 0:
        errores.append({
            "campo": "productos",
            "error": "Debe existir al menos un producto."
        })
    else:
        for i, producto in enumerate(productos, start=1):
            if not producto.get("nombre"):
                errores.append({
                    "campo": f"productos[{i}].nombre",
                    "error": "El nombre del producto es obligatorio."
                })
            try:
                cantidad = float(producto.get("cantidad", 0))
                if cantidad <= 0:
                    errores.append({
                        "campo": f"productos[{i}].cantidad",
                        "error": "La cantidad debe ser mayor a 0."
                    })
            except ValueError:
                errores.append({
                    "campo": f"productos[{i}].cantidad",
                    "error": "La cantidad debe ser numérica."
                })

            try:
                precio_unitario = float(producto.get("precio_unitario", 0))
                if precio_unitario <= 0:
                    errores.append({
                        "campo": f"productos[{i}].precio_unitario",
                        "error": "El precio unitario debe ser mayor a 0."
                    })
            except ValueError:
                errores.append({
                    "campo": f"productos[{i}].precio_unitario",
                    "error": "El precio unitario debe ser numérico."
                })

    return errores

def formatear_xml(elemento):
    xml_sin_formato = ET.tostring(elemento, encoding="utf-8")
    xml_formateado = minidom.parseString(xml_sin_formato).toprettyxml(indent="  ")
    return xml_formateado

def crear_factura_xml(datos):
    factura = ET.Element("Factura")

 
    cabecera = ET.SubElement(factura, "Cabecera")
    ET.SubElement(cabecera, "Numero").text = datos["numero"]
    ET.SubElement(cabecera, "Fecha").text = datos["fecha"]

    cliente = ET.SubElement(factura, "Cliente")
    ET.SubElement(cliente, "Nombre").text = datos["cliente"]["nombre"]
    ET.SubElement(cliente, "CedulaRUC").text = datos["cliente"]["cedula_ruc"]
    ET.SubElement(cliente, "Correo").text = datos["cliente"]["correo"]
    ET.SubElement(cliente, "Direccion").text = datos["cliente"]["direccion"]

  
    detalles = ET.SubElement(factura, "Detalles")
    subtotal_general = 0

    for item in datos["productos"]:
        cantidad = float(item["cantidad"])
        precio_unitario = float(item["precio_unitario"])
        subtotal_producto = cantidad * precio_unitario
        subtotal_general += subtotal_producto

        producto = ET.SubElement(detalles, "Producto")
        ET.SubElement(producto, "Nombre").text = item["nombre"]
        ET.SubElement(producto, "Cantidad").text = str(cantidad)
        ET.SubElement(producto, "PrecioUnitario").text = f"{precio_unitario:.2f}"
        ET.SubElement(producto, "Subtotal").text = f"{subtotal_producto:.2f}"


    iva = subtotal_general * IVA_PORCENTAJE
    total = subtotal_general + iva

    totales = ET.SubElement(factura, "Totales")
    ET.SubElement(totales, "Subtotal").text = f"{subtotal_general:.2f}"
    ET.SubElement(totales, "IVA").text = f"{iva:.2f}"
    ET.SubElement(totales, "Total").text = f"{total:.2f}"


    ET.SubElement(factura, "Estado").text = "Generada"

    return formatear_xml(factura)

@app.route("/api/factura", methods=["POST"])
def generar_factura():
    datos = request.get_json()
    errores = validar_datos(datos)

    if errores:
        return jsonify({
            "estado": "error",
            "mensaje": "Datos inválidos. No se pudo generar la factura.",
            "errores": errores
        }), 400

    xml_factura = crear_factura_xml(datos)
    return Response(xml_factura, mimetype="application/xml; charset=utf-8")

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
