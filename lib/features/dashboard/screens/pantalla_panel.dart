// lib/features/dashboard/screens/pantalla_panel.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../providers/proveedor_panel.dart';
import '../models/estadisticas_panel.dart';
import '../widgets/tarjeta_estadisticas.dart';
import '../widgets/acciones_rapidas.dart';
import '../widgets/ventas_recientes.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/constants/tamanos_app.dart';
import '../../../core/providers/proveedor_idioma.dart';
import '../../../core/providers/proveedor_moneda.dart';
import '../../../core/widgets/selector_idioma.dart';
import '../../../core/widgets/selector_moneda.dart';

class PantallaPanel extends StatefulWidget {
  const PantallaPanel({super.key});

  @override
  State<PantallaPanel> createState() => _EstadoPantallaPanel();
}

class _EstadoPantallaPanel extends State<PantallaPanel> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProveedorPanel>().cargarDatosPanel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Selector<ProveedorIdioma, String>(
      selector: (_, proveedor) => proveedor.idiomaActual,
      builder: (context, idiomaActual, child) {
        final proveedorIdioma = context.read<ProveedorIdioma>();

        return Scaffold(
          backgroundColor: ColoresApp.fondo,
          appBar: AppBar(
            title: Text(proveedorIdioma.traducir('panel')),
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh, size: TamanosApp.iconoLarge),
                onPressed: () {
                  context.read<ProveedorPanel>().actualizar();
                },
              ),
              IconButton(
                icon: const Icon(Icons.notifications,
                    size: TamanosApp.iconoLarge),
                onPressed: () =>
                    _mostrarNotificaciones(context, proveedorIdioma),
              ),
            ],
          ),
          body: _CuerpoPanel(proveedorIdioma: proveedorIdioma),
        );
      },
    );
  }

  void _mostrarNotificaciones(
      BuildContext context, ProveedorIdioma proveedorIdioma) {
    final proveedor = context.read<ProveedorPanel>();

    showModalBottomSheet(
      context: context,
      builder: (context) => _HojaNotificaciones(
        proveedorIdioma: proveedorIdioma,
        proveedorPanel: proveedor,
      ),
    );
  }
}

class _CuerpoPanel extends StatelessWidget {
  final ProveedorIdioma proveedorIdioma;

  const _CuerpoPanel({
    required this.proveedorIdioma,
  });

  @override
  Widget build(BuildContext context) {
    return Selector<ProveedorPanel,
        ({bool estaCargando, String? error, EstadisticasPanel? estadisticas})>(
      selector: (_, proveedor) => (
        estaCargando: proveedor.estaCargando,
        error: proveedor.error,
        estadisticas: proveedor.estadisticas,
      ),
      builder: (context, datos, child) {
        if (datos.estaCargando) {
          return _WidgetCarga(proveedorIdioma: proveedorIdioma);
        }

        if (datos.error != null) {
          return _WidgetError(
            error: datos.error!,
            proveedorIdioma: proveedorIdioma,
          );
        }

        final estadisticas = datos.estadisticas;
        if (estadisticas == null) {
          return _WidgetSinDatos(proveedorIdioma: proveedorIdioma);
        }

        return RefreshIndicator(
          onRefresh: context.read<ProveedorPanel>().actualizar,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(TamanosApp.paddingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TarjetaSaludo(proveedorIdioma: proveedorIdioma),
                    const SizedBox(height: TamanosApp.espaciadoSeccion),
                    _SeccionConfiguracion(),
                    const SizedBox(height: TamanosApp.espaciadoSeccion),
                    _SeccionEstadisticas(
                        estadisticas: estadisticas,
                        proveedorIdioma: proveedorIdioma),
                    const SizedBox(height: TamanosApp.espaciadoSeccion),
                    WidgetAccionesRapidas(proveedorIdioma: proveedorIdioma),
                    const SizedBox(height: TamanosApp.espaciadoSeccion),
                    WidgetVentasRecientes(
                      ventasRecientes: estadisticas.ventasRecientes,
                      proveedorIdioma: proveedorIdioma,
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SeccionConfiguracion extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final anchoPanel = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Configuración',
          style: TextStyle(
            fontSize: TamanosApp.textoLarge,
            fontWeight: FontWeight.bold,
            color: ColoresApp.textoPrincipal,
          ),
        ),
        const SizedBox(height: TamanosApp.paddingSmall),
        anchoPanel > 400 ? _construirLayoutFila() : _construirLayoutColumna(),
      ],
    );
  }

  Widget _construirLayoutFila() {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Expanded(
            flex: 1,
            child: SelectorIdioma(),
          ),
          const SizedBox(width: 8),
          const Expanded(
            flex: 1,
            child: SelectorMoneda(),
          ),
        ],
      ),
    );
  }

  Widget _construirLayoutColumna() {
    return Column(
      children: [
        const SizedBox(
          width: double.infinity,
          child: SelectorIdioma(),
        ),
        const SizedBox(height: 8),
        const SizedBox(
          width: double.infinity,
          child: SelectorMoneda(),
        ),
      ],
    );
  }
}

