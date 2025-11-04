// lib/core/database/tablas_base_datos.dart
class TablasBaseDatos {
  static const String productos = 'productos';
  static const String categorias = 'categorias';
  static const String lotes = 'lotes';
  static const String movimientosInventario = 'movimientos_inventario';
  static const String ventas = 'ventas';
  static const String detalleVentas = 'detalle_ventas';

  static String get crearTablaVentas => '''
    CREATE TABLE IF NOT EXISTS ventas (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      numero_venta TEXT UNIQUE NOT NULL,
      fecha_venta TEXT NOT NULL,
      subtotal REAL NOT NULL,
      descuento REAL DEFAULT 0,
      impuestos REAL DEFAULT 0,
      total REAL NOT NULL,
      metodo_pago TEXT NOT NULL,
      comprobante_foto TEXT,
      cliente TEXT,
      vendedor TEXT DEFAULT 'Usuario',
      recibo_enviado INTEGER DEFAULT 0,
      activo INTEGER DEFAULT 1,
      fecha_creacion TEXT DEFAULT CURRENT_TIMESTAMP
    )
  ''';

  static String get crearTablaDetalleVentas => '''
    CREATE TABLE IF NOT EXISTS detalle_ventas (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      venta_id INTEGER NOT NULL,
      producto_id INTEGER NOT NULL,
      lote_id INTEGER,
      cantidad REAL NOT NULL,
      precio_unitario REAL NOT NULL,
      descuento_item REAL DEFAULT 0,
      subtotal_item REAL NOT NULL,
      FOREIGN KEY (venta_id) REFERENCES ventas (id),
      FOREIGN KEY (producto_id) REFERENCES productos (id),
      FOREIGN KEY (lote_id) REFERENCES lotes (id)
    )
  ''';

  static List<String> get crearIndicesVentas => [
        'CREATE INDEX IF NOT EXISTS idx_ventas_fecha ON ventas (fecha_venta)',
        'CREATE INDEX IF NOT EXISTS idx_ventas_activo ON ventas (activo)',
        'CREATE INDEX IF NOT EXISTS idx_ventas_numero ON ventas (numero_venta)',
        'CREATE INDEX IF NOT EXISTS idx_ventas_metodo_pago ON ventas (metodo_pago)',
        'CREATE INDEX IF NOT EXISTS idx_detalle_venta_id ON detalle_ventas (venta_id)',
        'CREATE INDEX IF NOT EXISTS idx_detalle_producto_id ON detalle_ventas (producto_id)',
        'CREATE INDEX IF NOT EXISTS idx_detalle_lote_id ON detalle_ventas (lote_id)',
      ];

  static String get obtenerVentasConDetallesConsulta => '''
    SELECT 
      v.*,
      dv.id as detalle_id,
      dv.cantidad,
      dv.precio_unitario,
      dv.descuento_item,
      dv.subtotal_item,
      p.nombre as producto_nombre,
      p.codigo_interno as producto_codigo,
      l.numero_lote,
      l.fecha_vencimiento
    FROM ventas v
    LEFT JOIN detalle_ventas dv ON v.id = dv.venta_id
    LEFT JOIN productos p ON dv.producto_id = p.id
    LEFT JOIN lotes l ON dv.lote_id = l.id
    WHERE v.activo = 1
    ORDER BY v.fecha_venta DESC, v.id DESC
  ''';

  static String get obtenerEstadisticasVentasDashboardConsulta => '''
    SELECT 
      COALESCE(SUM(CASE WHEN DATE(fecha_venta) = DATE('now', 'localtime') THEN total ELSE 0 END), 0) as ventas_hoy,
      COUNT(CASE WHEN DATE(fecha_venta) = DATE('now', 'localtime') THEN 1 END) as cantidad_ventas_hoy,
      COALESCE(SUM(CASE WHEN DATE(fecha_venta) >= DATE('now', 'localtime', '-7 days') THEN total ELSE 0 END), 0) as ventas_semana,
      COALESCE(SUM(CASE WHEN strftime('%Y-%m', fecha_venta) = strftime('%Y-%m', 'now', 'localtime') THEN total ELSE 0 END), 0) as ventas_mes
    FROM ventas 
    WHERE activo = 1
  ''';

  static String get obtenerProductosMasVendidosConsulta => '''
    SELECT 
      p.id,
      p.nombre,
      p.codigo_interno,
      SUM(dv.cantidad) as total_vendido,
      COUNT(DISTINCT v.id) as veces_vendido,
      SUM(dv.subtotal_item) as ingresos_totales
    FROM productos p
    INNER JOIN detalle_ventas dv ON p.id = dv.producto_id
    INNER JOIN ventas v ON dv.venta_id = v.id
    WHERE p.activo = 1 AND v.activo = 1
      AND DATE(v.fecha_venta) >= DATE('now', 'localtime', '-30 days')
    GROUP BY p.id, p.nombre, p.codigo_interno
    ORDER BY total_vendido DESC
    LIMIT 10
  ''';
}
