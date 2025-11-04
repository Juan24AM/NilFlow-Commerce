// lib/features/sales/providers/proveedor_historial_ventas.dart
import 'package:flutter/material.dart';
import '../models/venta.dart';
import '../models/metodo_pago.dart';
import '../services/servicio_exportacion_ventas.dart';
import '../../../core/database/ayudante_base_datos.dart';

class ProveedorHistorialVentas extends ChangeNotifier {
  final AyudanteBaseDatos _ayudanteDB = AyudanteBaseDatos();
  final ServicioExportacionVentas _servicioExportacion =
      ServicioExportacionVentas();

  List<Venta> _ventas = [];
  bool _estaCargando = false;
  String? _error;
  bool _estaInicializado = false;

  DateTime? _fechaInicioFiltro;
  DateTime? _fechaFinFiltro;
  MetodoPago? _metodoPagoFiltro;
  String _consultaBusqueda = '';
  String _filtroActual = 'todos';

  Map<String, dynamic>? _estadisticasPeriodoActual;
  Map<String, dynamic>? _estadisticasMetodosPago;

  final Map<String, List<Venta>> _cacheBusqueda = {};
  DateTime? _ultimaActualizacion;

  List<Venta> get ventas => _ventas;
  bool get estaCargando => _estaCargando;
  String? get error => _error;
  bool get estaInicializado => _estaInicializado;

  DateTime? get fechaInicioFiltro => _fechaInicioFiltro;
  DateTime? get fechaFinFiltro => _fechaFinFiltro;
  MetodoPago? get metodoPagoFiltro => _metodoPagoFiltro;
  String get consultaBusqueda => _consultaBusqueda;
  String get filtroActual => _filtroActual;

  Map<String, dynamic>? get estadisticasPeriodoActual =>
      _estadisticasPeriodoActual;
  Map<String, dynamic>? get estadisticasMetodosPago => _estadisticasMetodosPago;

  bool get tieneFiltrosAplicados =>
      _fechaInicioFiltro != null ||
      _fechaFinFiltro != null ||
      _metodoPagoFiltro != null ||
      _consultaBusqueda.isNotEmpty;

  bool get tieneVentas => _ventas.isNotEmpty;

  int get totalConteoVentas => _ventas.length;

  double get totalMontoVentas =>
      _ventas.fold(0.0, (suma, venta) => suma + venta.total);

  List<Venta> get ventasDeHoy {
    final hoy = DateTime.now();
    final inicioDelDia = DateTime(hoy.year, hoy.month, hoy.day);
    final finDelDia = DateTime(hoy.year, hoy.month, hoy.day, 23, 59, 59);

    return _ventas
        .where((venta) =>
            venta.fechaVenta.isAfter(inicioDelDia) &&
            venta.fechaVenta.isBefore(finDelDia))
        .toList();
  }

  List<Venta> get ventasEstaSemana {
    final ahora = DateTime.now();
    final inicioSemana = ahora.subtract(Duration(days: ahora.weekday - 1));

    return _ventas
        .where((venta) => venta.fechaVenta.isAfter(inicioSemana))
        .toList();
  }

  List<Venta> get ventasEsteMes {
    final ahora = DateTime.now();
    final inicioMes = DateTime(ahora.year, ahora.month, 1);

    return _ventas
        .where((venta) => venta.fechaVenta.isAfter(inicioMes))
        .toList();
  }

  Future<void> inicializar() async {
    if (_estaInicializado) return;

    _establecerCarga(true);
    _limpiarError();

    try {
      await cargarVentas();
      await cargarEstadisticasPeriodoActual();
      _estaInicializado = true;
      print('✅ ProveedorHistorialVentas inicializado correctamente');
    } catch (e) {
      _establecerError('Error inicializando historial de ventas: $e');
    } finally {
      _establecerCarga(false);
    }
  }

  Future<void> cargarVentas({bool forzarActualizacion = false}) async {
    if (_estaCargando && !forzarActualizacion) return;

    _establecerCarga(true);
    _limpiarError();

    try {
      if (!forzarActualizacion && _puedeUsarDatosEnCache()) {
        _establecerCarga(false);
        return;
      }

      final ventas = await _ayudanteDB.obtenerVentas(
        fechaInicio: _fechaInicioFiltro,
        fechaFin: _fechaFinFiltro,
        metodoPago: _metodoPagoFiltro?.valor,
        activo: true,
        limite: 500,
      );

      _ventas = ventas.map((ventaMapa) => Venta.desdeMapa(ventaMapa)).toList();

      if (_consultaBusqueda.isNotEmpty) {
        _aplicarFiltroBusqueda();
      }

      _ultimaActualizacion = DateTime.now();
      print('✅ Cargadas ${_ventas.length} ventas');
    } catch (e) {
      _establecerError('Error cargando ventas: $e');
      _ventas = [];
    } finally {
      _establecerCarga(false);
    }
  }

