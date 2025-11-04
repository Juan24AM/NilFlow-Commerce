// lib/features/inventory/providers/proveedor_inventario.dart
import 'package:flutter/material.dart';
import '../models/movimiento_inventario.dart';
import '../../products/models/producto.dart';
import '../../products/models/lote.dart';
import '../../products/models/extensiones_lote.dart';
import '../../products/models/extensiones_producto.dart';
import '../../../core/database/ayudante_base_datos.dart';

class ProveedorInventario extends ChangeNotifier {
  final AyudanteBaseDatos _ayudanteDb = AyudanteBaseDatos();

  List<Producto> _productos = [];
  List<Lote> _lotes = [];
  List<Lote> get todosLosLotes => _lotes;
  List<MovimientoInventario> _movimientos = [];
  bool _estaCargando = false;
  String? _error;
  bool _estaInicializado = false;

  String _filtroActual = 'todos';
  String _consultaBusqueda = '';

  List<Producto>? _productosFiltradosEnCache;
  List<Lote>? _lotesFiltradosEnCache;
  Map<String, dynamic>? _estadisticasEnCache;
  String? _ultimaClaveFiltro;

  List<Producto> get productos => _productos;
  List<Lote> get lotes => _lotes;
  List<MovimientoInventario> get movimientos => _movimientos;
  bool get estaCargando => _estaCargando;
  String? get error => _error;
  bool get estaInicializado => _estaInicializado;
  String get filtroActual => _filtroActual;
  String get consultaBusqueda => _consultaBusqueda;

  List<Producto> get productosStockBajo =>
      _productos.where((p) => p.tieneStockBajo).toList();

  List<Lote> get lotesVencidos =>
      _lotes.where((l) => l.estaVencido && l.cantidadActual > 0).toList();

  List<Lote> get lotesProximosVencer =>
      _lotes.where((l) => l.proximoAVencer && l.cantidadActual > 0).toList();

  Future<void> inicializarSiEsNecesario() async {
    if (!_estaInicializado) {
      await cargarDatosInventario();
      _estaInicializado = true;
    }
  }

  Future<void> cargarDatosInventario() async {
    if (_estaCargando) return;

    _estaCargando = true;
    _error = null;
    notifyListeners();

    try {
      await _asegurarDatosPrueba();

      await Future.wait([
        _cargarProductosInterno(),
        _cargarLotesInterno(),
      ]);

      _cargarMovimientosInterno();

      _limpiarCache();
      print(
          'Inventario cargado: ${_productos.length} productos, ${_lotes.length} lotes');
    } catch (e) {
      _error = 'Error al cargar inventario: $e';
      print('Error en cargarDatosInventario: $e');
    } finally {
      _estaCargando = false;
      notifyListeners();
    }
  }

