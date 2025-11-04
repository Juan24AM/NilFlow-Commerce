// lib/features/products/providers/proveedor_productos.dart
import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../models/extensiones_producto.dart';
import '../models/lote.dart';
import '../models/categoria.dart';
import '../../../core/database/ayudante_base_datos.dart';

class ProveedorProductos extends ChangeNotifier {
  final AyudanteBaseDatos _ayudanteBd = AyudanteBaseDatos();

  List<Producto> _productos = [];
  List<Categoria> _categorias = [];
  bool _estaCargando = false;
  String? _error;
  bool _estaInicializado = false;

  final Map<String, List<Producto>> _cacheBusqueda = {};
  List<Producto>? _productosStockBajoCacheados;
  List<Producto>? _productosReabastecimientoUrgenteCacheados;
  List<Producto>? _productosSinStockCacheados;

  List<Producto> get productos => _productos;
  List<Categoria> get categorias => _categorias;
  bool get estaCargando => _estaCargando;
  String? get error => _error;
  bool get estaInicializado => _estaInicializado;

  int get totalProductos => _productos.length;
  int get conteoStockBajo => obtenerProductosConStockBajo().length;
  int get conteoSinStock => obtenerProductosSinStock().length;
  int get conteoReabastecimientoUrgente =>
      obtenerProductosReabastecimientoUrgente().length;

  Future<void> inicializarSiEsNecesario() async {
    if (_estaInicializado) return;

    await cargarProductos();
    _estaInicializado = true;
  }

  Future<void> cargarProductos() async {
    if (_estaCargando) return;

    _estaCargando = true;
    _error = null;
    notifyListeners();

    try {
      await _asegurarDatosPrueba();

      final bd = await _ayudanteBd.baseDatos;

      final resultados = await Future.wait([
        bd.rawQuery('''
          SELECT 
            p.*,
            c.nombre as categoria_nombre,
            COALESCE(SUM(CASE WHEN l.activo = 1 THEN l.cantidad_actual ELSE 0 END), 0) as stock_actual
          FROM productos p
          LEFT JOIN categorias c ON p.categoria_id = c.id
          LEFT JOIN lotes l ON p.id = l.producto_id
          WHERE p.activo = 1
          GROUP BY p.id, p.nombre, c.nombre
          ORDER BY p.nombre
        '''),
        bd.query('categorias', where: 'activo = 1', orderBy: 'nombre'),
      ]);

      final datosProductos = resultados[0] as List<Map<String, dynamic>>;
      final datosCategorias = resultados[1] as List<Map<String, dynamic>>;

      _productos = datosProductos.map((mapa) {
        final mapaProducto = Map<String, dynamic>.from(mapa);
        final stockActual = mapaProducto['stock_actual'];
        if (stockActual != null) {
          mapaProducto['stock_actual'] = (stockActual as num).toInt();
        }
        return Producto.desdeMapa(mapaProducto);
      }).toList();

      _categorias =
          datosCategorias.map((mapa) => Categoria.desdeMapa(mapa)).toList();

      _limpiarCache();

      print('Productos cargados: ${_productos.length}');
    } catch (e) {
      _error = 'Error al cargar productos: $e';
      print('Error en cargarProductos: $e');
      _productos = [];
      _categorias = [];
    } finally {
      _estaCargando = false;
      notifyListeners();
    }
  }

  Future<void> cargarCategorias() async {
    try {
      final bd = await _ayudanteBd.baseDatos;
      final resultado =
          await bd.query('categorias', where: 'activo = 1', orderBy: 'nombre');
      _categorias = resultado.map((mapa) => Categoria.desdeMapa(mapa)).toList();
      notifyListeners();
    } catch (e) {
      print('Error cargando categorías: $e');
    }
  }

