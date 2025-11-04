// lib/features/sales/providers/proveedor_venta_rapida.dart
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/item_venta.dart';
import '../models/metodo_pago.dart';
import '../models/venta.dart';
import '../services/servicio_ventas.dart';
import '../../products/models/producto.dart';
import '../../products/models/lote.dart';

class ProveedorVentaRapida extends ChangeNotifier {
  final ServicioVentas _servicioVentas = ServicioVentas();

  int _pasoActual = 0;
  bool _estaCargando = false;
  String? _error;

  final Map<String, ItemVenta> _elementosSeleccionados = {};
  List<Producto> _productosDisponibles = [];
  String _consultaBusquedaProducto = '';
  bool _estaCargandoProductos = false;

  MetodoPago? _metodoPagoSeleccionado;
  File? _comprobantePago;

  String? _nombreCliente;
  String? _nombreVendedor;
  double _descuentoGlobal = 0.0;
  double _tasaImpuesto = 0.0;

  Venta? _ventaCompletada;
  List<String> _advertencias = [];

  int get pasoActual => _pasoActual;
  bool get estaCargando => _estaCargando;
  String? get error => _error;
  List<ItemVenta> get elementosSeleccionados =>
      _elementosSeleccionados.values.toList();
  List<Producto> get productosDisponibles => _productosDisponibles;
  String get consultaBusquedaProducto => _consultaBusquedaProducto;
  bool get estaCargandoProductos => _estaCargandoProductos;

  MetodoPago? get metodoPagoSeleccionado => _metodoPagoSeleccionado;
  File? get comprobantePago => _comprobantePago;
  String? get nombreCliente => _nombreCliente;
  String? get nombreVendedor => _nombreVendedor;
  double get descuentoGlobal => _descuentoGlobal;
  double get tasaImpuesto => _tasaImpuesto;

  Venta? get ventaCompletada => _ventaCompletada;
  List<String> get advertencias => _advertencias;

  bool get tieneElementos => _elementosSeleccionados.isNotEmpty;
  int get conteoElementos => _elementosSeleccionados.length;
  double get subtotal => _elementosSeleccionados.values
      .fold(0.0, (suma, elemento) => suma + elemento.subtotal);
  double get montoDescuento => _descuentoGlobal;
  double get montoImpuesto =>
      (subtotal - montoDescuento) * (_tasaImpuesto / 100);
  double get total => subtotal - montoDescuento + montoImpuesto;

  bool get puedeProcederAPago => tieneElementos && subtotal > 0;
  bool get puedeProcederAConfirmacion {
    if (_metodoPagoSeleccionado == null) return false;
    if (_metodoPagoSeleccionado!.requiereComprobante &&
        _comprobantePago == null) return false;
    return true;
  }

  bool get puedeCompletarVenta => puedeProcederAConfirmacion;

  void irAPaso(int paso) {
    if (paso >= 0 && paso <= 2) {
      _pasoActual = paso;
      _limpiarError();
      notifyListeners();
    }
  }

  void siguientePaso() {
    if (_pasoActual < 2) {
      _pasoActual++;
      _limpiarError();
      notifyListeners();
    }
  }

  void pasoAnterior() {
    if (_pasoActual > 0) {
      _pasoActual--;
      _limpiarError();
      notifyListeners();
    }
  }

  Future<void> inicializarProductos() async {
    if (_estaCargandoProductos) return;

    _estaCargandoProductos = true;
    _limpiarError();
    notifyListeners();

    try {
      await cargarProductosDisponibles();
    } catch (e) {
      _establecerError('Error cargando productos: $e');
    } finally {
      _estaCargandoProductos = false;
      notifyListeners();
    }
  }

  Future<void> cargarProductosDisponibles() async {
    try {
      _productosDisponibles = await _servicioVentas.obtenerProductosDisponibles(
        consultaBusqueda: _consultaBusquedaProducto.isEmpty
            ? null
            : _consultaBusquedaProducto,
      );
    } catch (e) {
      _establecerError('Error obteniendo productos: $e');
      _productosDisponibles = [];
    }
  }

  Future<void> buscarProductos(String consulta) async {
    if (_consultaBusquedaProducto == consulta) return;

    _consultaBusquedaProducto = consulta;
    _estaCargandoProductos = true;
    notifyListeners();

    try {
      await cargarProductosDisponibles();
    } catch (e) {
      _establecerError('Error buscando productos: $e');
    } finally {
      _estaCargandoProductos = false;
      notifyListeners();
    }
  }

  Future<void> agregarProductoAlCarrito(Producto producto,
      {double? cantidad, Lote? lote}) async {
    try {
      final cantidadFinal = cantidad ?? 1.0;

      Lote? loteFinal = lote;
      if (loteFinal == null && producto.id != null) {
        loteFinal = await _servicioVentas.seleccionarMejorLoteParaProducto(
            producto.id!, cantidadFinal);
      }

      final claveElemento = _generarClaveElemento(producto.id!, loteFinal?.id);

      if (_elementosSeleccionados.containsKey(claveElemento)) {
        final elementoExistente = _elementosSeleccionados[claveElemento]!;
        final nuevaCantidad = elementoExistente.cantidad + cantidadFinal;
        await actualizarCantidadElemento(claveElemento, nuevaCantidad);
        return;
      }

      final elementoVenta = ItemVenta(
        producto: producto,
        lote: loteFinal,
        cantidad: cantidadFinal,
        precioUnitario: producto.precioVenta,
      );

      if (!elementoVenta.tieneSuficienteStock) {
        _establecerError('Stock insuficiente para ${producto.nombre}. '
            'Disponible: ${loteFinal?.cantidadActual ?? producto.stockActual}, '
            'Solicitado: $cantidadFinal');
        return;
      }

      _elementosSeleccionados[claveElemento] = elementoVenta;
      _limpiarError();
      notifyListeners();
    } catch (e) {
      _establecerError('Error agregando producto: $e');
    }
  }

