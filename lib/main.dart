// lib/main.dart - COMPLETAMENTE EN ESPAÑOL
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'features/products/providers/proveedor_productos.dart';
import 'features/inventory/providers/proveedor_inventario.dart';
import 'features/dashboard/providers/proveedor_panel.dart';
import 'features/sales/providers/proveedor_venta_rapida.dart';
import 'features/sales/providers/proveedor_historial_ventas.dart';
import 'core/providers/proveedor_idioma.dart';
import 'core/providers/proveedor_moneda.dart';
import 'core/database/ayudante_base_datos.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final ayudanteBaseDatos = AyudanteBaseDatos();
  try {
    await ayudanteBaseDatos.baseDatos;
    print('✅ Base de datos inicializada correctamente');

    final fueReparada = await ayudanteBaseDatos.verificarYRepararBaseDatos();
    if (fueReparada) {
      print('🔧 Base de datos reparada exitosamente');
    }
  } catch (e) {
    print('❌ Error inicializando base de datos: $e');
  }

  runApp(const MiAplicacion());
}

class MiAplicacion extends StatelessWidget {
  const MiAplicacion({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProveedorIdioma(),
          lazy: false,
        ),
        ChangeNotifierProvider(
          create: (_) => ProveedorMoneda(),
          lazy: false,
        ),
        ChangeNotifierProvider(
          create: (_) => ProveedorProductos(),
          lazy: true,
        ),
        ChangeNotifierProvider(
          create: (_) => ProveedorInventario(),
          lazy: true,
        ),
        ChangeNotifierProvider(
          create: (_) => ProveedorVentaRapida(),
          lazy: true,
        ),
        ChangeNotifierProvider(
          create: (_) => ProveedorHistorialVentas(),
          lazy: true,
        ),
        ChangeNotifierProvider(
          create: (_) => ProveedorPanel(),
          lazy: true,
        ),
      ],
      child: const AplicacionTiendaControl(),
    );
  }
}
