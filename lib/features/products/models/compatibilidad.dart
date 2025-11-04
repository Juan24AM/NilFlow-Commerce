// lib/features/products/models/compatibilidad.dart
import 'producto.dart';
import '../widgets/tarjeta_producto.dart';

typedef ProductCard = TarjetaProducto;

class Product extends Producto {
  Product({
    super.id,
    required super.nombre,
    super.descripcion,
    super.idCategoria,
    super.codigoInterno,
    super.codigoBarras,
    super.precioCosto,
    required super.precioVenta,
    super.stockMinimo,
    super.unidadMedida,
    super.activo = true,
    super.fechaCreacion,
    super.fechaActualizacion,
    super.nombreCategoria,
    super.lotes = const [],
    int? stockActualDesdeConsulta,
  }) : super(stockActualDesdeConsulta: stockActualDesdeConsulta);

  factory Product.desdeMapa(Map<String, dynamic> mapa) {
    return Product(
      id: mapa['id'],
      nombre: mapa['nombre'] ?? '',
      descripcion: mapa['descripcion'],
      idCategoria: mapa['categoria_id'],
      codigoInterno: mapa['codigo_interno'],
      codigoBarras: mapa['codigo_barras'],
      precioCosto: mapa['precio_costo'] != null
          ? (mapa['precio_costo'] as num).toDouble()
          : null,
      precioVenta: (mapa['precio_venta'] ?? 0).toDouble(),
      stockMinimo: mapa['stock_minimo'],
      unidadMedida: mapa['unidad_medida'],
      activo: mapa['activo'] == 1,
      fechaCreacion: mapa['fecha_creacion'] != null
          ? DateTime.parse(mapa['fecha_creacion'])
          : null,
      fechaActualizacion: mapa['fecha_actualizacion'] != null
          ? DateTime.parse(mapa['fecha_actualizacion'])
          : null,
      nombreCategoria: mapa['categoria_nombre'],
      stockActualDesdeConsulta: mapa['stock_actual'] != null
          ? (mapa['stock_actual'] as num).toInt()
          : null,
    );
  }
}