  Future<void> actualizarCantidadElemento(
      String claveElemento, double nuevaCantidad) async {
    if (!_elementosSeleccionados.containsKey(claveElemento)) return;

    try {
      if (nuevaCantidad <= 0) {
        removerElementoDelCarrito(claveElemento);
        return;
      }

      final elementoExistente = _elementosSeleccionados[claveElemento]!;
      final elementoActualizado =
          elementoExistente.copiarCon(cantidad: nuevaCantidad);

      if (!elementoActualizado.tieneSuficienteStock) {
        _establecerError(
            'Stock insuficiente para ${elementoActualizado.producto.nombre}. '
            'Disponible: ${elementoActualizado.lote?.cantidadActual ?? elementoActualizado.producto.stockActual}, '
            'Solicitado: $nuevaCantidad');
        return;
      }

      _elementosSeleccionados[claveElemento] = elementoActualizado;
      _limpiarError();
      notifyListeners();
    } catch (e) {
      _establecerError('Error actualizando cantidad: $e');
    }
  }

  void removerElementoDelCarrito(String claveElemento) {
    _elementosSeleccionados.remove(claveElemento);
    _limpiarError();
    notifyListeners();
  }

  void limpiarCarrito() {
    _elementosSeleccionados.clear();
    _limpiarError();
    notifyListeners();
  }

  void establecerMetodoPago(MetodoPago metodo) {
    _metodoPagoSeleccionado = metodo;

    if (!metodo.requiereComprobante) {
      _comprobantePago = null;
    }

    _limpiarError();
    notifyListeners();
  }

  void establecerComprobantePago(File? archivo) {
    _comprobantePago = archivo;
    _limpiarError();
    notifyListeners();
  }

  void establecerNombreCliente(String? nombre) {
    _nombreCliente = nombre?.trim().isEmpty == true ? null : nombre?.trim();
    notifyListeners();
  }

  void establecerNombreVendedor(String? nombre) {
    _nombreVendedor = nombre?.trim().isEmpty == true ? null : nombre?.trim();
    notifyListeners();
  }

  void establecerDescuentoGlobal(double descuento) {
    _descuentoGlobal = descuento.clamp(0.0, subtotal);
    notifyListeners();
  }

  void establecerTasaImpuesto(double tasa) {
    _tasaImpuesto = tasa.clamp(0.0, 100.0);
    notifyListeners();
  }

  Future<bool> completarVenta() async {
    if (!puedeCompletarVenta) {
      _establecerError(
          'No se puede completar la venta. Verifica todos los campos.');
      return false;
    }

    _estaCargando = true;
    _limpiarError();
    notifyListeners();

    try {
      final resultado = await _servicioVentas.procesarVenta(
        elementos: elementosSeleccionados,
        metodoPago: _metodoPagoSeleccionado!,
        cliente: _nombreCliente,
        vendedor: _nombreVendedor,
        descuentoGlobal: _descuentoGlobal,
        tasaImpuesto: _tasaImpuesto,
        comprobantePago: _comprobantePago,
      );

      if (resultado.estaExitoso) {
        _ventaCompletada = resultado.venta;
        _advertencias = resultado.advertencias;
        _limpiarDatosVenta();
        return true;
      } else {
        _establecerError(
            resultado.error ?? 'Error desconocido procesando la venta');
        return false;
      }
    } catch (e) {
      _establecerError('Error completando venta: $e');
      return false;
    } finally {
      _estaCargando = false;
      notifyListeners();
    }
  }

  String _generarClaveElemento(int productoId, int? loteId) {
    return '${productoId}_${loteId ?? 'sin_lote'}';
  }

  String? encontrarClaveElemento(int productoId, int? loteId) {
    final clave = _generarClaveElemento(productoId, loteId);
    return _elementosSeleccionados.containsKey(clave) ? clave : null;
  }

  ItemVenta? obtenerElemento(String claveElemento) {
    return _elementosSeleccionados[claveElemento];
  }

  bool puedeProcederAPaso(int paso) {
    switch (paso) {
      case 0:
        return true;
      case 1:
        return puedeProcederAPago;
      case 2:
        return puedeProcederAConfirmacion;
      default:
        return false;
    }
  }

  Map<String, dynamic> obtenerResumenVenta() {
    return {
      'conteoElementos': conteoElementos,
      'subtotal': subtotal,
      'descuento': montoDescuento,
      'impuestos': montoImpuesto,
      'total': total,
      'metodoPago': _metodoPagoSeleccionado?.nombreMostrar,
      'cliente': _nombreCliente,
      'vendedor': _nombreVendedor,
      'tieneComprobantePago': _comprobantePago != null,
    };
  }

  void _establecerError(String error) {
    _error = error;
    print('ProveedorVentaRapida Error: $error');
  }

  void _limpiarError() {
    _error = null;
  }

  void limpiarError() {
    _limpiarError();
    notifyListeners();
  }

  void reiniciarVenta() {
    _pasoActual = 0;
    _limpiarDatosVenta();
    _limpiarError();
    notifyListeners();
  }

  void _limpiarDatosVenta() {
    _elementosSeleccionados.clear();
    _metodoPagoSeleccionado = null;
    _comprobantePago = null;
    _nombreCliente = null;
    _nombreVendedor = null;
    _descuentoGlobal = 0.0;
    _tasaImpuesto = 0.0;
    _ventaCompletada = null;
    _advertencias.clear();
  }

  void iniciarNuevaVenta() {
    reiniciarVenta();
    inicializarProductos();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