  Future<void> _asegurarDatosPrueba() async {
    try {
      final db = await _ayudanteDb.baseDatos;

      final productosExistentes = await db.query('productos', limit: 1);
      if (productosExistentes.isNotEmpty) return;

      print('Creando datos de prueba para inventario...');

      final categoriaId = await db.insert('categorias', {
        'nombre': 'Alimentos',
        'descripcion': 'Productos alimenticios',
        'fecha_creacion': DateTime.now().toIso8601String(),
        'activo': 1,
      });

      final productos = [
        {
          'nombre': 'Arroz Premium',
          'descripcion': 'Arroz blanco de alta calidad',
          'categoria_id': categoriaId,
          'codigo_interno': 'PROD-000001',
          'codigo_barras': '7701234567890',
          'precio_costo': 2500.0,
          'precio_venta': 3500.0,
          'stock_minimo': 10,
          'unidad_medida': 'kilogramo',
          'activo': 1,
          'fecha_creacion': DateTime.now().toIso8601String(),
        },
        {
          'nombre': 'Aceite de Cocina',
          'descripcion': 'Aceite vegetal 1L',
          'categoria_id': categoriaId,
          'codigo_interno': 'PROD-000002',
          'codigo_barras': '7701234567891',
          'precio_costo': 4000.0,
          'precio_venta': 5500.0,
          'stock_minimo': 5,
          'unidad_medida': 'litro',
          'activo': 1,
          'fecha_creacion': DateTime.now().toIso8601String(),
        },
        {
          'nombre': 'Leche Entera',
          'descripcion': 'Leche fresca 1L',
          'categoria_id': categoriaId,
          'codigo_interno': 'PROD-000003',
          'codigo_barras': '7701234567892',
          'precio_costo': 2000.0,
          'precio_venta': 2800.0,
          'stock_minimo': 15,
          'unidad_medida': 'litro',
          'activo': 1,
          'fecha_creacion': DateTime.now().toIso8601String(),
        },
      ];

      for (int i = 0; i < productos.length; i++) {
        final productoId = await db.insert('productos', productos[i]);

        final lotes = [
          {
            'producto_id': productoId,
            'numero_lote': 'LOTE${(i + 1).toString().padLeft(3, '0')}',
            'codigo_lote_interno':
                'PROD-${(productoId).toString().padLeft(6, '0')}-L001',
            'fecha_vencimiento': i == 2
                ? DateTime.now().add(const Duration(days: 3)).toIso8601String()
                : DateTime.now()
                    .add(Duration(days: 365 + (i * 30)))
                    .toIso8601String(),
            'fecha_ingreso': DateTime.now()
                .subtract(Duration(days: i * 5))
                .toIso8601String(),
            'cantidad_inicial': [50, 25, 48][i],
            'cantidad_actual': [41, 3, 42][i],
            'precio_costo': productos[i]['precio_costo'],
            'activo': 1,
            'observaciones': 'Lote de prueba número ${i + 1}',
          }
        ];

        for (final lote in lotes) {
          await db.insert('lotes', lote);
        }
      }

      print('Datos de prueba creados para inventario');
    } catch (e) {
      print('Error creando datos de prueba: $e');
    }
  }

  Future<void> _cargarProductosInterno() async {
    try {
      final db = await _ayudanteDb.baseDatos;

      final resultado = await db.rawQuery('''
        SELECT 
          p.*,
          c.nombre as categoria_nombre,
          COALESCE(SUM(l.cantidad_actual), 0) as stock_actual
        FROM productos p
        LEFT JOIN categorias c ON p.categoria_id = c.id
        LEFT JOIN lotes l ON p.id = l.producto_id AND l.activo = 1
        WHERE p.activo = 1
        GROUP BY p.id, p.nombre, c.nombre
        ORDER BY p.nombre
      ''');

      _productos = resultado.map((mapa) => Producto.desdeMapa(mapa)).toList();
    } catch (e) {
      print('Error cargando productos: $e');
      _productos = [];
      rethrow;
    }
  }

  Future<void> _cargarLotesInterno() async {
    try {
      final db = await _ayudanteDb.baseDatos;

      final resultado = await db.rawQuery('''
        SELECT 
          l.*,
          p.nombre as producto_nombre,
          p.precio_venta
        FROM lotes l
        INNER JOIN productos p ON l.producto_id = p.id
        WHERE l.activo = 1 AND p.activo = 1
        ORDER BY 
          CASE 
            WHEN l.fecha_vencimiento IS NULL THEN 1 
            ELSE 0 
          END,
          l.fecha_vencimiento ASC,
          p.nombre ASC
      ''');

      _lotes = resultado.map((mapa) => Lote.desdeMapa(mapa)).toList();
    } catch (e) {
      print('Error cargando lotes: $e');
      _lotes = [];
      rethrow;
    }
  }

  Future<void> _cargarMovimientosInterno({int limite = 50}) async {
    try {
      final db = await _ayudanteDb.baseDatos;

      final tablas = await db.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='movimientos_inventario'");

      if (tablas.isEmpty) {
        _movimientos = [];
        return;
      }

      final resultado = await db.rawQuery('''
        SELECT 
          m.*,
          p.nombre as producto_nombre,
          l.numero_lote,
          l.codigo_lote_interno
        FROM movimientos_inventario m
        LEFT JOIN productos p ON m.producto_id = p.id
        LEFT JOIN lotes l ON m.lote_id = l.id
        ORDER BY m.fecha_movimiento DESC
        LIMIT ?
      ''', [limite]);

      _movimientos = resultado
          .map((mapa) => MovimientoInventario.desdeMapa(mapa))
          .toList();
    } catch (e) {
      print('Error cargando movimientos: $e');
      _movimientos = [];
    }
  }

