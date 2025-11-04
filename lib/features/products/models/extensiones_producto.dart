// lib/features/products/models/extensiones_producto.dart
import 'producto.dart';

extension ExtensionesProducto on Producto {
  int get stockActualSeguro => stockActual;

  int get stockMinimoSeguro => stockMinimo ?? 0;

  bool get tieneStockBajo {
    final stock = stockActualSeguro;
    final minimo = stockMinimoSeguro;
    return stock > 0 && stock <= minimo;
  }

  bool get sinStock => stockActualSeguro <= 0;

  bool get tieneStockSuficiente => stockActualSeguro > stockMinimoSeguro;

  bool get necesitaReabastecimientoUrgente {
    final stock = stockActualSeguro;
    final minimo = stockMinimoSeguro;
    return stock == 0 || (minimo > 0 && stock < (minimo * 0.5));
  }

  String get codigoParaMostrar {
    if (codigoBarras != null && codigoBarras!.isNotEmpty) {
      return codigoBarras!;
    }
    if (codigoInterno != null && codigoInterno!.isNotEmpty) {
      return codigoInterno!;
    }
    return 'PROD-${id?.toString().padLeft(6, '0') ?? '000000'}';
  }

  String get unidadMedidaParaMostrar {
    if (unidadMedida == null || unidadMedida!.isEmpty) {
      return 'unidad';
    }

    final Map<String, String> mapaUnidades = {
      'kilogramo': 'kg',
      'gramo': 'g',
      'litro': 'L',
      'mililitro': 'mL',
      'paquete': 'pqt',
      'caja': 'caja',
      'docena': 'dz',
      'unidad': 'und',
    };

    return mapaUnidades[unidadMedida!.toLowerCase()] ?? unidadMedida!;
  }

  String get textoEstadoStock {
    if (sinStock) return 'Sin stock';
    if (tieneStockBajo) return 'Stock bajo';
    if (necesitaReabastecimientoUrgente) return 'Reabastecimiento urgente';
    return 'Stock normal';
  }

  String get colorEstadoStock {
    if (sinStock) return 'error';
    if (tieneStockBajo) return 'warning';
    if (necesitaReabastecimientoUrgente) return 'warning';
    return 'success';
  }

  double? get margenGanancia {
    if (precioCosto == null || precioCosto! <= 0) return null;
    return ((precioVenta - precioCosto!) / precioCosto!) * 100;
  }

  String get textoMargenGanancia {
    final margen = margenGanancia;
    if (margen == null) return 'No calculado';
    return '${margen.toStringAsFixed(1)}%';
  }

  double get valorInventario => stockActualSeguro * precioVenta;

  double get valorInventarioCosto {
    if (precioCosto == null) return 0;
    return stockActualSeguro * precioCosto!;
  }

  String get resumen {
    return '$nombre - Stock: $stockActualSeguro $unidadMedidaParaMostrar - \$${precioVenta.toStringAsFixed(0)}';
  }

  bool get estaDisponible => activo && stockActualSeguro > 0;

  int? get diasUltimaActualizacion {
    if (fechaActualizacion == null) return null;
    return DateTime.now().difference(fechaActualizacion!).inDays;
  }

  bool get esNuevo {
    if (fechaCreacion == null) return false;
    return DateTime.now().difference(fechaCreacion!).inDays <= 7;
  }

  int get cantidadLotesActivos => lotes.where((lote) => lote.activo).length;

  bool get tieneLotesProximosVencer {
    final fechaLimite = DateTime.now().add(const Duration(days: 7));
    return lotes.any((lote) =>
        lote.activo &&
        lote.fechaVencimiento != null &&
        lote.fechaVencimiento!.isBefore(fechaLimite) &&
        lote.fechaVencimiento!.isAfter(DateTime.now()));
  }

  bool get tieneLotesVencidos {
    final ahora = DateTime.now();
    return lotes.any((lote) =>
        lote.activo &&
        lote.fechaVencimiento != null &&
        lote.fechaVencimiento!.isBefore(ahora));
  }
}
