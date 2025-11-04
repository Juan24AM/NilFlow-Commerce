// lib/features/sales/services/servicio_ventas.dart
import 'dart:io';
import '../models/venta.dart';
import '../models/detalle_venta.dart';
import '../models/item_venta.dart';
import '../models/metodo_pago.dart';
import '../models/extensiones_venta.dart';
import '../../products/models/producto.dart';
import '../../products/models/lote.dart';
import '../../../core/database/ayudante_base_datos.dart';

class ServicioVentas {
  final AyudanteBaseDatos _ayudanteDB = AyudanteBaseDatos();

  Future<ResultadoValidacionVentas> validarElementosVenta(
      List<ItemVenta> elementos) async {
    try {
      final List<String> errores = [];
      final List<String> advertencias = [];

      for (final elemento in elementos) {
        if (elemento.cantidad <= 0) {
          errores.add(
              '${elemento.producto.nombre}: La cantidad debe ser mayor a 0');
          continue;
        }

        if (elemento.precioUnitario <= 0) {
          errores
              .add('${elemento.producto.nombre}: El precio debe ser mayor a 0');
          continue;
        }

        if (!elemento.tieneSuficienteStock) {
          if (elemento.lote != null) {
            errores.add(
                '${elemento.producto.nombre} (${elemento.lote!.numeroLote ?? 'Sin lote'}): '
                'Stock insuficiente. Disponible: ${elemento.lote!.cantidadActual}, '
                'Solicitado: ${elemento.cantidadParaMostrar}');
          } else {
            errores.add('${elemento.producto.nombre}: Stock insuficiente. '
                'Disponible: ${elemento.producto.stockActual}, '
                'Solicitado: ${elemento.cantidadParaMostrar}');
          }
        }

        if (elemento.lote != null && elemento.lote!.fechaVencimiento != null) {
          final diasParaVencer = elemento.lote!.fechaVencimiento!
              .difference(DateTime.now())
              .inDays;

          if (diasParaVencer <= 3 && diasParaVencer >= 0) {
            advertencias.add(
                '${elemento.producto.nombre}: El lote ${elemento.lote!.numeroLote} '
                'vence en $diasParaVencer días');
          } else if (diasParaVencer < 0) {
            errores.add(
                '${elemento.producto.nombre}: El lote ${elemento.lote!.numeroLote} '
                'ya está vencido');
          }
        }
      }

      return ResultadoValidacionVentas(
        esValido: errores.isEmpty,
        errores: errores,
        advertencias: advertencias,
      );
    } catch (e) {
      return ResultadoValidacionVentas(
        esValido: false,
        errores: ['Error validando productos: $e'],
        advertencias: [],
      );
    }
  }

  CalculoVenta calcularTotalesVenta(
    List<ItemVenta> elementos, {
    double descuentoGlobal = 0.0,
    double tasaImpuesto = 0.0,
  }) {
    double subtotal = 0.0;

    for (final elemento in elementos) {
      subtotal += elemento.subtotal;
    }

    final descuento = descuentoGlobal;
    final subtotalDespuesDescuento = subtotal - descuento;
    final impuestos = subtotalDespuesDescuento * (tasaImpuesto / 100);
    final total = subtotalDespuesDescuento + impuestos;

    return CalculoVenta(
      subtotal: subtotal,
      descuento: descuento,
      impuestos: impuestos,
      total: total,
      conteoElementos: elementos.length,
      cantidadTotal:
          elementos.fold(0.0, (suma, elemento) => suma + elemento.cantidad),
    );
  }

  Future<ResultadoProcesarVenta> procesarVenta({
    required List<ItemVenta> elementos,
    required MetodoPago metodoPago,
    String? cliente,
    String? vendedor,
    double descuentoGlobal = 0.0,
    double tasaImpuesto = 0.0,
    File? comprobantePago,
  }) async {
    try {
      final validacion = await validarElementosVenta(elementos);
      if (!validacion.esValido) {
        return ResultadoProcesarVenta.error(
            'Validación fallida: ${validacion.errores.join(', ')}');
      }

      final calculo = calcularTotalesVenta(
        elementos,
        descuentoGlobal: descuentoGlobal,
        tasaImpuesto: tasaImpuesto,
      );

      final numeroVenta = await _generarNumeroVentaUnico();

      final ahora = DateTime.now();
      final datosVenta = {
        'numero_venta': numeroVenta,
        'fecha_venta': ahora.toIso8601String(),
        'subtotal': calculo.subtotal,
        'descuento': calculo.descuento,
        'impuestos': calculo.impuestos,
        'total': calculo.total,
        'metodo_pago': metodoPago.valor,
        'comprobante_foto': comprobantePago?.path,
        'cliente': cliente,
        'vendedor': vendedor ?? 'Usuario',
        'recibo_enviado': 0,
        'activo': 1,
        'fecha_creacion': ahora.toIso8601String(),
      };

      final datosDetalles = elementos.map((elemento) {
        return {
          'producto_id': elemento.producto.id,
          'lote_id': elemento.lote?.id,
          'cantidad': elemento.cantidad,
          'precio_unitario': elemento.precioUnitario,
          'descuento_item': elemento.descuentoItem,
          'subtotal_item': elemento.subtotal,
        };
      }).toList();

      final ventaId = await _ayudanteDB.insertarVentaConDetalles(
        datosVenta,
        datosDetalles,
      );

      final venta = Venta(
        id: ventaId,
        numeroVenta: numeroVenta,
        fechaVenta: ahora,
        subtotal: calculo.subtotal,
        descuento: calculo.descuento,
        impuestos: calculo.impuestos,
        total: calculo.total,
        metodoPago: metodoPago,
        rutaComprobantePago: comprobantePago?.path,
        cliente: cliente,
        vendedor: vendedor ?? 'Usuario',
        reciboEnviado: false,
        estaActivo: true,
        fechaCreacion: ahora,
      );

      return ResultadoProcesarVenta.exitoso(
        venta: venta,
        advertencias: validacion.advertencias,
      );
    } catch (e) {
      return ResultadoProcesarVenta.error('Error procesando venta: $e');
    }
  }

