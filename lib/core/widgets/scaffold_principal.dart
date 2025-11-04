// lib/core/widgets/scaffold_principal.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../constants/colores_app.dart';
import '../constants/tamanos_app.dart';
import '../../features/products/providers/proveedor_productos.dart';
import '../../features/inventory/providers/proveedor_inventario.dart';

class ScaffoldPrincipal extends StatefulWidget {
  final Widget child;
  final String ubicacion;

  const ScaffoldPrincipal({
    super.key,
    required this.child,
    required this.ubicacion,
  });

  @override
  State<ScaffoldPrincipal> createState() => _EstadoScaffoldPrincipal();
}

class _EstadoScaffoldPrincipal extends State<ScaffoldPrincipal> {
  String _ubicacionAnterior = '';

  int _obtenerIndiceActual() {
    if (widget.ubicacion.startsWith('/panel') || widget.ubicacion == '/') {
      return 0;
    } else if (widget.ubicacion.startsWith('/productos')) {
      return 1;
    } else if (widget.ubicacion.startsWith('/inventario')) {
      return 2;
    } else if (widget.ubicacion.startsWith('/historial-ventas')) {
      return 3;
    }
    return 0;
  }

  void _alTocarItem(int indice) {
    _ubicacionAnterior = widget.ubicacion;

    switch (indice) {
      case 0:
        context.go('/panel');
        _refrescarProveedoresSiEsNecesario('/panel');
        break;
      case 1:
        context.go('/productos');
        break;
      case 2:
        context.go('/inventario');
        break;
      case 3:
        context.go('/historial-ventas');
        break;
    }
  }

