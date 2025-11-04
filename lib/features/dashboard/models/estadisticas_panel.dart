// lib/features/dashboard/models/estadisticas_panel.dart
class EstadisticasPanel {
  final double ventasHoy;
  final int cantidadVentasHoy;
  final int totalProductos;
  final int productosStockBajo;
  final int lotesVencidos;
  final int lotesProximosVencer;
  final List<VentaReciente> ventasRecientes;

  EstadisticasPanel({
    required this.ventasHoy,
    required this.cantidadVentasHoy,
    required this.totalProductos,
    required this.productosStockBajo,
    required this.lotesVencidos,
    required this.lotesProximosVencer,
    required this.ventasRecientes,
  });

  factory EstadisticasPanel.desdeMap(Map<String, dynamic> mapa) {
    return EstadisticasPanel(
      ventasHoy: (mapa['ventasHoy'] ?? 0).toDouble(),
      cantidadVentasHoy: mapa['cantidadVentasHoy'] ?? 0,
      totalProductos: mapa['totalProductos'] ?? 0,
      productosStockBajo: mapa['productosStockBajo'] ?? 0,
      lotesVencidos: mapa['lotesVencidos'] ?? 0,
      lotesProximosVencer: mapa['lotesProximosVencer'] ?? 0,
      ventasRecientes: (mapa['ventasRecientes'] as List<dynamic>? ?? [])
          .map((elemento) =>
              VentaReciente.desdeMap(elemento as Map<String, dynamic>))
          .toList(),
    );
  }

  factory EstadisticasPanel.vacio() {
    return EstadisticasPanel(
      ventasHoy: 0,
      cantidadVentasHoy: 0,
      totalProductos: 0,
      productosStockBajo: 0,
      lotesVencidos: 0,
      lotesProximosVencer: 0,
      ventasRecientes: [],
    );
  }
}

class VentaReciente {
  final String numeroVenta;
  final double total;
  final DateTime fechaVenta;
  final bool reciboEnviado;

  VentaReciente({
    required this.numeroVenta,
    required this.total,
    required this.fechaVenta,
    required this.reciboEnviado,
  });

  factory VentaReciente.desdeMap(Map<String, dynamic> mapa) {
    return VentaReciente(
      numeroVenta: mapa['numero_venta'] ?? 'N/A',
      total: (mapa['total'] ?? 0).toDouble(),
      fechaVenta: mapa['fecha_venta'] != null
          ? DateTime.parse(mapa['fecha_venta'])
          : DateTime.now(),
      reciboEnviado: (mapa['recibo_enviado'] ?? 0) == 1,
    );
  }
}