class _WidgetCarga extends StatelessWidget {
  final ProveedorIdioma proveedorIdioma;

  const _WidgetCarga({
    required this.proveedorIdioma,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            strokeWidth: 6,
            color: ColoresApp.principal,
          ),
          const SizedBox(height: TamanosApp.paddingMedium),
          Text(
            proveedorIdioma.traducir('cargando_datos'),
            style: const TextStyle(
              fontSize: TamanosApp.textoLarge,
              color: ColoresApp.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }
}

class _WidgetError extends StatelessWidget {
  final String error;
  final ProveedorIdioma proveedorIdioma;

  const _WidgetError({
    required this.error,
    required this.proveedorIdioma,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(TamanosApp.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: TamanosApp.iconoExtraExtraLarge,
              color: ColoresApp.error,
            ),
            const SizedBox(height: TamanosApp.paddingMedium),
            Text(
              proveedorIdioma.traducir('error_cargar_datos'),
              style: const TextStyle(
                fontSize: TamanosApp.textoExtraLarge,
                fontWeight: FontWeight.bold,
                color: ColoresApp.textoPrincipal,
              ),
            ),
            const SizedBox(height: TamanosApp.paddingSmall),
            Text(
              error,
              style: const TextStyle(
                fontSize: TamanosApp.textoMedium,
                color: ColoresApp.textoSecundario,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: TamanosApp.paddingLarge),
            ElevatedButton.icon(
              onPressed: () => context.read<ProveedorPanel>().actualizar(),
              icon: const Icon(Icons.refresh),
              label: Text(proveedorIdioma.traducir('reintentar')),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColoresApp.principal,
                foregroundColor: ColoresApp.textoEnPrincipal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WidgetSinDatos extends StatelessWidget {
  final ProveedorIdioma proveedorIdioma;

  const _WidgetSinDatos({
    required this.proveedorIdioma,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.analytics_outlined,
            size: TamanosApp.iconoExtraExtraLarge,
            color: ColoresApp.textoTerciario,
          ),
          const SizedBox(height: TamanosApp.paddingMedium),
          Text(
            proveedorIdioma.traducir('sin_datos_disponibles'),
            style: const TextStyle(
              fontSize: TamanosApp.textoExtraLarge,
              fontWeight: FontWeight.bold,
              color: ColoresApp.textoSecundario,
            ),
          ),
          const SizedBox(height: TamanosApp.paddingSmall),
          Text(
            proveedorIdioma.traducir('intentar_actualizar'),
            style: const TextStyle(
              fontSize: TamanosApp.textoMedium,
              color: ColoresApp.textoTerciario,
            ),
          ),
          const SizedBox(height: TamanosApp.paddingLarge),
          ElevatedButton.icon(
            onPressed: () => context.read<ProveedorPanel>().forzarRecarga(),
            icon: const Icon(Icons.refresh),
            label: Text(proveedorIdioma.traducir('recargar')),
            style: ElevatedButton.styleFrom(
              backgroundColor: ColoresApp.principal,
              foregroundColor: ColoresApp.textoEnPrincipal,
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaSaludo extends StatelessWidget {
  final ProveedorIdioma proveedorIdioma;

  const _TarjetaSaludo({
    required this.proveedorIdioma,
  });

  @override
  Widget build(BuildContext context) {
    final hora = DateTime.now().hour;
    String claveSaludo;

    if (hora < 12) {
      claveSaludo = 'buenos_dias';
    } else if (hora < 18) {
      claveSaludo = 'buenas_tardes';
    } else {
      claveSaludo = 'buenas_noches';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(TamanosApp.paddingMedium),
        child: Row(
          children: [
            Icon(
              _obtenerIconoSaludo(hora),
              size: TamanosApp.iconoLarge,
              color: ColoresApp.principal,
            ),
            const SizedBox(width: TamanosApp.paddingSmall),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    proveedorIdioma.traducir(claveSaludo),
                    style: const TextStyle(
                      fontSize: TamanosApp.textoLarge,
                      fontWeight: FontWeight.bold,
                      color: ColoresApp.textoPrincipal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    DateFormat('EEEE, d MMMM yyyy').format(DateTime.now()),
                    style: const TextStyle(
                      fontSize: TamanosApp.textoMedium,
                      color: ColoresApp.textoSecundario,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _obtenerIconoSaludo(int hora) {
    if (hora < 12) return Icons.wb_sunny;
    if (hora < 18) return Icons.wb_sunny_outlined;
    return Icons.nights_stay;
  }
}

class _SeccionEstadisticas extends StatelessWidget {
  final EstadisticasPanel estadisticas;
  final ProveedorIdioma proveedorIdioma;

  const _SeccionEstadisticas({
    required this.estadisticas,
    required this.proveedorIdioma,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          proveedorIdioma.traducir('resumen_hoy'),
          style: const TextStyle(
            fontSize: TamanosApp.textoLarge,
            fontWeight: FontWeight.bold,
            color: ColoresApp.textoPrincipal,
          ),
        ),
        const SizedBox(height: TamanosApp.paddingSmall),
        Consumer<ProveedorMoneda>(
          builder: (context, proveedorMoneda, child) {
            return Column(
              children: [
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: TarjetaEstadisticas(
                          titulo: proveedorIdioma.traducir('ventas_hoy'),
                          valor: proveedorMoneda
                              .formatearPrecio(estadisticas.ventasHoy),
                          icono: Icons.point_of_sale,
                          color: ColoresApp.exitoso,
                          subtitulo:
                              '${estadisticas.cantidadVentasHoy} ${proveedorIdioma.traducir('ventas')}',
                          alTocar: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Row(
                                  children: [
                                    Icon(Icons.info, color: Colors.white),
                                    SizedBox(width: 8),
                                    Text('Módulo de ventas próximamente'),
                                  ],
                                ),
                                backgroundColor: ColoresApp.informacion,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: TamanosApp.paddingSmall),
                      Expanded(
                        child: TarjetaEstadisticas(
                          titulo: proveedorIdioma.traducir('productos'),
                          valor: estadisticas.totalProductos.toString(),
                          icono: Icons.inventory_2,
                          color: ColoresApp.informacion,
                          subtitulo:
                              proveedorIdioma.traducir('productos_activos'),
                          alTocar: () => context.go('/productos'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: TamanosApp.paddingSmall),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: TarjetaEstadisticas(
                          titulo: proveedorIdioma.traducir('stock_bajo'),
                          valor: estadisticas.productosStockBajo.toString(),
                          icono: Icons.warning,
                          color: ColoresApp.advertencia,
                          subtitulo:
                              proveedorIdioma.traducir('requieren_atencion'),
                          alTocar: () => context.go('/inventario'),
                        ),
                      ),
                      const SizedBox(width: TamanosApp.paddingSmall),
                      Expanded(
                        child: TarjetaEstadisticas(
                          titulo: proveedorIdioma.traducir('reportes'),
                          valor: 'Ver',
                          icono: Icons.analytics,
                          color: ColoresApp.acento,
                          subtitulo:
                              proveedorIdioma.traducir('analisis_detallado'),
                          alTocar: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Row(
                                  children: [
                                    Icon(Icons.info, color: Colors.white),
                                    SizedBox(width: 8),
                                    Text('Módulo de reportes próximamente'),
                                  ],
                                ),
                                backgroundColor: ColoresApp.informacion,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _HojaNotificaciones extends StatelessWidget {
  final ProveedorIdioma proveedorIdioma;
  final ProveedorPanel proveedorPanel;

  const _HojaNotificaciones({
    required this.proveedorIdioma,
    required this.proveedorPanel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      padding: const EdgeInsets.all(TamanosApp.paddingLarge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                proveedorIdioma.traducir('notificaciones'),
                style: const TextStyle(
                  fontSize: TamanosApp.textoExtraLarge,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: TamanosApp.paddingMedium),
          if (proveedorPanel.tieneAlertas) ...[
            ListTile(
              leading: const Icon(Icons.warning, color: ColoresApp.advertencia),
              title: Text(proveedorIdioma.traducir('stock_bajo')),
              subtitle: Text(proveedorPanel.mensajeAlerta),
              onTap: () {
                Navigator.pop(context);
                context.go('/inventario');
              },
            ),
          ],
          ListTile(
            leading: const Icon(Icons.check_circle, color: ColoresApp.exitoso),
            title: Text(proveedorIdioma.traducir('sistema_funcionando')),
            subtitle: Text(proveedorIdioma.traducir('tienda_lista')),
          ),
          const SizedBox(height: TamanosApp.paddingLarge),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(proveedorIdioma.traducir('cerrar')),
            ),
          ),
        ],
      ),
    );
  }
}
