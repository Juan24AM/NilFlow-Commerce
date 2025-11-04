// lib/core/database/ayudante_base_datos.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'tablas_base_datos.dart';

class AyudanteBaseDatos {
  static Database? _baseDatos;
  static const String _nombreBaseDatos = 'mi_inventario.db';
  static const int _versionBaseDatos = 4;

  static final AyudanteBaseDatos _instancia = AyudanteBaseDatos._interno();
  factory AyudanteBaseDatos() => _instancia;
  AyudanteBaseDatos._interno();

  Future<Database> get baseDatos async {
    _baseDatos ??= await _inicializarBaseDatos();
    return _baseDatos!;
  }

  Future<Database> _inicializarBaseDatos() async {
    String ruta = join(await getDatabasesPath(), _nombreBaseDatos);

    return await openDatabase(
      ruta,
      version: _versionBaseDatos,
      onCreate: _alCrear,
      onUpgrade: _alActualizar,
    );
  }

  Future<void> _alCrear(Database bd, int version) async {
    await _crearTodasLasTablas(bd);
    await _crearIndices(bd);
    await _insertarDatosIniciales(bd);
    print('✅ Base de datos creada exitosamente con versión $version');
  }

  Future<void> _crearTodasLasTablas(Database bd) async {
    await bd.execute('''
      CREATE TABLE IF NOT EXISTS categorias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL UNIQUE,
        descripcion TEXT,
        activo INTEGER DEFAULT 1,
        fecha_creacion TEXT
      )
    ''');

    await bd.execute('''
      CREATE TABLE IF NOT EXISTS productos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        descripcion TEXT,
        categoria_id INTEGER,
        codigo_interno TEXT UNIQUE,
        codigo_barras TEXT,
        precio_costo REAL DEFAULT 0,
        precio_venta REAL NOT NULL,
        stock_minimo INTEGER DEFAULT 0,
        unidad_medida TEXT DEFAULT 'unidad',
        activo INTEGER DEFAULT 1,
        fecha_creacion TEXT,
        fecha_actualizacion TEXT,
        FOREIGN KEY (categoria_id) REFERENCES categorias (id)
      )
    ''');

    await bd.execute('''
      CREATE TABLE IF NOT EXISTS lotes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        producto_id INTEGER NOT NULL,
        numero_lote TEXT,
        codigo_lote_interno TEXT NOT NULL,
        fecha_vencimiento TEXT,
        fecha_ingreso TEXT NOT NULL,
        cantidad_inicial INTEGER NOT NULL,
        cantidad_actual INTEGER NOT NULL,
        precio_costo REAL,
        activo INTEGER DEFAULT 1,
        observaciones TEXT,
        FOREIGN KEY (producto_id) REFERENCES productos (id)
      )
    ''');

    await bd.execute('''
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
        observaciones TEXT,
        recibo_enviado INTEGER DEFAULT 0,
        activo INTEGER DEFAULT 1,
        fecha_creacion TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    await bd.execute('''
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
    ''');

    await bd.execute('''
      CREATE TABLE IF NOT EXISTS movimientos_inventario (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        producto_id INTEGER NOT NULL,
        lote_id INTEGER,
        tipo_movimiento INTEGER NOT NULL,
        cantidad INTEGER NOT NULL,
        motivo TEXT NOT NULL,
        observaciones TEXT,
        fecha_movimiento TEXT NOT NULL,
        usuario_id TEXT,
        costo_unitario REAL,
        valor_total REAL,
        FOREIGN KEY (producto_id) REFERENCES productos (id),
        FOREIGN KEY (lote_id) REFERENCES lotes (id)
      )
    ''');
  }

  Future<void> _crearIndices(Database bd) async {
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_productos_activo ON productos (activo)',
    );
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_productos_categoria ON productos (categoria_id)',
    );
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_productos_codigo_barras ON productos (codigo_barras)',
    );
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_productos_codigo_interno ON productos (codigo_interno)',
    );
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_lotes_producto ON lotes (producto_id)',
    );
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_lotes_activo ON lotes (activo)',
    );
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_lotes_vencimiento ON lotes (fecha_vencimiento)',
    );
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_movimientos_producto ON movimientos_inventario (producto_id)',
    );
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_movimientos_lote ON movimientos_inventario (lote_id)',
    );
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_movimientos_fecha ON movimientos_inventario (fecha_movimiento)',
    );
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_categorias_activo ON categorias (activo)',
    );

    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_ventas_fecha ON ventas (fecha_venta)',
    );
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_ventas_activo ON ventas (activo)',
    );
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_ventas_numero ON ventas (numero_venta)',
    );
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_ventas_metodo_pago ON ventas (metodo_pago)',
    );
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_detalle_venta_id ON detalle_ventas (venta_id)',
    );
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_detalle_producto_id ON detalle_ventas (producto_id)',
    );
    await bd.execute(
      'CREATE INDEX IF NOT EXISTS idx_detalle_lote_id ON detalle_ventas (lote_id)',
    );
  }

  Future<void> _insertarDatosIniciales(Database bd) async {
    final categoriasExistentes = await bd.rawQuery(
      'SELECT COUNT(*) as count FROM categorias',
    );
    if (categoriasExistentes.first['count'] as int > 0) {
      print('ℹ️ Categorías ya existen, omitiendo inserción inicial');
      return;
    }

    final categorias = [
      {
        'nombre': 'Alimentos',
        'descripcion': 'Productos alimenticios básicos',
      },
      {
        'nombre': 'Bebidas',
        'descripcion': 'Bebidas alcohólicas y no alcohólicas',
      },
      {'nombre': 'Lácteos', 'descripcion': 'Leche, queso, yogurt, etc.'},
      {'nombre': 'Carnes', 'descripcion': 'Carnes rojas, blancas y embutidos'},
      {
        'nombre': 'Panadería',
        'descripcion': 'Pan, pasteles y productos de panadería',
      },
      {'nombre': 'Limpieza', 'descripcion': 'Productos de aseo y limpieza'},
      {
        'nombre': 'Aseo Personal',
        'descripcion': 'Productos de higiene personal',
      },
      {'nombre': 'Dulces', 'descripcion': 'Chocolates, caramelos y dulces'},
    ];

    for (var categoria in categorias) {
      await bd.insert('categorias', {
        'nombre': categoria['nombre'],
        'descripcion': categoria['descripcion'],
        'activo': 1,
        'fecha_creacion': DateTime.now().toIso8601String(),
      });
    }

    print('✅ Datos iniciales insertados correctamente');
  }

  Future<void> _alActualizar(
      Database bd, int versionAntigua, int versionNueva) async {
    print(
        '🔄 Actualizando base de datos de versión $versionAntigua a $versionNueva');

    if (versionAntigua < 4) {
      await _actualizarTablasVentasVersion4(bd);
    }

    if (versionAntigua < 2) {
      try {
        await bd.execute(
          'ALTER TABLE categorias ADD COLUMN activo INTEGER DEFAULT 1',
        );
        print('✅ Columna activo agregada a tabla categorias');
      } catch (e) {
        print('ℹ️ Columna activo ya existe o error: $e');
      }
    }

    if (versionAntigua < 3) {
      try {
        final resultado = await bd.rawQuery("PRAGMA table_info(categorias)");
        bool tieneActivo =
            resultado.any((columna) => columna['name'] == 'activo');

        if (!tieneActivo) {
          print('🔧 Agregando columna activo a categorias...');
          await bd.execute(
            'ALTER TABLE categorias ADD COLUMN activo INTEGER DEFAULT 1',
          );
          print('✅ Columna activo agregada exitosamente');
        } else {
          print('ℹ️ La columna activo ya existe en categorias');
        }

        final ventasInfo = await bd.rawQuery("PRAGMA table_info(ventas)");
        bool tieneReciboEnviado = ventasInfo.any(
          (columna) => columna['name'] == 'recibo_enviado',
        );

        if (!tieneReciboEnviado) {
          print('🔧 Agregando columna recibo_enviado a ventas...');
          await bd.execute(
            'ALTER TABLE ventas ADD COLUMN recibo_enviado INTEGER DEFAULT 0',
          );
          print('✅ Columna recibo_enviado agregada exitosamente');
        }

        await _crearIndicesFaltantes(bd);
      } catch (e) {
        print('❌ Error en migración: $e');
        await _recrearBaseDatos(bd);
      }
    }

    print('✅ Actualización de base de datos completada');
  }

  Future<void> _actualizarTablasVentasVersion4(Database bd) async {
    try {
      print('🔄 Actualizando tablas de ventas para versión 4...');

      final ventasInfo = await bd.rawQuery("PRAGMA table_info(ventas)");

      bool tieneNumeroVenta =
          ventasInfo.any((col) => col['name'] == 'numero_venta');
      bool tieneComprobantefoto =
          ventasInfo.any((col) => col['name'] == 'comprobante_foto');
      bool tieneFechaCreacion =
          ventasInfo.any((col) => col['name'] == 'fecha_creacion');

      if (!tieneNumeroVenta) {
        await bd.execute('ALTER TABLE ventas ADD COLUMN numero_venta TEXT');
        await bd.execute('''
          UPDATE ventas 
          SET numero_venta = 'V' || substr(replace(fecha_venta, '-', ''), 3, 6) || id 
          WHERE numero_venta IS NULL
        ''');
        await bd.execute(
            'CREATE UNIQUE INDEX IF NOT EXISTS idx_ventas_numero_unique ON ventas (numero_venta)');
      }

      if (!tieneComprobantefoto) {
        await bd.execute('ALTER TABLE ventas ADD COLUMN comprobante_foto TEXT');
      }

      if (!tieneFechaCreacion) {
        await bd.execute('ALTER TABLE ventas ADD COLUMN fecha_creacion TEXT');
        await bd.execute(
            'UPDATE ventas SET fecha_creacion = fecha_venta WHERE fecha_creacion IS NULL');
      }

      bool tieneClienteNombre =
          ventasInfo.any((col) => col['name'] == 'cliente_nombre');
      bool tieneCliente = ventasInfo.any((col) => col['name'] == 'cliente');

      if (tieneClienteNombre && !tieneCliente) {
        await bd.execute('ALTER TABLE ventas ADD COLUMN cliente TEXT');
        await bd.execute(
            'UPDATE ventas SET cliente = cliente_nombre WHERE cliente IS NULL');
      }

      bool metodoPagoEsNotNull = ventasInfo
          .any((col) => col['name'] == 'metodo_pago' && col['notnull'] == 1);

      if (!metodoPagoEsNotNull) {
        await bd.execute(
            "UPDATE ventas SET metodo_pago = 'cash' WHERE metodo_pago IS NULL");
      }

      final detalleTablesExist = await bd.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name='detalle_ventas'");

      if (detalleTablesExist.isNotEmpty) {
        final detalleInfo =
            await bd.rawQuery("PRAGMA table_info(detalle_ventas)");
        bool cantidadEsInteger = detalleInfo.any((col) =>
            col['name'] == 'cantidad' &&
            col['type'].toString().toUpperCase() == 'INTEGER');

        if (cantidadEsInteger) {
          print(
              '🔧 La columna cantidad será tratada como REAL en las operaciones');
        }
      }

      await bd.execute(
          'CREATE INDEX IF NOT EXISTS idx_ventas_metodo_pago ON ventas (metodo_pago)');
      await bd.execute(
          'CREATE INDEX IF NOT EXISTS idx_detalle_venta_id ON detalle_ventas (venta_id)');
      await bd.execute(
          'CREATE INDEX IF NOT EXISTS idx_detalle_producto_id ON detalle_ventas (producto_id)');
      await bd.execute(
          'CREATE INDEX IF NOT EXISTS idx_detalle_lote_id ON detalle_ventas (lote_id)');

      print('✅ Tablas de ventas actualizadas para versión 4');
    } catch (e) {
      print('❌ Error actualizando tablas de ventas: $e');
      rethrow;
    }
  }

  Future<void> _crearIndicesFaltantes(Database bd) async {
    try {
      await bd.execute(
        'CREATE INDEX IF NOT EXISTS idx_categorias_activo ON categorias (activo)',
      );
      print('✅ Índices faltantes creados');
    } catch (e) {
      print('ℹ️ Error creando índices (pueden ya existir): $e');
    }
  }

  Future<void> _recrearBaseDatos(Database bd) async {
    print('🔧 Recreando estructura de base de datos...');

    final categorias = await bd
        .rawQuery('SELECT * FROM categorias')
        .catchError((e) => <Map<String, dynamic>>[]);
    final productos = await bd
        .rawQuery('SELECT * FROM productos')
        .catchError((e) => <Map<String, dynamic>>[]);

    await bd.execute('DROP TABLE IF EXISTS categorias');
    await bd.execute('''
      CREATE TABLE categorias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL UNIQUE,
        descripcion TEXT,
        activo INTEGER DEFAULT 1,
        fecha_creacion TEXT
      )
    ''');

    for (var categoria in categorias) {
      await bd.insert('categorias', {
        'id': categoria['id'],
        'nombre': categoria['nombre'],
        'descripcion': categoria['descripcion'],
        'activo': 1,
        'fecha_creacion':
            categoria['fecha_creacion'] ?? DateTime.now().toIso8601String(),
      });
    }

    if (categorias.isEmpty) {
      await _insertarDatosIniciales(bd);
    }

    print('✅ Base de datos recreada exitosamente');
  }

  Future<bool> verificarYRepararBaseDatos() async {
    try {
      final bd = await baseDatos;

      final categoriasInfo = await bd.rawQuery("PRAGMA table_info(categorias)");
      bool categoriasOk =
          categoriasInfo.any((columna) => columna['name'] == 'activo');

      if (!categoriasOk) {
        print('🔧 Reparando tabla categorias...');
        await bd.execute(
          'ALTER TABLE categorias ADD COLUMN activo INTEGER DEFAULT 1',
        );
        print('✅ Tabla categorias reparada');
        return true;
      }

      final ventasInfo = await bd.rawQuery("PRAGMA table_info(ventas)");
      bool ventasOk =
          ventasInfo.any((columna) => columna['name'] == 'comprobante_foto') &&
              ventasInfo.any((columna) => columna['name'] == 'numero_venta');

      if (!ventasOk) {
        print('🔧 Reparando tabla ventas...');
        await _actualizarTablasVentasVersion4(bd);
        print('✅ Tabla ventas reparada');
        return true;
      }

      return false;
    } catch (e) {
      print('❌ Error verificando base de datos: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> obtenerEstadisticasPanel() async {
    try {
      final bd = await baseDatos;

      final hoy = DateTime.now();
      final inicioDelDia =
          DateTime(hoy.year, hoy.month, hoy.day).toIso8601String();
      final finDelDia =
          DateTime(hoy.year, hoy.month, hoy.day, 23, 59, 59).toIso8601String();

      final ventasHoyResultado = await bd.rawQuery(
        '''
        SELECT 
          COALESCE(SUM(total), 0) as ventas_hoy,
          COUNT(*) as cantidad_ventas_hoy
        FROM ventas 
        WHERE fecha_venta >= ? AND fecha_venta <= ? AND activo = 1
      ''',
        [inicioDelDia, finDelDia],
      );

      final productosResultado = await bd.rawQuery('''
        SELECT COUNT(*) as total_productos
        FROM productos 
        WHERE activo = 1
      ''');

      final stockBajoResultado = await bd.rawQuery('''
        SELECT COUNT(*) as productos_stock_bajo
        FROM productos p
        LEFT JOIN (
          SELECT 
            producto_id,
            COALESCE(SUM(cantidad_actual), 0) as stock_total
          FROM lotes 
          WHERE activo = 1
          GROUP BY producto_id
        ) l ON p.id = l.producto_id
        WHERE p.activo = 1 AND COALESCE(l.stock_total, 0) <= p.stock_minimo
      ''');

      final lotesVencidosResultado = await bd.rawQuery('''
        SELECT COUNT(*) as lotes_vencidos
        FROM lotes l
        INNER JOIN productos p ON l.producto_id = p.id
        WHERE l.activo = 1 
          AND p.activo = 1 
          AND l.cantidad_actual > 0
          AND l.fecha_vencimiento IS NOT NULL
          AND l.fecha_vencimiento < datetime('now')
      ''');

      final lotesProximosVencerResultado = await bd.rawQuery('''
        SELECT COUNT(*) as lotes_proximos_vencer
        FROM lotes l
        INNER JOIN productos p ON l.producto_id = p.id
        WHERE l.activo = 1 
          AND p.activo = 1 
          AND l.cantidad_actual > 0
          AND l.fecha_vencimiento IS NOT NULL
          AND l.fecha_vencimiento >= datetime('now')
          AND l.fecha_vencimiento <= datetime('now', '+7 days')
      ''');

      final resultado = {
        'ventasHoy': ventasHoyResultado.first['ventas_hoy'],
        'cantidadVentasHoy': ventasHoyResultado.first['cantidad_ventas_hoy'],
        'totalProductos': productosResultado.first['total_productos'],
        'productosStockBajo': stockBajoResultado.first['productos_stock_bajo'],
        'lotesVencidos': lotesVencidosResultado.first['lotes_vencidos'],
        'lotesProximosVencer':
            lotesProximosVencerResultado.first['lotes_proximos_vencer'],
      };

      return resultado;
    } catch (e) {
      print('❌ Error obteniendo estadísticas del panel: $e');
      return {
        'ventasHoy': 0,
        'cantidadVentasHoy': 0,
        'totalProductos': 0,
        'productosStockBajo': 0,
        'lotesVencidos': 0,
        'lotesProximosVencer': 0,
      };
    }
  }

  Future<Map<String, dynamic>> obtenerInformacionBaseDatos() async {
    final bd = await baseDatos;

    final conteoProductos = await bd.rawQuery(
      'SELECT COUNT(*) as count FROM productos WHERE activo = 1',
    );
    final conteoCategorias = await bd.rawQuery(
      'SELECT COUNT(*) as count FROM categorias WHERE activo = 1',
    );
    final conteoLotes = await bd.rawQuery(
      'SELECT COUNT(*) as count FROM lotes WHERE activo = 1',
    );
    final conteoVentas = await bd.rawQuery(
      'SELECT COUNT(*) as count FROM ventas WHERE activo = 1',
    );

    return {
      'productos': conteoProductos.first['count'],
      'categorias': conteoCategorias.first['count'],
      'lotes': conteoLotes.first['count'],
      'ventas': conteoVentas.first['count'],
      'version': _versionBaseDatos,
    };
  }

  Future<List<Map<String, dynamic>>> consultarTodo(String tabla) async {
    final bd = await baseDatos;
    return await bd.query(tabla);
  }

  Future<List<Map<String, dynamic>>> consultarDonde(
      String tabla, String donde, List<dynamic> argumentosDonde) async {
    final bd = await baseDatos;
    return await bd.query(tabla, where: donde, whereArgs: argumentosDonde);
  }

  Future<int> insertarRegistro(String tabla, Map<String, dynamic> datos) async {
    final bd = await baseDatos;
    return await bd.insert(tabla, datos);
  }

  Future<int> actualizarRegistro(String tabla, Map<String, dynamic> datos,
      String donde, List<dynamic> argumentosDonde) async {
    final bd = await baseDatos;
    return await bd.update(tabla, datos,
        where: donde, whereArgs: argumentosDonde);
  }

  Future<int> eliminarRegistro(
      String tabla, String donde, List<dynamic> argumentosDonde) async {
    final bd = await baseDatos;
    return await bd.delete(tabla, where: donde, whereArgs: argumentosDonde);
  }

  Future<Map<String, int>> obtenerEstadisticasBasicas() async {
    final bd = await baseDatos;

    final conteoProductos = Sqflite.firstIntValue(await bd
            .rawQuery('SELECT COUNT(*) FROM productos WHERE activo = 1')) ??
        0;

    final lotesActivos = Sqflite.firstIntValue(await bd.rawQuery(
            'SELECT COUNT(*) FROM lotes WHERE activo = 1 AND cantidad_actual > 0')) ??
        0;

    final stockBajo = Sqflite.firstIntValue(await bd.rawQuery('''
        SELECT COUNT(*) FROM productos p 
        LEFT JOIN (
          SELECT producto_id, SUM(cantidad_actual) as total_stock 
          FROM lotes WHERE activo = 1 
          GROUP BY producto_id
        ) l ON p.id = l.producto_id
        WHERE p.activo = 1 AND COALESCE(l.total_stock, 0) <= COALESCE(p.stock_minimo, 0)
      ''')) ?? 0;

    return {
      'productos': conteoProductos,
      'lotes_activos': lotesActivos,
      'stock_bajo': stockBajo,
    };
  }

  Future<void> cerrar() async {
    if (_baseDatos != null) {
      await _baseDatos!.close();
      _baseDatos = null;
    }
  }

  Future<void> eliminarBaseDatos() async {
    final ruta = join(await getDatabasesPath(), _nombreBaseDatos);
    await databaseFactory.deleteDatabase(ruta);
    _baseDatos = null;
    print('🗑️ Base de datos eliminada');
  }

  Future<void> reiniciarBaseDatos() async {
    String ruta = join(await getDatabasesPath(), _nombreBaseDatos);
    await eliminarBaseDatos();
    _baseDatos = null;
    _baseDatos = await _inicializarBaseDatos();
    print('Base de datos reiniciada');
  }

  Future<List<Map<String, dynamic>>> obtenerVentas({
    DateTime? fechaInicio,
    DateTime? fechaFin,
    String? metodoPago,
    bool? activo,
    int? limite,
  }) async {
    final bd = await baseDatos;

    String consulta = '''
      SELECT v.*, 
             COUNT(dv.id) as total_items,
             GROUP_CONCAT(p.nombre, ', ') as productos_nombres
      FROM ventas v
      LEFT JOIN detalle_ventas dv ON v.id = dv.venta_id
      LEFT JOIN productos p ON dv.producto_id = p.id
      WHERE 1=1
    ''';

    List<dynamic> argumentosDonde = [];

    if (activo != null) {
      consulta += ' AND v.activo = ?';
      argumentosDonde.add(activo ? 1 : 0);
    }

    if (fechaInicio != null) {
      consulta += ' AND DATE(v.fecha_venta) >= DATE(?)';
      argumentosDonde.add(fechaInicio.toIso8601String());
    }

    if (fechaFin != null) {
      consulta += ' AND DATE(v.fecha_venta) <= DATE(?)';
      argumentosDonde.add(fechaFin.toIso8601String());
    }

    if (metodoPago != null && metodoPago.isNotEmpty) {
      consulta += ' AND v.metodo_pago = ?';
      argumentosDonde.add(metodoPago);
    }

    consulta += '''
      GROUP BY v.id
      ORDER BY v.fecha_venta DESC, v.id DESC
    ''';

    if (limite != null) {
      consulta += ' LIMIT ?';
      argumentosDonde.add(limite);
    }

    return await bd.rawQuery(consulta, argumentosDonde);
  }

  Future<Map<String, dynamic>?> obtenerVentaConDetalles(int ventaId) async {
    final bd = await baseDatos;

    final ventaResultado = await bd.query(
      'ventas',
      where: 'id = ? AND activo = 1',
      whereArgs: [ventaId],
    );

    if (ventaResultado.isEmpty) return null;

    final venta = Map<String, dynamic>.from(ventaResultado.first);

    final detallesResultado = await bd.rawQuery('''
      SELECT 
        dv.*,
        p.nombre as producto_nombre,
        p.codigo_interno as producto_codigo,
        p.unidad_medida,
        l.numero_lote,
        l.fecha_vencimiento
      FROM detalle_ventas dv
      INNER JOIN productos p ON dv.producto_id = p.id
      LEFT JOIN lotes l ON dv.lote_id = l.id
      WHERE dv.venta_id = ?
      ORDER BY p.nombre
    ''', [ventaId]);

    venta['detalles'] = detallesResultado;
    return venta;
  }

  Future<int> insertarVentaConDetalles(
    Map<String, dynamic> datosVenta,
    List<Map<String, dynamic>> datosDetalles,
  ) async {
    final bd = await baseDatos;

    return await bd.transaction((txn) async {
      final ventaId = await txn.insert('ventas', datosVenta);

      for (final detalle in datosDetalles) {
        detalle['venta_id'] = ventaId;
        await txn.insert('detalle_ventas', detalle);

        if (detalle['lote_id'] != null) {
          await txn.rawUpdate('''
            UPDATE lotes 
            SET cantidad_actual = cantidad_actual - ?
            WHERE id = ? AND cantidad_actual >= ?
          ''', [
            detalle['cantidad'],
            detalle['lote_id'],
            detalle['cantidad'],
          ]);
        }
      }

      return ventaId;
    });
  }

  Future<bool> anularVenta(int ventaId) async {
    final bd = await baseDatos;

    return await bd.transaction((txn) async {
      final detalles = await txn.rawQuery('''
        SELECT dv.*, p.nombre as producto_nombre
        FROM detalle_ventas dv
        INNER JOIN productos p ON dv.producto_id = p.id
        WHERE dv.venta_id = ?
      ''', [ventaId]);

      for (final detalle in detalles) {
        if (detalle['lote_id'] != null) {
          await txn.rawUpdate('''
            UPDATE lotes 
            SET cantidad_actual = cantidad_actual + ?
            WHERE id = ?
          ''', [
            detalle['cantidad'],
            detalle['lote_id'],
          ]);
        }
      }

      final resultado = await txn.update(
        'ventas',
        {'activo': 0},
        where: 'id = ?',
        whereArgs: [ventaId],
      );

      return resultado > 0;
    });
  }

  Future<Map<String, dynamic>> obtenerEstadisticasVentasPorPeriodo({
    DateTime? fechaInicio,
    DateTime? fechaFin,
  }) async {
    final bd = await baseDatos;

    String clausulaDonde = 'WHERE v.activo = 1';
    List<dynamic> argumentosDonde = [];

    if (fechaInicio != null) {
      clausulaDonde += ' AND DATE(v.fecha_venta) >= DATE(?)';
      argumentosDonde.add(fechaInicio.toIso8601String());
    }

    if (fechaFin != null) {
      clausulaDonde += ' AND DATE(v.fecha_venta) <= DATE(?)';
      argumentosDonde.add(fechaFin.toIso8601String());
    }

    final resultado = await bd.rawQuery('''
      SELECT 
        COUNT(*) as total_ventas,
        COALESCE(SUM(v.total), 0) as ingresos_totales,
        COALESCE(AVG(v.total), 0) as promedio_venta,
        COALESCE(MAX(v.total), 0) as venta_maxima,
        COALESCE(MIN(v.total), 0) as venta_minima,
        COUNT(DISTINCT DATE(v.fecha_venta)) as dias_con_ventas
      FROM ventas v
      $clausulaDonde
    ''', argumentosDonde);

    return resultado.isNotEmpty ? resultado.first : {};
  }

  Future<List<Map<String, dynamic>>> obtenerProductosMasVendidos({
    DateTime? fechaInicio,
    DateTime? fechaFin,
    int limite = 10,
  }) async {
    final bd = await baseDatos;

    String clausulaDonde = 'WHERE v.activo = 1 AND p.activo = 1';
    List<dynamic> argumentosDonde = [];

    if (fechaInicio != null) {
      clausulaDonde += ' AND DATE(v.fecha_venta) >= DATE(?)';
      argumentosDonde.add(fechaInicio.toIso8601String());
    }

    if (fechaFin != null) {
      clausulaDonde += ' AND DATE(v.fecha_venta) <= DATE(?)';
      argumentosDonde.add(fechaFin.toIso8601String());
    }

    argumentosDonde.add(limite);

    return await bd.rawQuery('''
      SELECT 
        p.id,
        p.nombre,
        p.codigo_interno,
        SUM(dv.cantidad) as total_vendido,
        COUNT(DISTINCT v.id) as veces_vendido,
        SUM(dv.subtotal_item) as ingresos_totales,
        AVG(dv.precio_unitario) as precio_promedio
      FROM productos p
      INNER JOIN detalle_ventas dv ON p.id = dv.producto_id
      INNER JOIN ventas v ON dv.venta_id = v.id
      $clausulaDonde
      GROUP BY p.id, p.nombre, p.codigo_interno
      ORDER BY total_vendido DESC
      LIMIT ?
    ''', argumentosDonde);
  }

  Future<List<Map<String, dynamic>>> obtenerVentasRecientes(
      {int limite = 5}) async {
    final bd = await baseDatos;

    return await bd.rawQuery('''
      SELECT 
        v.*,
        COUNT(dv.id) as total_items
      FROM ventas v
      LEFT JOIN detalle_ventas dv ON v.id = dv.venta_id
      WHERE v.activo = 1
      GROUP BY v.id
      ORDER BY v.fecha_venta DESC, v.id DESC
      LIMIT ?
    ''', [limite]);
  }

  Future<bool> existeNumeroVenta(String numeroVenta) async {
    final bd = await baseDatos;

    final resultado = await bd.rawQuery('''
      SELECT COUNT(*) as count 
      FROM ventas 
      WHERE numero_venta = ?
    ''', [numeroVenta]);

    return (resultado.first['count'] as int) > 0;
  }

  Future<Map<String, dynamic>> obtenerVentasPorMetodoPago({
    DateTime? fechaInicio,
    DateTime? fechaFin,
  }) async {
    final bd = await baseDatos;

    String clausulaDonde = 'WHERE activo = 1';
    List<dynamic> argumentosDonde = [];

    if (fechaInicio != null) {
      clausulaDonde += ' AND DATE(fecha_venta) >= DATE(?)';
      argumentosDonde.add(fechaInicio.toIso8601String());
    }

    if (fechaFin != null) {
      clausulaDonde += ' AND DATE(fecha_venta) <= DATE(?)';
      argumentosDonde.add(fechaFin.toIso8601String());
    }

    final resultado = await bd.rawQuery('''
      SELECT 
        metodo_pago,
        COUNT(*) as cantidad_ventas,
        SUM(total) as total_ingresos
      FROM ventas
      $clausulaDonde
      GROUP BY metodo_pago
      ORDER BY total_ingresos DESC
    ''', argumentosDonde);

    Map<String, dynamic> estadisticas = {};
    for (final fila in resultado) {
      final metodoPago = fila['metodo_pago']?.toString() ?? 'desconocido';
      estadisticas[metodoPago] = {
        'cantidad': (fila['cantidad_ventas'] as num?)?.toInt() ?? 0,
        'total': (fila['total_ingresos'] as num?)?.toDouble() ?? 0.0,
      };
    }

    return estadisticas;
  }

  Future<bool> actualizarEstadoEnvioRecibo(int ventaId, bool enviado) async {
    final bd = await baseDatos;

    final resultado = await bd.update(
      'ventas',
      {'recibo_enviado': enviado ? 1 : 0},
      where: 'id = ?',
      whereArgs: [ventaId],
    );

    return resultado > 0;
  }

  Future<List<Map<String, dynamic>>> obtenerVentasPendientesRecibo() async {
    final bd = await baseDatos;

    return await bd.rawQuery('''
      SELECT v.*, COUNT(dv.id) as total_items
      FROM ventas v
      LEFT JOIN detalle_ventas dv ON v.id = dv.venta_id
      WHERE v.activo = 1 AND v.recibo_enviado = 0
        AND v.metodo_pago IN ('yape', 'plin', 'digital_wallet')
        AND v.comprobante_foto IS NOT NULL
      GROUP BY v.id
      ORDER BY v.fecha_venta DESC
    ''');
  }

  Future<double> obtenerTotalVentasEnRango(
      DateTime inicio, DateTime fin) async {
    final bd = await baseDatos;

    final resultado = await bd.rawQuery('''
      SELECT COALESCE(SUM(total), 0) as total
      FROM ventas
      WHERE activo = 1 
        AND DATE(fecha_venta) >= DATE(?)
        AND DATE(fecha_venta) <= DATE(?)
    ''', [inicio.toIso8601String(), fin.toIso8601String()]);

    return (resultado.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<Map<String, dynamic>> obtenerEstadisticasVentasPanel() async {
    final bd = await baseDatos;

    final hoy = DateTime.now();
    final inicioHoy = DateTime(hoy.year, hoy.month, hoy.day);
    final inicioSemana = inicioHoy.subtract(Duration(days: hoy.weekday - 1));
    final inicioMes = DateTime(hoy.year, hoy.month, 1);

    final resultado = await bd.rawQuery('''
      SELECT 
        COALESCE(SUM(CASE WHEN DATE(fecha_venta) = DATE(?) THEN total ELSE 0 END), 0) as ventas_hoy,
        COUNT(CASE WHEN DATE(fecha_venta) = DATE(?) THEN 1 END) as cantidad_hoy,
        COALESCE(SUM(CASE WHEN DATE(fecha_venta) >= DATE(?) THEN total ELSE 0 END), 0) as ventas_semana,
        COUNT(CASE WHEN DATE(fecha_venta) >= DATE(?) THEN 1 END) as cantidad_semana,
        COALESCE(SUM(CASE WHEN DATE(fecha_venta) >= DATE(?) THEN total ELSE 0 END), 0) as ventas_mes,
        COUNT(CASE WHEN DATE(fecha_venta) >= DATE(?) THEN 1 END) as cantidad_mes
      FROM ventas 
      WHERE activo = 1
    ''', [
      inicioHoy.toIso8601String(),
      inicioHoy.toIso8601String(),
      inicioSemana.toIso8601String(),
      inicioSemana.toIso8601String(),
      inicioMes.toIso8601String(),
      inicioMes.toIso8601String(),
    ]);

    return resultado.isNotEmpty ? resultado.first : {};
  }

  Future<List<Map<String, dynamic>>> buscarVentas(
      String terminoBusqueda) async {
    final bd = await baseDatos;

    return await bd.rawQuery('''
      SELECT v.*, COUNT(dv.id) as total_items
      FROM ventas v
      LEFT JOIN detalle_ventas dv ON v.id = dv.venta_id
      WHERE v.activo = 1 AND (
        v.numero_venta LIKE ? OR
        v.cliente LIKE ? OR
        v.vendedor LIKE ?
      )
      GROUP BY v.id
      ORDER BY v.fecha_venta DESC
      LIMIT 50
    ''', ['%$terminoBusqueda%', '%$terminoBusqueda%', '%$terminoBusqueda%']);
  }

  Future<List<Map<String, dynamic>>> obtenerProductosConStock({
    String? consultaBusqueda,
  }) async {
    final bd = await baseDatos;

    String consultaBase = '''
      SELECT 
        p.*,
        c.nombre as categoria_nombre,
        COALESCE(SUM(l.cantidad_actual), 0) as stock_total,
        GROUP_CONCAT(
          l.id || ':' || l.cantidad_actual || ':' || COALESCE(l.numero_lote, 'SIN_LOTE')
          , '|'
        ) as lotes_info
      FROM productos p
      LEFT JOIN categorias c ON p.categoria_id = c.id
      LEFT JOIN lotes l ON p.id = l.producto_id AND l.activo = 1 AND l.cantidad_actual > 0
      WHERE p.activo = 1
    ''';

    List<dynamic> argumentosDonde = [];

    if (consultaBusqueda != null && consultaBusqueda.isNotEmpty) {
      consultaBase += ''' AND (
        p.nombre LIKE ? OR 
        p.descripcion LIKE ? OR 
        p.codigo_barras LIKE ? OR 
        p.codigo_interno LIKE ?
      )''';
      final patronBusqueda = '%$consultaBusqueda%';
      argumentosDonde.addAll(
          [patronBusqueda, patronBusqueda, patronBusqueda, patronBusqueda]);
    }

    consultaBase += '''
      GROUP BY p.id, p.nombre, c.nombre
      HAVING stock_total > 0
      ORDER BY p.nombre ASC
    ''';

    final resultado = await bd.rawQuery(consultaBase, argumentosDonde);

    return resultado.map((fila) {
      final filaProcessada = Map<String, dynamic>.from(fila);

      filaProcessada['stock_total'] =
          (fila['stock_total'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['precio_venta'] =
          (fila['precio_venta'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['precio_costo'] =
          (fila['precio_costo'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['stock_minimo'] =
          (fila['stock_minimo'] as num?)?.toInt() ?? 0;

      return filaProcessada;
    }).toList();
  }

  Future<List<Map<String, dynamic>>> obtenerLotesParaProducto(
      int productoId) async {
    final bd = await baseDatos;

    final resultado = await bd.rawQuery('''
      SELECT 
        l.*,
        p.nombre as producto_nombre,
        p.precio_venta
      FROM lotes l
      INNER JOIN productos p ON l.producto_id = p.id
      WHERE l.producto_id = ? 
        AND l.activo = 1 
        AND l.cantidad_actual > 0
        AND p.activo = 1
      ORDER BY 
        CASE 
          WHEN l.fecha_vencimiento IS NULL THEN 1 
          ELSE 0 
        END,
        l.fecha_vencimiento ASC,
        l.fecha_ingreso ASC
    ''', [productoId]);

    return resultado.map((fila) {
      final filaProcessada = Map<String, dynamic>.from(fila);

      filaProcessada['cantidad_actual'] =
          (fila['cantidad_actual'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['cantidad_inicial'] =
          (fila['cantidad_inicial'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['precio_costo'] =
          (fila['precio_costo'] as num?)?.toDouble();
      filaProcessada['precio_venta'] =
          (fila['precio_venta'] as num?)?.toDouble() ?? 0.0;

      return filaProcessada;
    }).toList();
  }

  Future<bool> validarDisponibilidadStock(int loteId, double cantidad) async {
    final bd = await baseDatos;

    final resultado = await bd.rawQuery('''
      SELECT 
        l.id,
        l.cantidad_actual,
        l.numero_lote,
        l.fecha_vencimiento,
        p.nombre as producto_nombre
      FROM lotes l
      INNER JOIN productos p ON l.producto_id = p.id
      WHERE l.id = ? AND l.activo = 1 AND p.activo = 1
    ''', [loteId]);

    if (resultado.isEmpty) return false;

    final datosLote = resultado.first;
    final cantidadActual =
        (datosLote['cantidad_actual'] as num?)?.toDouble() ?? 0.0;

    return cantidadActual >= cantidad;
  }

  Future<List<Map<String, dynamic>>> obtenerReporteVentasPorFecha({
    required DateTime fechaInicio,
    required DateTime fechaFin,
  }) async {
    final bd = await baseDatos;

    final resultado = await bd.rawQuery('''
      SELECT 
        DATE(v.fecha_venta) as fecha,
        COUNT(v.id) as total_ventas,
        SUM(v.total) as ingresos_totales,
        SUM(v.subtotal) as subtotal_total,
        SUM(v.descuento) as descuento_total,
        SUM(v.impuestos) as impuestos_total,
        AVG(v.total) as promedio_venta,
        MIN(v.total) as venta_minima,
        MAX(v.total) as venta_maxima,
        GROUP_CONCAT(DISTINCT v.metodo_pago) as metodos_pago_usados
      FROM ventas v
      WHERE v.activo = 1
        AND DATE(v.fecha_venta) >= DATE(?)
        AND DATE(v.fecha_venta) <= DATE(?)
      GROUP BY DATE(v.fecha_venta)
      ORDER BY fecha DESC
    ''', [fechaInicio.toIso8601String(), fechaFin.toIso8601String()]);

    return resultado.map((fila) {
      final filaProcessada = Map<String, dynamic>.from(fila);

      filaProcessada['total_ventas'] =
          (fila['total_ventas'] as num?)?.toInt() ?? 0;
      filaProcessada['ingresos_totales'] =
          (fila['ingresos_totales'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['subtotal_total'] =
          (fila['subtotal_total'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['descuento_total'] =
          (fila['descuento_total'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['impuestos_total'] =
          (fila['impuestos_total'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['promedio_venta'] =
          (fila['promedio_venta'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['venta_minima'] =
          (fila['venta_minima'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['venta_maxima'] =
          (fila['venta_maxima'] as num?)?.toDouble() ?? 0.0;

      return filaProcessada;
    }).toList();
  }

  Future<List<Map<String, dynamic>>> obtenerEstadisticasMetodosPago({
    required DateTime fechaInicio,
    required DateTime fechaFin,
  }) async {
    final bd = await baseDatos;

    final resultado = await bd.rawQuery('''
      SELECT 
        metodo_pago,
        COUNT(*) as cantidad_transacciones,
        SUM(total) as total_ingresos,
        AVG(total) as promedio_transaccion,
        MIN(total) as transaccion_minima,
        MAX(total) as transaccion_maxima,
        SUM(CASE WHEN comprobante_foto IS NOT NULL THEN 1 ELSE 0 END) as con_comprobante,
        SUM(CASE WHEN recibo_enviado = 1 THEN 1 ELSE 0 END) as recibos_enviados
      FROM ventas
      WHERE activo = 1
        AND DATE(fecha_venta) >= DATE(?)
        AND DATE(fecha_venta) <= DATE(?)
      GROUP BY metodo_pago
      ORDER BY total_ingresos DESC
    ''', [fechaInicio.toIso8601String(), fechaFin.toIso8601String()]);

    return resultado.map((fila) {
      final filaProcessada = Map<String, dynamic>.from(fila);

      filaProcessada['metodo_pago'] =
          fila['metodo_pago']?.toString() ?? 'desconocido';
      filaProcessada['cantidad_transacciones'] =
          (fila['cantidad_transacciones'] as num?)?.toInt() ?? 0;
      filaProcessada['total_ingresos'] =
          (fila['total_ingresos'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['promedio_transaccion'] =
          (fila['promedio_transaccion'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['transaccion_minima'] =
          (fila['transaccion_minima'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['transaccion_maxima'] =
          (fila['transaccion_maxima'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['con_comprobante'] =
          (fila['con_comprobante'] as num?)?.toInt() ?? 0;
      filaProcessada['recibos_enviados'] =
          (fila['recibos_enviados'] as num?)?.toInt() ?? 0;

      return filaProcessada;
    }).toList();
  }

  Future<List<Map<String, dynamic>>> obtenerHistorialVentasProducto(
    int productoId, {
    int limite = 20,
  }) async {
    final bd = await baseDatos;

    final resultado = await bd.rawQuery('''
      SELECT 
        v.fecha_venta,
        v.numero_venta,
        v.metodo_pago,
        v.cliente,
        dv.cantidad,
        dv.precio_unitario,
        dv.subtotal_item,
        l.numero_lote
      FROM detalle_ventas dv
      INNER JOIN ventas v ON dv.venta_id = v.id
      INNER JOIN productos p ON dv.producto_id = p.id
      LEFT JOIN lotes l ON dv.lote_id = l.id
      WHERE dv.producto_id = ? AND v.activo = 1
      ORDER BY v.fecha_venta DESC
      LIMIT ?
    ''', [productoId, limite]);

    return resultado.map((fila) {
      final filaProcessada = Map<String, dynamic>.from(fila);

      filaProcessada['cantidad'] =
          (fila['cantidad'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['precio_unitario'] =
          (fila['precio_unitario'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['subtotal_item'] =
          (fila['subtotal_item'] as num?)?.toDouble() ?? 0.0;

      return filaProcessada;
    }).toList();
  }

  Future<List<Map<String, dynamic>>> obtenerInventarioDespuesDeVentas() async {
    final bd = await baseDatos;

    final resultado = await bd.rawQuery('''
      SELECT 
        p.id,
        p.nombre,
        p.stock_minimo,
        COALESCE(SUM(l.cantidad_actual), 0) as stock_actual,
        COALESCE(total_vendido.cantidad_vendida, 0) as total_vendido_mes,
        CASE 
          WHEN COALESCE(SUM(l.cantidad_actual), 0) <= p.stock_minimo THEN 1
          ELSE 0
        END as requiere_restock
      FROM productos p
      LEFT JOIN lotes l ON p.id = l.producto_id AND l.activo = 1
      LEFT JOIN (
        SELECT 
          dv.producto_id,
          SUM(dv.cantidad) as cantidad_vendida
        FROM detalle_ventas dv
        INNER JOIN ventas v ON dv.venta_id = v.id
        WHERE v.activo = 1 
          AND DATE(v.fecha_venta) >= DATE('now', 'localtime', 'start of month')
        GROUP BY dv.producto_id
      ) total_vendido ON p.id = total_vendido.producto_id
      WHERE p.activo = 1
      GROUP BY p.id, p.nombre, p.stock_minimo
      ORDER BY stock_actual ASC, p.nombre ASC
    ''');

    return resultado.map((fila) {
      final filaProcessada = Map<String, dynamic>.from(fila);

      filaProcessada['stock_minimo'] =
          (fila['stock_minimo'] as num?)?.toInt() ?? 0;
      filaProcessada['stock_actual'] =
          (fila['stock_actual'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['total_vendido_mes'] =
          (fila['total_vendido_mes'] as num?)?.toDouble() ?? 0.0;
      filaProcessada['requiere_restock'] =
          ((fila['requiere_restock'] as num?)?.toInt() ?? 0) == 1;

      return filaProcessada;
    }).toList();
  }
}