  void establecerFiltroActual(String filtro) {
    if (_filtroActual != filtro) {
      _filtroActual = filtro;
      _limpiarCache();
      notifyListeners();
    }
  }

  void establecerConsultaBusqueda(String consulta) {
    if (_consultaBusqueda != consulta) {
      _consultaBusqueda = consulta;
      _limpiarCache();
      notifyListeners();
    }
  }

  List<Producto> obtenerProductosFiltrados() {
    final claveFiltro = '$_filtroActual-$_consultaBusqueda-productos';

    if (_productosFiltradosEnCache != null &&
        _ultimaClaveFiltro == claveFiltro) {
      return _productosFiltradosEnCache!;
    }

    List<Producto> filtrados = List.from(_productos);

    if (_consultaBusqueda.isNotEmpty) {
      final consulta = _consultaBusqueda.toLowerCase();
      filtrados = filtrados.where((producto) {
        return producto.nombre.toLowerCase().contains(consulta) ||
            (producto.descripcion?.toLowerCase().contains(consulta) ?? false) ||
            (producto.codigoBarras?.contains(consulta) ?? false) ||
            producto.codigoParaMostrar.toLowerCase().contains(consulta);
      }).toList();
    }

    switch (_filtroActual) {
      case 'stock_bajo':
        filtrados = filtrados.where((p) => p.tieneStockBajo).toList();
        break;
      case 'sin_stock':
        filtrados = filtrados.where((p) => p.sinStock).toList();
        break;
      default:
        break;
    }

    _productosFiltradosEnCache = filtrados;
    _ultimaClaveFiltro = claveFiltro;
    return filtrados;
  }

  List<Lote> obtenerLotesFiltrados() {
    final claveFiltro = '$_filtroActual-$_consultaBusqueda-lotes';

    if (_lotesFiltradosEnCache != null && _ultimaClaveFiltro == claveFiltro) {
      return _lotesFiltradosEnCache!;
    }

    List<Lote> filtrados = List.from(_lotes);

    if (_consultaBusqueda.isNotEmpty) {
      final consulta = _consultaBusqueda.toLowerCase();
      filtrados = filtrados.where((lote) {
        return (lote.nombreProducto?.toLowerCase().contains(consulta) ??
                false) ||
            (lote.numeroLote?.toLowerCase().contains(consulta) ?? false) ||
            (lote.codigoLoteInterno?.toLowerCase().contains(consulta) ?? false);
      }).toList();
    }

    switch (_filtroActual) {
      case 'vencidos':
        filtrados = filtrados
            .where((l) => l.estaVencido && l.cantidadActual > 0)
            .toList();
        break;
      case 'por_vencer':
        filtrados = filtrados
            .where((l) => l.proximoAVencer && l.cantidadActual > 0)
            .toList();
        break;
      default:
        break;
    }

    _lotesFiltradosEnCache = filtrados;
    _ultimaClaveFiltro = claveFiltro;
    return filtrados;
  }

  List<Lote> obtenerLotesParaProducto(int idProducto) {
    return _lotes.where((lote) => lote.idProducto == idProducto).toList()
      ..sort((a, b) {
        if (a.fechaVencimiento == null && b.fechaVencimiento == null) return 0;
        if (a.fechaVencimiento == null) return 1;
        if (b.fechaVencimiento == null) return -1;
        return a.fechaVencimiento!.compareTo(b.fechaVencimiento!);
      });
  }

  Map<String, dynamic> obtenerEstadisticasInventario() {
    if (_estadisticasEnCache != null) {
      return _estadisticasEnCache!;
    }

    _estadisticasEnCache = {
      'totalProductos': _productos.length,
      'productosStockBajo': productosStockBajo.length,
      'productosStock':
          _productos.where((p) => (p.stockActual ?? 0) > 0).length,
      'productosSinStock':
          _productos.where((p) => (p.stockActual ?? 0) <= 0).length,
      'totalLotes': _lotes.where((l) => l.cantidadActual > 0).length,
      'lotesVencidos': lotesVencidos.length,
      'lotesProximosVencer': lotesProximosVencer.length,
      'valorTotalInventario': _calcularValorTotalInventario(),
    };

    return _estadisticasEnCache!;
  }