  Future<void> cargarEstadisticasPeriodoActual() async {
    try {
      final estadisticas =
          await _ayudanteDB.obtenerEstadisticasVentasPorPeriodo(
        fechaInicio: _fechaInicioFiltro,
        fechaFin: _fechaFinFiltro,
      );

      _estadisticasPeriodoActual = estadisticas;

      final estadisticasPago = await _ayudanteDB.obtenerVentasPorMetodoPago(
        fechaInicio: _fechaInicioFiltro,
        fechaFin: _fechaFinFiltro,
      );

      _estadisticasMetodosPago = estadisticasPago;
    } catch (e) {
      print('Error cargando estadísticas: $e');
      _estadisticasPeriodoActual = {};
      _estadisticasMetodosPago = {};
    }
  }

  Future<void> actualizar() async {
    await cargarVentas(forzarActualizacion: true);
    await cargarEstadisticasPeriodoActual();
  }

  Future<void> establecerFiltroFecha(DateTime? inicio, DateTime? fin) async {
    if (_fechaInicioFiltro == inicio && _fechaFinFiltro == fin) return;

    _fechaInicioFiltro = inicio;
    _fechaFinFiltro = fin;
    _limpiarCache();
    notifyListeners();

    await cargarVentas();
    await cargarEstadisticasPeriodoActual();
  }

  Future<void> establecerFiltroMetodoPago(MetodoPago? metodo) async {
    if (_metodoPagoFiltro == metodo) return;

    _metodoPagoFiltro = metodo;
    _limpiarCache();
    notifyListeners();

    await cargarVentas();
    await cargarEstadisticasPeriodoActual();
  }

  Future<void> establecerConsultaBusqueda(String consulta) async {
    if (_consultaBusqueda == consulta) return;

    _consultaBusqueda = consulta.trim();
    notifyListeners();

    if (_consultaBusqueda.isEmpty) {
      await cargarVentas();
    } else {
      await _realizarBusqueda();
    }
  }

  Future<void> limpiarFiltros() async {
    _filtroActual = 'todos';

    _fechaInicioFiltro = null;
    _fechaFinFiltro = null;
    _metodoPagoFiltro = null;
    _consultaBusqueda = '';
    _limpiarCache();
    notifyListeners();

    await cargarVentas();
    await cargarEstadisticasPeriodoActual();
  }

  Future<void> establecerFiltroRapido(String tipoFiltro) async {
    _filtroActual = tipoFiltro;
    final ahora = DateTime.now();
    DateTime? inicio;
    DateTime? fin;

    switch (tipoFiltro) {
      case 'hoy':
        inicio = DateTime(ahora.year, ahora.month, ahora.day);
        fin = DateTime(ahora.year, ahora.month, ahora.day, 23, 59, 59);
        break;
      case 'semana':
        inicio = ahora.subtract(Duration(days: ahora.weekday - 1));
        fin = ahora;
        break;
      case 'mes':
        inicio = DateTime(ahora.year, ahora.month, 1);
        fin = ahora;
        break;
      case 'año':
        inicio = DateTime(ahora.year, 1, 1);
        fin = ahora;
        break;
      default:
        inicio = null;
        fin = null;
        _filtroActual = 'todos';
    }

    await establecerFiltroFecha(inicio, fin);
  }

  Future<void> _realizarBusqueda() async {
    if (_consultaBusqueda.isEmpty) return;

    try {
      final claveCacheBase = _consultaBusqueda.toLowerCase();

      if (_cacheBusqueda.containsKey(claveCacheBase)) {
        _ventas = _cacheBusqueda[claveCacheBase]!;
        notifyListeners();
        return;
      }

      _establecerCarga(true);

      final resultadosBusqueda =
          await _ayudanteDB.buscarVentas(_consultaBusqueda);
      final ventasEncontradas =
          resultadosBusqueda.map((mapa) => Venta.desdeMapa(mapa)).toList();

      _ventas = _aplicarFiltrosAdicionales(ventasEncontradas);

      _cacheBusqueda[claveCacheBase] = _ventas;
    } catch (e) {
      _establecerError('Error en búsqueda: $e');
    } finally {
      _establecerCarga(false);
    }
  }

