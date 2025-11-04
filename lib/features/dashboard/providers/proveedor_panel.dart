// lib/features/dashboard/providers/proveedor_panel.dart
import 'package:flutter/material.dart';
import '../models/estadisticas_panel.dart';
import '../../../core/database/ayudante_base_datos.dart';

class ProveedorPanel extends ChangeNotifier {
  final AyudanteBaseDatos _ayudanteBd = AyudanteBaseDatos();

  EstadisticasPanel? _estadisticas;
  bool _estaCargando = false;
  String? _error;
  bool _baseDatosReparada = false;
  bool _estaInicializado = false;

  EstadisticasPanel? get estadisticas => _estadisticas;
  bool get estaCargando => _estaCargando;
  String? get error => _error;
  bool get estaInicializado => _estaInicializado;

  Future<void> inicializarSiEsNecesario() async {
    if (!_estaInicializado) {
      await cargarDatosPanel();
      _estaInicializado = true;
    }
  }

  Future<void> cargarDatosPanel() async {
    if (_estaCargando) return;

    _estaCargando = true;
    _error = null;
    notifyListeners();

    try {
      final datosEstadisticas = await _ayudanteBd.obtenerEstadisticasPanel();
      _estadisticas = EstadisticasPanel.desdeMap(datosEstadisticas);

      if (_estadisticas!.totalProductos == 0 && !_baseDatosReparada) {
        print(
            '🔧 Datos inconsistentes detectados, verificando base de datos...');

        final reparada = await _ayudanteBd.verificarYRepararBaseDatos();
        if (reparada) {
          _baseDatosReparada = true;
          print('✅ Base de datos reparada, recargando datos...');

          final nuevosEstadisticas =
              await _ayudanteBd.obtenerEstadisticasPanel();
          _estadisticas = EstadisticasPanel.desdeMap(nuevosEstadisticas);
        }
      }

      print(
          '📊 Panel cargado: ${_estadisticas!.totalProductos} productos, \${_estadisticas!.ventasHoy} en ventas');
    } catch (e) {
      print('❌ Error cargando panel: $e');

      if (e.toString().contains('no such column: recibo_enviado')) {
        print('🔧 Error de columna detectado, reparando automáticamente...');

        try {
          await _ayudanteBd.verificarYRepararBaseDatos();
          _baseDatosReparada = true;

          final datosEstadisticas =
              await _ayudanteBd.obtenerEstadisticasPanel();
          _estadisticas = EstadisticasPanel.desdeMap(datosEstadisticas);
          print('✅ Panel reparado y cargado exitosamente');
        } catch (errorReparacion) {
          _error = 'Error al reparar la base de datos: $errorReparacion';
          _estadisticas = EstadisticasPanel.vacio();
        }
      } else {
        _error = 'Error al cargar datos del panel: $e';
        _estadisticas = EstadisticasPanel.vacio();
      }
    } finally {
      _estaCargando = false;
      notifyListeners();
    }
  }

  Future<void> actualizar() async {
    print('🔄 Refrescando panel...');
    await cargarDatosPanel();
  }

  Future<void> forzarRecarga() async {
    _baseDatosReparada = false;
    _estaInicializado = false;
    await cargarDatosPanel();
  }

  void limpiarError() {
    _error = null;
    notifyListeners();
  }

  String get resumenVentas {
    if (_estadisticas == null) return 'Sin datos';

    final ventas = _estadisticas!.ventasHoy;
    final cantidad = _estadisticas!.cantidadVentasHoy;

    if (cantidad == 0) return 'Sin ventas hoy';

    return '\${ventas.toStringAsFixed(0)} en $cantidad ${cantidad == 1 ? 'venta' : 'ventas'}';
  }

  bool get tieneAlertas {
    return _estadisticas?.productosStockBajo != null &&
        _estadisticas!.productosStockBajo > 0;
  }

  String get mensajeAlerta {
    if (!tieneAlertas) return '';

    final cantidad = _estadisticas!.productosStockBajo;
    return '$cantidad ${cantidad == 1 ? 'producto tiene' : 'productos tienen'} stock bajo';
  }
}