  void _refrescarProveedoresSiEsNecesario(String nuevaUbicacion) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && nuevaUbicacion.startsWith('/panel')) {
        if (_ubicacionAnterior.startsWith('/productos') ||
            _ubicacionAnterior.startsWith('/agregar-producto') ||
            _ubicacionAnterior.startsWith('/inventario') ||
            _ubicacionAnterior.startsWith('/agregar-lote')) {
          print('🔄 Auto-refrescando datos después de cambios...');

          final proveedorProductos = context.read<ProveedorProductos>();
          final proveedorInventario = context.read<ProveedorInventario>();

          proveedorProductos.actualizar();
          proveedorInventario.refrescar();
        }
      }
    });
  }

  @override
  void didUpdateWidget(ScaffoldPrincipal widgetAnterior) {
    super.didUpdateWidget(widgetAnterior);

    if (widgetAnterior.ubicacion != widget.ubicacion) {
      _refrescarProveedoresSiEsNecesario(widget.ubicacion);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: _construirNavegacionInferior(context),
      floatingActionButton: _construirBotonFlotante(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _construirNavegacionInferior(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          height: 60,
          margin: const EdgeInsets.only(
            left: 12,
            right: 12,
            top: 6,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _ItemNavegacionCompacto(
                icono: widget.ubicacion == '/panel'
                    ? Icons.dashboard
                    : Icons.dashboard_outlined,
                etiqueta: 'Inicio',
                estaSeleccionado: widget.ubicacion == '/panel',
                alTocar: () => _alTocarItem(0),
              ),
              _ItemNavegacionCompacto(
                icono: widget.ubicacion.startsWith('/productos')
                    ? Icons.inventory_2
                    : Icons.inventory_2_outlined,
                etiqueta: 'Productos',
                estaSeleccionado: widget.ubicacion.startsWith('/productos'),
                alTocar: () => _alTocarItem(1),
              ),
              const SizedBox(width: 50),
              _ItemNavegacionCompacto(
                icono: widget.ubicacion.startsWith('/inventario')
                    ? Icons.warehouse
                    : Icons.warehouse_outlined,
                etiqueta: 'Inventario',
                estaSeleccionado: widget.ubicacion.startsWith('/inventario'),
                alTocar: () => _alTocarItem(2),
              ),
              _ItemNavegacionCompacto(
                icono: widget.ubicacion.startsWith('/historial-ventas')
                    ? Icons.receipt_long
                    : Icons.receipt_long_outlined,
                etiqueta: 'Mas',
                estaSeleccionado:
                    widget.ubicacion.startsWith('/historial-ventas'),
                alTocar: () => _mostrarMenuMas(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirBotonFlotante(BuildContext context) {
    final rellenoInferior = MediaQuery.of(context).viewPadding.bottom;

    return Container(
      margin: EdgeInsets.only(
        bottom: rellenoInferior > 0 ? rellenoInferior + 4 : 10,
      ),
      child: FloatingActionButton(
        onPressed: () => _mostrarModalAccionesRapidas(context),
        backgroundColor: ColoresApp.principal,
        foregroundColor: Colors.white,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  void _mostrarMenuMas(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ColoresApp.textoTerciario,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Mas Opciones',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ColoresApp.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 20),
                _ItemMenuMas(
                  icono: Icons.receipt_long,
                  titulo: 'Historial de Ventas',
                  subtitulo: 'Ver todas las ventas registradas',
                  color: ColoresApp.exitoso,
                  alTocar: () {
                    Navigator.pop(context);
                    context.go('/historial-ventas');
                  },
                ),
                const SizedBox(height: 12),
                _ItemMenuMas(
                  icono: Icons.settings,
                  titulo: 'Configuracion',
                  subtitulo: 'Ajustes de la aplicacion',
                  color: ColoresApp.textoSecundario,
                  alTocar: () {
                    Navigator.pop(context);
                    _mostrarDialogoConfiguracion(context);
                  },
                ),
                const SizedBox(height: 12),
                _ItemMenuMas(
                  icono: Icons.analytics,
                  titulo: 'Reportes',
                  subtitulo: 'Analisis y estadisticas',
                  color: ColoresApp.informacion,
                  alTocar: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Reportes proximamente'),
                        backgroundColor: ColoresApp.informacion,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _ItemMenuMas(
                  icono: Icons.info_outline,
                  titulo: 'Acerca de',
                  subtitulo: 'Informacion de la aplicacion',
                  color: ColoresApp.textoSecundario,
                  alTocar: () {
                    Navigator.pop(context);
                    _mostrarDialogoAcercaDe(context);
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _mostrarModalAccionesRapidas(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: ColoresApp.textoTerciario,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Acciones Rapidas',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ColoresApp.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _TarjetaAccionRapida(
                        icono: Icons.point_of_sale,
                        titulo: 'Venta Rapida',
                        subtitulo: 'Registrar nueva venta',
                        color: ColoresApp.exitoso,
                        alTocar: () {
                          Navigator.pop(context);
                          _mostrarVentaRapidaProximamente(context);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TarjetaAccionRapida(
                        icono: Icons.add_circle,
                        titulo: 'Agregar Producto',
                        subtitulo: 'Nuevo producto',
                        color: ColoresApp.principal,
                        alTocar: () {
                          Navigator.pop(context);
                          context.go('/agregar-producto');
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _TarjetaAccionRapida(
                        icono: Icons.inventory,
                        titulo: 'Agregar Stock',
                        subtitulo: 'Nuevo lote',
                        color: ColoresApp.acento,
                        alTocar: () {
                          Navigator.pop(context);
                          _navegarAAgregarLote(context);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _TarjetaAccionRapida(
                        icono: Icons.receipt_long,
                        titulo: 'Ver Ventas',
                        subtitulo: 'Historial completo',
                        color: ColoresApp.advertencia,
                        alTocar: () {
                          Navigator.pop(context);
                          context.go('/historial-ventas');
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _mostrarVentaRapidaProximamente(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.point_of_sale, color: ColoresApp.exitoso, size: 28),
            SizedBox(width: 12),
            Text('Venta Rapida'),
          ],
        ),
        content: const Text(
          'La funcionalidad de venta rapida estara disponible proximamente.\n\n'
          'Por ahora puedes ver el historial de ventas y gestionar tu inventario.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/historial-ventas');
            },
            child: const Text('Ver Historial'),
          ),
        ],
      ),
    );
  }

  void _navegarAAgregarLote(BuildContext context) {
    try {
      final proveedorProductos = context.read<ProveedorProductos>();

      if (proveedorProductos.productos.isEmpty) {
        _mostrarDialogoSinProductos(context);
      } else {
        context.go('/agregar-lote');
      }
    } catch (e) {
      print('Error accediendo a ProveedorProductos: $e');
      _mostrarDialogoSinProductos(context);
    }
  }

  void _mostrarDialogoSinProductos(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: ColoresApp.advertencia, size: 28),
            SizedBox(width: 12),
            Expanded(
              child: Text('No hay productos registrados'),
            ),
          ],
        ),
        content: const Text(
          'Para agregar un lote, primero debes registrar al menos un producto.\n\n'
          'Que te gustaria hacer?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/agregar-producto');
            },
            child: const Text('Agregar Producto'),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoConfiguracion(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configuracion'),
        content: const Text('Configuraciones proximamente disponibles.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoAcercaDe(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.inventory_2, color: ColoresApp.principal, size: 28),
            SizedBox(width: 10),
            Flexible(child: Text('Mi Inventario')),
          ],
        ),
        content: const Text(
          'Aplicacion para gestion de inventario y control de stock.\n\n'
          'Version 1.0.0\n\n'
          'Disenada especialmente para facilitar el control y seguimiento de productos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class _ItemMenuMas extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String subtitulo;
  final Color color;
  final VoidCallback alTocar;

  const _ItemMenuMas({
    required this.icono,
    required this.titulo,
    required this.subtitulo,
    required this.color,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: alTocar,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: ColoresApp.borde),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icono, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: ColoresApp.textoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitulo,
                    style: const TextStyle(
                      fontSize: 12,
                      color: ColoresApp.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: ColoresApp.textoSecundario,
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemNavegacionCompacto extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final bool estaSeleccionado;
  final VoidCallback alTocar;

  const _ItemNavegacionCompacto({
    required this.icono,
    required this.etiqueta,
    required this.estaSeleccionado,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: alTocar,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icono,
              size: 22,
              color: estaSeleccionado
                  ? ColoresApp.principal
                  : ColoresApp.textoSecundario,
            ),
            const SizedBox(height: 2),
            Text(
              etiqueta,
              style: TextStyle(
                fontSize: 10,
                fontWeight:
                    estaSeleccionado ? FontWeight.w600 : FontWeight.normal,
                color: estaSeleccionado
                    ? ColoresApp.principal
                    : ColoresApp.textoSecundario,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaAccionRapida extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String subtitulo;
  final Color color;
  final VoidCallback alTocar;

  const _TarjetaAccionRapida({
    required this.icono,
    required this.titulo,
    required this.subtitulo,
    required this.color,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: alTocar,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          border: Border.all(color: color.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icono, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              titulo,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitulo,
              style: const TextStyle(
                fontSize: 10,
                color: ColoresApp.textoSecundario,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