  void _aplicarFiltroBusqueda() {
    if (_consultaBusqueda.isEmpty) return;

    final consulta = _consultaBusqueda.toLowerCase();
    _ventas = _ventas.where((venta) {
      return venta.numeroVenta.toLowerCase().contains(consulta) ||
          (venta.cliente?.toLowerCase().contains(consulta) ?? false) ||
          venta.vendedor.toLowerCase().contains(consulta);
    }).toList();
  }

  List<Venta> _aplicarFiltrosAdicionales(List<Venta> ventas) {
    var filtradas = ventas;

    if (_fechaInicioFiltro != null) {
      filtradas = filtradas
          .where((venta) => venta.fechaVenta
              .isAfter(_fechaInicioFiltro!.subtract(const Duration(days: 1))))
          .toList();
    }

    if (_fechaFinFiltro != null) {
      filtradas = filtradas
          .where((venta) => venta.fechaVenta
              .isBefore(_fechaFinFiltro!.add(const Duration(days: 1))))
          .toList();
    }

    if (_metodoPagoFiltro != null) {
      filtradas = filtradas
          .where((venta) => venta.metodoPago == _metodoPagoFiltro)
          .toList();
    }

    return filtradas;
  }

  Future<Map<String, dynamic>?> obtenerDetallesVenta(int ventaId) async {
    try {
      return await _ayudanteDB.obtenerVentaConDetalles(ventaId);
    } catch (e) {
      _establecerError('Error obteniendo detalles de venta: $e');
      return null;
    }
  }

  Future<bool> anularVenta(int ventaId, String razon) async {
    _establecerCarga(true);
    _limpiarError();

    try {
      final exitoso = await _ayudanteDB.anularVenta(ventaId);

      if (exitoso) {
        final indice = _ventas.indexWhere((venta) => venta.id == ventaId);
        if (indice != -1) {
          _ventas[indice] = _ventas[indice].copiarCon(estaActivo: false);
        }

        await cargarEstadisticasPeriodoActual();
        notifyListeners();
        return true;
      }

      return false;
    } catch (e) {
      _establecerError('Error anulando venta: $e');
      return false;
    } finally {
      _establecerCarga(false);
    }
  }

  Future<bool> marcarReciboComoEnviado(int ventaId) async {
    try {
      final exitoso =
          await _ayudanteDB.actualizarEstadoEnvioRecibo(ventaId, true);

      if (exitoso) {
        final indice = _ventas.indexWhere((venta) => venta.id == ventaId);
        if (indice != -1) {
          _ventas[indice] = _ventas[indice].copiarCon(reciboEnviado: true);
          notifyListeners();
        }
      }

      return exitoso;
    } catch (e) {
      print('Error marcando recibo como enviado: $e');
      return false;
    }
  }

  Future<ResultadoExportacion> exportarACSV({
    DateTime? inicioPersonalizado,
    DateTime? finPersonalizado,
    String? rutaPersonalizada,
  }) async {
    try {
      final inicio = inicioPersonalizado ?? _fechaInicioFiltro;
      final fin = finPersonalizado ?? _fechaFinFiltro;

      if (inicio != null && fin != null) {
        return await _servicioExportacion.exportarVentasPorRangoFechas(
          fechaInicio: inicio,
          fechaFin: fin,
          rutaPersonalizada: rutaPersonalizada,
          formato: FormatoExportacion.csv,
        );
      } else {
        return await _servicioExportacion.exportarVentasMensualesACSV(
          rutaPersonalizada: rutaPersonalizada,
        );
      }
    } catch (e) {
      return ResultadoExportacion.error('Error exportando a CSV: $e');
    }
  }

  Future<ResultadoEmail> enviarReportePorEmail({
    required String email,
    DateTime? mes,
    String? asuntoPersonalizado,
    String? mensajePersonalizado,
  }) async {
    try {
      return await _servicioExportacion.enviarReporteVentasPorEmail(
        emailDestinatario: email,
        mes: mes,
        asuntoPersonalizado: asuntoPersonalizado,
        mensajePersonalizado: mensajePersonalizado,
      );
    } catch (e) {
      return ResultadoEmail.error('Error enviando reporte: $e');
    }
  }