  double _calcularValorTotalInventario() {
    double total = 0.0;

    for (final lote in _lotes) {
      if (lote.cantidadActual > 0) {
        final precioUnitario = lote.precioCosto ??
            _productos
                .firstWhere(
                  (p) => p.id == lote.idProducto,
                  orElse: () => Producto(nombre: '', precioVenta: 0),
                )
                .precioVenta;

        total += (precioUnitario * lote.cantidadActual);
      }
    }

    return total;
  }

  Future<bool> ajustarStockLote({
    required int idLote,
    required int nuevaCantidad,
    required String motivo,
    String? observaciones,
  }) async {
    try {
      final db = await _ayudanteDb.baseDatos;

      final resultadoLote = await db.query(
        'lotes',
        where: 'id = ? AND activo = 1',
        whereArgs: [idLote],
      );

      if (resultadoLote.isEmpty) {
        _error = 'Lote no encontrado';
        notifyListeners();
        return false;
      }

      final loteActual = Lote.desdeMapa(resultadoLote.first);
      final cantidadAnterior = loteActual.cantidadActual;
      final diferencia = nuevaCantidad - cantidadAnterior;

      await db.transaction((txn) async {
        await txn.update(
          'lotes',
          {'cantidad_actual': nuevaCantidad},
          where: 'id = ?',
          whereArgs: [idLote],
        );

        final movimiento = MovimientoInventario.crear(
          idProducto: loteActual.idProducto,
          idLote: idLote,
          tipoMovimiento:
              diferencia >= 0 ? TipoMovimiento.ajuste : TipoMovimiento.ajuste,
          cantidad: diferencia.abs(),
          motivo: motivo,
          observaciones: observaciones,
        );

        try {
          await txn.insert('movimientos_inventario', movimiento.aMapa());
        } catch (e) {
          print('Warning: No se pudo crear movimiento: $e');
        }
      });

      await _refrescarDatos();
      return true;
    } catch (e) {
      _error = 'Error al ajustar stock: $e';
      print('Error en ajustarStockLote: $e');
      notifyListeners();
      return false;
    }
  }

  Future<bool> marcarLoteComoVencido(int idLote, String motivo) async {
    try {
      final db = await _ayudanteDb.baseDatos;

      final resultadoLote = await db.query(
        'lotes',
        where: 'id = ? AND activo = 1',
        whereArgs: [idLote],
      );

      if (resultadoLote.isEmpty) {
        _error = 'Lote no encontrado';
        notifyListeners();
        return false;
      }

      final lote = Lote.desdeMapa(resultadoLote.first);

      await db.transaction((txn) async {
        await txn.update(
          'lotes',
          {'cantidad_actual': 0},
          where: 'id = ?',
          whereArgs: [idLote],
        );

        final movimiento = MovimientoInventario.crear(
          idProducto: lote.idProducto,
          idLote: idLote,
          tipoMovimiento: TipoMovimiento.vencimiento,
          cantidad: lote.cantidadActual,
          motivo: motivo,
          observaciones: 'Producto retirado por vencimiento',
        );

        try {
          await txn.insert('movimientos_inventario', movimiento.aMapa());
        } catch (e) {
          print('Warning: No se pudo crear movimiento: $e');
        }
      });

      await _refrescarDatos();
      return true;
    } catch (e) {
      _error = 'Error al marcar como vencido: $e';
      print('Error en marcarLoteComoVencido: $e');
      notifyListeners();
      return false;
    }
  }

  Future<void> _refrescarDatos() async {
    await Future.wait([
      _cargarProductosInterno(),
      _cargarLotesInterno(),
    ]);

    _cargarMovimientosInterno();
    _limpiarCache();
    notifyListeners();
  }

  void _limpiarCache() {
    _productosFiltradosEnCache = null;
    _lotesFiltradosEnCache = null;
    _estadisticasEnCache = null;
    _ultimaClaveFiltro = null;
  }

  Future<void> refrescar() async {
    await cargarDatosInventario();
  }

  void limpiarError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _limpiarCache();
    super.dispose();
  }
}