  Future<List<Producto>> obtenerProductosDisponibles(
      {String? consultaBusqueda}) async {
    try {
      final resultado = await _ayudanteDB.obtenerProductosConStock(
          consultaBusqueda: consultaBusqueda);

      return resultado.map((mapa) {
        final stockTotal = (mapa['stock_total'] as num?)?.toDouble() ?? 0.0;
        final mapaProducto = Map<String, dynamic>.from(mapa);
        mapaProducto['stock_actual'] = stockTotal.toInt();

        return Producto.desdeMapa(mapaProducto);
      }).toList();
    } catch (e) {
      print('Error obteniendo productos disponibles: $e');
      return [];
    }
  }

  Future<List<Lote>> obtenerLotesDisponiblesParaProducto(int productoId) async {
    try {
      final resultado = await _ayudanteDB.obtenerLotesParaProducto(productoId);

      return resultado.map((mapa) => Lote.desdeMapa(mapa)).toList();
    } catch (e) {
      print('Error obteniendo lotes disponibles: $e');
      return [];
    }
  }

  Future<String> _generarNumeroVentaUnico() async {
    int intentos = 0;
    const maxIntentos = 10;

    while (intentos < maxIntentos) {
      final numeroVenta = ExtensionesVenta.generarNumeroVenta();

      final existe = await _ayudanteDB.existeNumeroVenta(numeroVenta);
      if (!existe) {
        return numeroVenta;
      }

      intentos++;
      await Future.delayed(const Duration(milliseconds: 10));
    }

    final ahora = DateTime.now();
    return 'V${ahora.year.toString().substring(2)}${ahora.month.toString().padLeft(2, '0')}${ahora.day.toString().padLeft(2, '0')}_${ahora.millisecondsSinceEpoch.toString().substring(8)}';
  }

  Future<bool> anularVenta(int ventaId, String razon) async {
    try {
      return await _ayudanteDB.anularVenta(ventaId);
    } catch (e) {
      print('Error anulando venta: $e');
      return false;
    }
  }

  Future<bool> validarDisponibilidadStock(int loteId, double cantidad) async {
    try {
      return await _ayudanteDB.validarDisponibilidadStock(loteId, cantidad);
    } catch (e) {
      print('Error validando disponibilidad de stock: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> obtenerHistorialVentasProducto(
    int productoId, {
    int limite = 20,
  }) async {
    try {
      return await _ayudanteDB.obtenerHistorialVentasProducto(productoId,
          limite: limite);
    } catch (e) {
      print('Error obteniendo historial de ventas: $e');
      return [];
    }
  }

  Future<Lote?> seleccionarMejorLoteParaProducto(
      int productoId, double cantidad) async {
    try {
      final lotes = await obtenerLotesDisponiblesParaProducto(productoId);

      if (lotes.isEmpty) return null;

      final lotesConStock =
          lotes.where((l) => l.cantidadActual >= cantidad).toList();

      if (lotesConStock.isEmpty) return null;

      lotesConStock.sort((a, b) {
        if (a.fechaVencimiento == null && b.fechaVencimiento == null) return 0;
        if (a.fechaVencimiento == null) return 1;
        if (b.fechaVencimiento == null) return -1;

        return a.fechaVencimiento!.compareTo(b.fechaVencimiento!);
      });

      return lotesConStock.first;
    } catch (e) {
      print('Error seleccionando mejor lote: $e');
      return null;
    }
  }
}

class ResultadoValidacionVentas {
  final bool esValido;
  final List<String> errores;
  final List<String> advertencias;

  const ResultadoValidacionVentas({
    required this.esValido,
    required this.errores,
    required this.advertencias,
  });

  bool get tieneAdvertencias => advertencias.isNotEmpty;
}

class CalculoVenta {
  final double subtotal;
  final double descuento;
  final double impuestos;
  final double total;
  final int conteoElementos;
  final double cantidadTotal;

  const CalculoVenta({
    required this.subtotal,
    required this.descuento,
    required this.impuestos,
    required this.total,
    required this.conteoElementos,
    required this.cantidadTotal,
  });
}

class ResultadoProcesarVenta {
  final bool estaExitoso;
  final Venta? venta;
  final String? error;
  final List<String> advertencias;

  const ResultadoProcesarVenta._({
    required this.estaExitoso,
    this.venta,
    this.error,
    this.advertencias = const [],
  });

  factory ResultadoProcesarVenta.exitoso({
    required Venta venta,
    List<String> advertencias = const [],
  }) {
    return ResultadoProcesarVenta._(
      estaExitoso: true,
      venta: venta,
      advertencias: advertencias,
    );
  }

  factory ResultadoProcesarVenta.error(String error) {
    return ResultadoProcesarVenta._(
      estaExitoso: false,
      error: error,
    );
  }

  bool get tieneAdvertencias => advertencias.isNotEmpty;
}
