// lib/app.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'core/constants/colores_app.dart';
import 'core/widgets/scaffold_principal.dart';
import 'features/dashboard/screens/pantalla_panel.dart';
import 'features/products/screens/pantalla_lista_productos.dart';
import 'features/products/models/producto.dart';
import 'features/products/providers/proveedor_productos.dart';
import 'features/inventory/screens/pantalla_agregar_lote.dart';
import 'features/inventory/screens/pantalla_inventario.dart';
import 'features/inventory/providers/proveedor_inventario.dart';
import 'features/sales/screens/pantalla_historial_ventas.dart';
import 'features/sales/providers/proveedor_historial_ventas.dart';
import 'core/providers/proveedor_idioma.dart';

import 'features/products/screens/pantalla_agregar_producto.dart'
    as pantalla_agregar;
import 'features/products/screens/pantalla_editar_producto.dart'
    as pantalla_editar;

class AplicacionTiendaControl extends StatelessWidget {
  const AplicacionTiendaControl({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProveedorIdioma>(
      builder: (context, proveedorIdioma, child) {
        return MaterialApp.router(
          title: 'Mi Inventario',
          debugShowCheckedModeBanner: false,
          theme: _construirTema(),
          routerConfig: _enrutador,
          locale: Locale(proveedorIdioma.idiomaActual),
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.0),
              ),
              child: child!,
            );
          },
        );
      },
    );
  }

  ThemeData _construirTema() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ColoresApp.principal,
        brightness: Brightness.light,
        surface: ColoresApp.fondo,
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: ColoresApp.textoPrincipal,
        ),
        displayMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: ColoresApp.textoPrincipal,
        ),
        displaySmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: ColoresApp.textoPrincipal,
        ),
        headlineMedium: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: ColoresApp.textoPrincipal,
        ),
        titleLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: ColoresApp.textoPrincipal,
        ),
        bodyLarge: TextStyle(
          fontSize: 14,
          color: ColoresApp.textoPrincipal,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: ColoresApp.textoPrincipal,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: ColoresApp.textoPrincipal,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: ColoresApp.principal,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ColoresApp.principal,
          foregroundColor: Colors.white,
          elevation: 2,
          minimumSize: const Size(100, 44),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 10,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ColoresApp.principal,
          side: const BorderSide(color: ColoresApp.principal, width: 1.5),
          minimumSize: const Size(100, 44),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 10,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ColoresApp.superficieClara,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: ColoresApp.borde),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: ColoresApp.borde),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: ColoresApp.principal, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: ColoresApp.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        labelStyle: const TextStyle(
          fontSize: 14,
          color: ColoresApp.textoSecundario,
        ),
        hintStyle: const TextStyle(
          fontSize: 14,
          color: ColoresApp.textoTerciario,
        ),
      ),
      cardTheme: const CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        color: ColoresApp.fondoTarjeta,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: ColoresApp.principal,
        foregroundColor: Colors.white,
        elevation: 6,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: ColoresApp.superficie,
        selectedColor: ColoresApp.principal.withOpacity(0.2),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        labelStyle: const TextStyle(
          color: ColoresApp.textoPrincipal,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: ColoresApp.textoPrincipal,
        contentTextStyle: TextStyle(color: Colors.white, fontSize: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
          ),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        dense: true,
        titleTextStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: ColoresApp.textoPrincipal,
        ),
        subtitleTextStyle: TextStyle(
          fontSize: 12,
          color: ColoresApp.textoSecundario,
        ),
      ),
      dialogTheme: const DialogThemeData(
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: ColoresApp.textoPrincipal,
        ),
        contentTextStyle: TextStyle(
          fontSize: 14,
          color: ColoresApp.textoPrincipal,
          height: 1.4,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
    );
  }
}

final GoRouter _enrutador = GoRouter(
  initialLocation: '/panel',
  debugLogDiagnostics: false,
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        String ubicacionActual = state.uri.path;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _asegurarProveedoresInicializados(context);
        });

        return ScaffoldPrincipal(
          ubicacion: ubicacionActual,
          child: child,
        );
      },
      routes: [
        GoRoute(
          path: '/',
          redirect: (context, state) => '/panel',
        ),
        GoRoute(
          path: '/panel',
          name: 'panel',
          builder: (context, state) => const PantallaPanel(),
        ),
        GoRoute(
          path: '/productos',
          name: 'productos',
          builder: (context, state) => const PantallaListaProductos(),
        ),
        GoRoute(
          path: '/inventario',
          name: 'inventario',
          builder: (context, state) => const PantallaInventario(),
        ),
        GoRoute(
          path: '/historial-ventas',
          name: 'historial-ventas',
          builder: (context, state) => const PantallaHistorialVentas(),
        ),
      ],
    ),
    GoRoute(
      path: '/agregar-producto',
      name: 'agregar-producto',
      builder: (context, state) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _asegurarProveedoresInicializados(context);
        });
        return const pantalla_agregar.PantallaAgregarProducto();
      },
    ),
    GoRoute(
      path: '/editar-producto/:id',
      name: 'editar-producto',
      builder: (context, state) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _asegurarProveedoresInicializados(context);
        });

        final idProducto = int.tryParse(state.pathParameters['id'] ?? '');
        if (idProducto == null) {
          return const _PantallaError(error: 'ID de producto inválido');
        }

        final proveedorProductos = context.read<ProveedorProductos>();
        final producto = proveedorProductos.productos
            .where((p) => p.id == idProducto)
            .firstOrNull;

        if (producto == null) {
          return const _PantallaError(error: 'Producto no encontrado');
        }

        return pantalla_editar.PantallaEditarProducto(producto: producto);
      },
    ),
    GoRoute(
      path: '/agregar-lote',
      name: 'agregar-lote',
      builder: (context, state) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _asegurarProveedoresInicializados(context);
        });

        final producto = state.extra as Producto?;
        return PantallaAgregarLote(productoPreseleccionado: producto);
      },
    ),
  ],
  errorBuilder: (context, state) => _PantallaError(
    error: state.error?.toString() ?? 'Página no encontrada',
  ),
);

void _asegurarProveedoresInicializados(BuildContext context) {
  try {
    final proveedorProductos = context.read<ProveedorProductos>();
    final proveedorInventario = context.read<ProveedorInventario>();
    final proveedorHistorialVentas = context.read<ProveedorHistorialVentas>();

    if (!proveedorProductos.estaInicializado) {
      proveedorProductos.inicializarSiEsNecesario();
    }

    if (!proveedorInventario.estaInicializado) {
      proveedorInventario.inicializarSiEsNecesario();
    }

    if (!proveedorHistorialVentas.estaInicializado) {
      proveedorHistorialVentas.inicializar();
    }
  } catch (e) {
    print('Error al inicializar proveedores: $e');
  }
}

class _PantallaError extends StatelessWidget {
  final String error;

  const _PantallaError({
    this.error = 'Página no encontrada',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
        backgroundColor: ColoresApp.error,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: ColoresApp.error.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline,
                  size: 56,
                  color: ColoresApp.error,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Oops! Algo salió mal',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.textoPrincipal,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                error,
                style: const TextStyle(
                  fontSize: 14,
                  color: ColoresApp.textoSecundario,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        } else {
                          context.go('/panel');
                        }
                      },
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: const Text('Volver'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => context.go('/panel'),
                      icon: const Icon(Icons.home, size: 18),
                      label: const Text('Inicio'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