  Future<bool> actualizarProducto(Producto producto) async {
    try {
      final bd = await _ayudanteBd.baseDatos;

      final productoConActualizacion = producto.copiarCon(
        fechaActualizacion: DateTime.now(),
      );

      await bd.update(
        'productos',
        productoConActualizacion.aMapa(),
        where: 'id = ?',
        whereArgs: [producto.id],
      );

      await cargarProductos();
      return true;
    } catch (e) {
      _error = 'Error al actualizar producto: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> actualizarLote(Lote lote) async {
    try {
      final bd = await _ayudanteBd.baseDatos;

      await bd.update(
        'lotes',
        lote.aMapa(),
        where: 'id = ?',
        whereArgs: [lote.id],
      );

      await cargarProductos();
      return true;
    } catch (e) {
      _error = 'Error al actualizar lote: $e';
      print('Error en actualizarLote: $e');
      notifyListeners();
      return false;
    }
  }

  Future<List<Lote>> obtenerLotesParaProducto(int idProducto) async {
    try {
      final bd = await _ayudanteBd.baseDatos;
      final resultado = await bd.query(
        'lotes',
        where: 'producto_id = ? AND activo = 1',
        whereArgs: [idProducto],
        orderBy: 'fecha_vencimiento ASC, id DESC',
      );

      return resultado.map((mapa) => Lote.desdeMapa(mapa)).toList();
    } catch (e) {
      print('Error cargando lotes: $e');
      return [];
    }
  }

  Future<void> _asegurarDatosPrueba() async {
    try {
      final bd = await _ayudanteBd.baseDatos;

      final productosExistentes = await bd.query('productos', limit: 1);
      if (productosExistentes.isNotEmpty) return;

      print('Creando datos de prueba...');

      final idCategoria = await bd.insert('categorias', {
        'nombre': 'Alimentos',
        'descripcion': 'Productos alimenticios',
        'fecha_creacion': DateTime.now().toIso8601String(),
        'activo': 1,
      });

      final idProducto = await bd.insert('productos', {
        'nombre': 'Arroz',
        'descripcion': 'Arroz blanco premium',
        'categoria_id': idCategoria,
        'codigo_interno': 'PROD-000001',
        'codigo_barras': '7701234567890',
        'precio_costo': 2500.0,
        'precio_venta': 3500.0,
        'stock_minimo': 10,
        'unidad_medida': 'kilogramo',
        'activo': 1,
        'fecha_creacion': DateTime.now().toIso8601String(),
        'fecha_actualizacion': DateTime.now().toIso8601String(),
      });

      await bd.insert('lotes', {
        'producto_id': idProducto,
        'numero_lote': 'LOTE001',
        'codigo_lote_interno': 'PROD-000001-L001',
        'fecha_vencimiento':
            DateTime.now().add(const Duration(days: 365)).toIso8601String(),
        'fecha_ingreso': DateTime.now().toIso8601String(),
        'cantidad_inicial': 41,
        'cantidad_actual': 41,
        'precio_costo': 2500.0,
        'activo': 1,
        'observaciones': 'Lote inicial de prueba',
      });

      print('Datos de prueba creados exitosamente');
    } catch (e) {
      print('Error creando datos de prueba: $e');
    }
  }

  Future<bool> agregarLote(int idProducto, Lote lote) async {
    try {
      final bd = await _ayudanteBd.baseDatos;
      final codigoLoteInterno = await _generarCodigoLoteInterno(idProducto);

      final loteConCodigo = lote.copiarCon(
        idProducto: idProducto,
        codigoLoteInterno: codigoLoteInterno,
        activo: true,
      );

      await bd.insert('lotes', loteConCodigo.aMapa());

      await cargarProductos();
      return true;
    } catch (e) {
      _error = 'Error al agregar lote: $e';
      print('Error en agregarLote: $e');
      notifyListeners();
      return false;
    }
  }

  Future<String> _generarCodigoLoteInterno(int idProducto) async {
    try {
      final bd = await _ayudanteBd.baseDatos;
      final resultado = await bd.rawQuery(
        'SELECT COUNT(*) as count FROM lotes WHERE producto_id = ?',
        [idProducto],
      );
      int conteo = resultado.first['count'] as int;
      return 'PROD-${idProducto.toString().padLeft(6, '0')}-L${(conteo + 1).toString().padLeft(3, '0')}';
    } catch (e) {
      print('Error generando código de lote: $e');
      return 'LOTE-${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  Future<bool> agregarProductoConStockInicial({
    required Producto producto,
    String? numeroLote,
    required int cantidadInicial,
    DateTime? fechaVencimiento,
    String? observaciones,
  }) async {
    try {
      final bd = await _ayudanteBd.baseDatos;
      final codigoInterno = await _generarCodigoInterno();

      bool exito = false;
      int? idProducto;

      await bd.transaction((txn) async {
        final productoConCodigo = producto.copiarCon(
          codigoInterno: codigoInterno,
          fechaCreacion: DateTime.now(),
          fechaActualizacion: DateTime.now(),
          activo: true,
        );

        idProducto = await txn.insert('productos', productoConCodigo.aMapa());

        if (cantidadInicial > 0 && idProducto != null) {
          final codigoLoteInterno =
              await _generarCodigoLoteInternoEnTransaccion(txn, idProducto!);

          final lote = Lote(
            idProducto: idProducto!,
            numeroLote: numeroLote,
            codigoLoteInterno: codigoLoteInterno,
            fechaVencimiento: fechaVencimiento,
            cantidadInicial: cantidadInicial,
            cantidadActual: cantidadInicial,
            observaciones: observaciones,
            activo: true,
          );

          await txn.insert('lotes', lote.aMapa());
        }

        exito = true;
      });

      if (exito) {
        await cargarProductos();
        return true;
      }

      return false;
    } catch (e) {
      _error = 'Error al agregar producto con stock inicial: $e';
      print('Error en agregarProductoConStockInicial: $e');
      notifyListeners();
      return false;
    }
  }

  List<Producto> buscarProductos(String consulta) {
    if (consulta.isEmpty) return _productos;

    if (_cacheBusqueda.containsKey(consulta)) {
      return _cacheBusqueda[consulta]!;
    }

    final consultaMinuscula = consulta.toLowerCase();
    final resultados = _productos.where((producto) {
      return producto.nombre.toLowerCase().contains(consultaMinuscula) ||
          (producto.descripcion?.toLowerCase().contains(consultaMinuscula) ??
              false) ||
          (producto.codigoBarras?.contains(consulta) ?? false) ||
          (producto.codigoInterno?.contains(consulta) ?? false) ||
          producto.codigoParaMostrar.toLowerCase().contains(consultaMinuscula);
    }).toList();

    if (_cacheBusqueda.length >= 10) {
      _cacheBusqueda.remove(_cacheBusqueda.keys.first);
    }
    _cacheBusqueda[consulta] = resultados;

    return resultados;
  }

  List<Producto> obtenerProductosConStockBajo() {
    if (_productosStockBajoCacheados != null) {
      return _productosStockBajoCacheados!;
    }

    _productosStockBajoCacheados =
        _productos.where((producto) => producto.tieneStockBajo).toList();
    return _productosStockBajoCacheados!;
  }

  List<Producto> obtenerProductosSinStock() {
    if (_productosSinStockCacheados != null) {
      return _productosSinStockCacheados!;
    }

    _productosSinStockCacheados =
        _productos.where((producto) => producto.sinStock).toList();
    return _productosSinStockCacheados!;
  }

  List<Producto> obtenerProductosReabastecimientoUrgente() {
    if (_productosReabastecimientoUrgenteCacheados != null) {
      return _productosReabastecimientoUrgenteCacheados!;
    }

    _productosReabastecimientoUrgenteCacheados = _productos
        .where((producto) => producto.necesitaReabastecimientoUrgente)
        .toList();
    return _productosReabastecimientoUrgenteCacheados!;
  }

  Future<String> _generarCodigoInterno() async {
    try {
      final bd = await _ayudanteBd.baseDatos;
      final resultado =
          await bd.rawQuery('SELECT COUNT(*) as count FROM productos');
      int conteo = resultado.first['count'] as int;
      return 'PROD-${(conteo + 1).toString().padLeft(6, '0')}';
    } catch (e) {
      print('Error generando código interno: $e');
      return 'PROD-${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  Future<String> _generarCodigoLoteInternoEnTransaccion(
      dynamic txn, int idProducto) async {
    try {
      final resultado = await txn.rawQuery(
        'SELECT COUNT(*) as count FROM lotes WHERE producto_id = ?',
        [idProducto],
      );
      int conteo = resultado.first['count'] as int;
      return 'PROD-${idProducto.toString().padLeft(6, '0')}-L${(conteo + 1).toString().padLeft(3, '0')}';
    } catch (e) {
      print('Error generando código de lote en transacción: $e');
      return 'LOTE-${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  void _limpiarCache() {
    _cacheBusqueda.clear();
    _productosStockBajoCacheados = null;
    _productosReabastecimientoUrgenteCacheados = null;
    _productosSinStockCacheados = null;
  }

  Future<void> actualizar() async {
    _estaInicializado = false;
    await inicializarSiEsNecesario();
  }

  void limpiarError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }

  Future<bool> eliminarProducto(int idProducto) async {
    try {
      final bd = await _ayudanteBd.baseDatos;

      await bd.update(
        'productos',
        {
          'activo': 0,
          'fecha_actualizacion': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [idProducto],
      );

      await cargarProductos();
      return true;
    } catch (e) {
      _error = 'Error al eliminar producto: $e';
      notifyListeners();
      return false;
    }
  }

  Producto? obtenerProductoPorId(int id) {
    try {
      return _productos.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  Producto? obtenerProductoPorCodigoBarras(String codigoBarras) {
    try {
      return _productos.firstWhere((p) => p.codigoBarras == codigoBarras);
    } catch (e) {
      return null;
    }
  }

  Future<bool> actualizarStockProducto({
    required int idProducto,
    required int cantidad,
    String? numeroLote,
    DateTime? fechaVencimiento,
    String? observaciones,
  }) async {
    try {
      final lote = Lote(
        idProducto: idProducto,
        numeroLote: numeroLote,
        cantidadInicial: cantidad,
        cantidadActual: cantidad,
        fechaVencimiento: fechaVencimiento,
        observaciones: observaciones,
        activo: true,
      );

      return await agregarLote(idProducto, lote);
    } catch (e) {
      _error = 'Error al actualizar stock: $e';
      notifyListeners();
      return false;
    }
  }

  Map<String, dynamic> obtenerEstadisticasBasicas() {
    return {
      'totalProductos': totalProductos,
      'stockBajo': conteoStockBajo,
      'sinStock': conteoSinStock,
      'reabastecimientoUrgente': conteoReabastecimientoUrgente,
    };
  }

  List<Producto> obtenerProductosPorCategoria(int idCategoria) {
    return _productos.where((p) => p.idCategoria == idCategoria).toList();
  }

  Future<List<Map<String, dynamic>>> obtenerProductosProximosVencer(
      {int dias = 7}) async {
    try {
      final bd = await _ayudanteBd.baseDatos;
      final fechaLimite =
          DateTime.now().add(Duration(days: dias)).toIso8601String();

      final resultado = await bd.rawQuery('''
        SELECT 
          p.nombre as producto_nombre,
          l.*
        FROM lotes l
        INNER JOIN productos p ON l.producto_id = p.id
        WHERE l.activo = 1 
          AND p.activo = 1
          AND l.cantidad_actual > 0
          AND l.fecha_vencimiento IS NOT NULL
          AND l.fecha_vencimiento <= ?
          AND l.fecha_vencimiento >= ?
        ORDER BY l.fecha_vencimiento ASC
      ''', [fechaLimite, DateTime.now().toIso8601String()]);

      return resultado;
    } catch (e) {
      print('Error obteniendo productos próximos a vencer: $e');
      return [];
    }
  }

  Future<bool> agregarCategoria(String nombre, {String? descripcion}) async {
    try {
      final bd = await _ayudanteBd.baseDatos;

      await bd.insert('categorias', {
        'nombre': nombre,
        'descripcion': descripcion,
        'activo': 1,
        'fecha_creacion': DateTime.now().toIso8601String(),
      });

      await cargarCategorias();
      return true;
    } catch (e) {
      _error = 'Error al agregar categoría: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> agregarProducto(Producto producto) async {
    try {
      final bd = await _ayudanteBd.baseDatos;
      final codigoInterno = await _generarCodigoInterno();

      final productoConCodigo = producto.copiarCon(
        codigoInterno: codigoInterno,
        fechaCreacion: DateTime.now(),
        fechaActualizacion: DateTime.now(),
        activo: true,
      );

      await bd.insert('productos', productoConCodigo.aMapa());

      await cargarProductos();
      return true;
    } catch (e) {
      _error = 'Error al agregar producto: $e';
      print('Error en agregarProducto: $e');
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _limpiarCache();
    super.dispose();
  }
}