  Future<EstadisticasExportacion> obtenerEstadisticasExportacion() async {
    try {
      return await _servicioExportacion.obtenerEstadisticasExportacion();
    } catch (e) {
      print('Error obteniendo estadísticas de exportación: $e');
      return const EstadisticasExportacion(
        ventasMesActual: 0,
        ventasMesAnterior: 0,
        totalMesActual: 0.0,
        totalMesAnterior: 0.0,
      );
    }
  }

  Future<List<Map<String, dynamic>>> obtenerProductosMasVendidos(
      {int limite = 10}) async {
    try {
      return await _ayudanteDB.obtenerProductosMasVendidos(
        fechaInicio: _fechaInicioFiltro,
        fechaFin: _fechaFinFiltro,
        limite: limite,
      );
    } catch (e) {
      print('Error obteniendo productos más vendidos: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> obtenerReporteVentasPorFecha() async {
    try {
      final inicio = _fechaInicioFiltro ??
          DateTime.now().subtract(const Duration(days: 30));
      final fin = _fechaFinFiltro ?? DateTime.now();

      return await _ayudanteDB.obtenerReporteVentasPorFecha(
        fechaInicio: inicio,
        fechaFin: fin,
      );
    } catch (e) {
      print('Error obteniendo reporte por fecha: $e');
      return [];
    }
  }

  void _establecerCarga(bool cargando) {
    _estaCargando = cargando;
    notifyListeners();
  }

  void _establecerError(String error) {
    _error = error;
    print('ProveedorHistorialVentas Error: $error');
    notifyListeners();
  }

  void _limpiarError() {
    _error = null;
  }

  void _limpiarCache() {
    _cacheBusqueda.clear();
    _ultimaActualizacion = null;
  }

  bool _puedeUsarDatosEnCache() {
    if (_ultimaActualizacion == null) return false;

    final ahora = DateTime.now();
    final tiempoDesdeActualizacion = ahora.difference(_ultimaActualizacion!);

    return tiempoDesdeActualizacion.inMinutes < 5;
  }

  Future<List<Venta>> obtenerVentasPorRangoFechas(
      DateTime inicio, DateTime fin) async {
    try {
      final ventas = await _ayudanteDB.obtenerVentas(
        fechaInicio: inicio,
        fechaFin: fin,
        activo: true,
      );

      return ventas.map((mapa) => Venta.desdeMapa(mapa)).toList();
    } catch (e) {
      print('Error obteniendo ventas por rango: $e');
      return [];
    }
  }

  Future<List<Venta>> obtenerVentasPendientesRecibo() async {
    try {
      final ventasPendientes =
          await _ayudanteDB.obtenerVentasPendientesRecibo();
      return ventasPendientes.map((mapa) => Venta.desdeMapa(mapa)).toList();
    } catch (e) {
      print('Error obteniendo ventas pendientes: $e');
      return [];
    }
  }

  Map<String, dynamic> obtenerResumenFinanciero() {
    if (_ventas.isEmpty) {
      return {
        'totalVentas': 0,
        'montoTotal': 0.0,
        'ventaPromedio': 0.0,
        'mejorDia': null,
        'mejorVenta': null,
      };
    }

    final montoTotal = _ventas.fold(0.0, (suma, venta) => suma + venta.total);
    final ventaPromedio = montoTotal / _ventas.length;

    final ventasPorDia = <String, double>{};
    for (final venta in _ventas) {
      final claveDia =
          '${venta.fechaVenta.year}-${venta.fechaVenta.month}-${venta.fechaVenta.day}';
      ventasPorDia[claveDia] = (ventasPorDia[claveDia] ?? 0.0) + venta.total;
    }

    String? mejorDia;
    double montoMejorDia = 0.0;
    ventasPorDia.forEach((dia, monto) {
      if (monto > montoMejorDia) {
        montoMejorDia = monto;
        mejorDia = dia;
      }
    });

    final mejorVenta = _ventas.reduce((a, b) => a.total > b.total ? a : b);

    return {
      'totalVentas': _ventas.length,
      'montoTotal': montoTotal,
      'ventaPromedio': ventaPromedio,
      'mejorDia': mejorDia,
      'montoMejorDia': montoMejorDia,
      'mejorVenta': mejorVenta,
      'montoMejorVenta': mejorVenta.total,
    };
  }

  @override
  void dispose() {
    _limpiarCache();
    super.dispose();
  }
}
