// lib/features/sales/screens/pantalla_historial_ventas.dart - VERSIÓN OPTIMIZADA
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/proveedor_historial_ventas.dart';
import '../models/venta.dart';
import '../models/extensiones_venta.dart';
import '../models/metodo_pago.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/constants/tamanos_app.dart';
import '../../../core/providers/proveedor_idioma.dart';
import '../../../core/widgets/widget_carga.dart';
import '../../../core/database/ayudante_base_datos.dart';

class PantallaHistorialVentas extends StatefulWidget {
  const PantallaHistorialVentas({super.key});

  @override
  State<PantallaHistorialVentas> createState() =>
      _PantallaHistorialVentasState();
}

class _PantallaHistorialVentasState extends State<PantallaHistorialVentas> {
  final TextEditingController _controladorBusqueda = TextEditingController();
  final AyudanteBaseDatos _ayudanteDB = AyudanteBaseDatos();
  bool _mostrarEstadisticas = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _inicializarDatos();
    });
  }

  void _inicializarDatos() async {
    try {
      final proveedor = context.read<ProveedorHistorialVentas>();
      if (!proveedor.estaInicializado) {
        await proveedor.inicializar();
      }
    } catch (e) {
      print('Error inicializando datos de ventas: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProveedorHistorialVentas>(
      builder: (context, proveedor, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF2F2F7),
          body: CustomScrollView(
            slivers: [
              _construirSliverAppBar(proveedor),
              if (proveedor.estaCargando && !proveedor.tieneVentas)
                const SliverFillRemaining(
                  child: Center(child: WidgetCarga()),
                )
              else if (proveedor.error != null)
                SliverFillRemaining(
                  child: _construirEstadoError(proveedor),
                )
              else ...[
                _construirSeccionFiltros(proveedor),
                if (proveedor.tieneVentas)
                  _construirSeccionEstadisticas(proveedor),
                _mostrarEstadisticas
                    ? _construirVistaEstadisticasDetalladas(proveedor)
                    : _construirVistaListaVentas(proveedor),
              ],
              const SliverPadding(
                padding: EdgeInsets.only(bottom: 100),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _construirSliverAppBar(ProveedorHistorialVentas proveedor) {
    return SliverAppBar(
      expandedHeight: 100,
      pinned: true,
      backgroundColor: ColoresApp.principal,
      foregroundColor: Colors.white,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        title: const Text(
          'Historial de Ventas',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.4,
          ),
        ),
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
        expandedTitleScale: 1.2,
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 8),
          child: IconButton(
            icon: const Icon(Icons.search_rounded, size: 24),
            onPressed: () => _mostrarModalBusqueda(proveedor),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(right: 8),
          child: IconButton(
            icon: Icon(
              _mostrarEstadisticas
                  ? Icons.list_rounded
                  : Icons.analytics_rounded,
              size: 24,
            ),
            onPressed: () =>
                setState(() => _mostrarEstadisticas = !_mostrarEstadisticas),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.only(right: 16),
          child: PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz_rounded, size: 24),
            onSelected: (valor) => _manejarAccionMenu(valor, proveedor),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            itemBuilder: (context) => [
              _construirElementoMenu(
                  Icons.download_rounded, 'Exportar CSV', 'exportar'),
              _construirElementoMenu(
                  Icons.mail_outline_rounded, 'Enviar Email', 'email'),
              _construirElementoMenu(
                  Icons.refresh_rounded, 'Actualizar', 'actualizar'),
            ],
          ),
        ),
      ],
    );
  }

  PopupMenuItem<String> _construirElementoMenu(
      IconData icono, String texto, String valor) {
    return PopupMenuItem(
      value: valor,
      child: Row(
        children: [
          Icon(icono, size: 20, color: ColoresApp.textoPrincipal),
          const SizedBox(width: 12),
          Text(texto, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  Widget _construirSeccionFiltros(ProveedorHistorialVentas proveedor) {
    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                'Filtros Rápidos',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ColoresApp.textoSecundario,
                  letterSpacing: -0.08,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _construirSegmentoFiltro(
                            'Hoy',
                            Icons.today_rounded,
                            () => proveedor.establecerFiltroRapido('hoy'),
                            estaActivo: proveedor.filtroActual == 'hoy',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _construirSegmentoFiltro(
                            'Semana',
                            Icons.view_week_rounded,
                            () => proveedor.establecerFiltroRapido('semana'),
                            estaActivo: proveedor.filtroActual == 'semana',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _construirSegmentoFiltro(
                            'Mes',
                            Icons.calendar_month_rounded,
                            () => proveedor.establecerFiltroRapido('mes'),
                            estaActivo: proveedor.filtroActual == 'mes',
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 0.5,
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    color: const Color(0xFFE5E5EA),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _construirBotonAccion(
                            'Filtros Avanzados',
                            Icons.tune_rounded,
                            () => _mostrarFiltrosAvanzados(proveedor),
                          ),
                        ),
                        const SizedBox(width: 12),
                        _construirBotonLimpiar(
                            () => proveedor.limpiarFiltros()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirSegmentoFiltro(
    String etiqueta,
    IconData icono,
    VoidCallback alPresionar, {
    bool estaActivo = false,
  }) {
    return GestureDetector(
      onTap: alPresionar,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: estaActivo ? ColoresApp.principal : const Color(0xFFF2F2F7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              icono,
              size: 20,
              color: estaActivo ? Colors.white : ColoresApp.textoPrincipal,
            ),
            const SizedBox(height: 4),
            Text(
              etiqueta,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: estaActivo ? Colors.white : ColoresApp.textoPrincipal,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirBotonAccion(
      String etiqueta, IconData icono, VoidCallback alPresionar) {
    return GestureDetector(
      onTap: alPresionar,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2F7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, size: 16, color: ColoresApp.principal),
            const SizedBox(width: 6),
            Text(
              etiqueta,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: ColoresApp.principal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirBotonLimpiar(VoidCallback alPresionar) {
    return GestureDetector(
      onTap: alPresionar,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: ColoresApp.error.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          Icons.clear_rounded,
          size: 20,
          color: ColoresApp.error,
        ),
      ),
    );
  }

  Widget _construirSeccionEstadisticas(ProveedorHistorialVentas proveedor) {
    if (_mostrarEstadisticas)
      return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                'Resumen',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ColoresApp.textoSecundario,
                  letterSpacing: -0.08,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: _construirTarjetaEstadistica(
                        'Total Ventas',
                        '${proveedor.totalConteoVentas}',
                        Icons.receipt_long_rounded,
                        ColoresApp.principal,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 50,
                      color: const Color(0xFFE5E5EA),
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    Expanded(
                      child: _construirTarjetaEstadistica(
                        'Ingresos',
                        'S/ ${proveedor.totalMontoVentas.toStringAsFixed(2)}',
                        Icons.trending_up_rounded,
                        ColoresApp.exitoso,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 50,
                      color: const Color(0xFFE5E5EA),
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    Expanded(
                      child: _construirTarjetaEstadistica(
                        'Hoy',
                        '${proveedor.ventasDeHoy.length}',
                        Icons.today_rounded,
                        ColoresApp.informacion,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirTarjetaEstadistica(
      String etiqueta, String valor, IconData icono, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icono, color: color, size: 22),
        ),
        const SizedBox(height: 8),
        Text(
          valor,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          etiqueta,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: ColoresApp.textoSecundario,
            letterSpacing: -0.2,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _construirVistaListaVentas(ProveedorHistorialVentas proveedor) {
    if (!proveedor.tieneVentas) {
      return SliverFillRemaining(
        child: _construirEstadoVacio(proveedor),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, indice) {
            final venta = proveedor.ventas[indice];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _construirTarjetaVenta(venta, proveedor),
            );
          },
          childCount: proveedor.ventas.length,
        ),
      ),
    );
  }

  Widget _construirTarjetaVenta(
      Venta venta, ProveedorHistorialVentas proveedor) {
    return GestureDetector(
      onTap: () => _mostrarDetallesVenta(venta, proveedor),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          venta.numeroVenta,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: ColoresApp.principal,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${venta.fechaFormateada} • ${venta.horaFormateada}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: ColoresApp.textoSecundario,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _obtenerColorEstado(venta).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      venta.estaActivo ? 'Activa' : 'Anulada',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _obtenerColorEstado(venta),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _construirPillInformacion(
                      'Total',
                      venta.totalFormateado,
                      ColoresApp.exitoso,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _construirPillInformacion(
                      'Método',
                      '${venta.metodoPago.icono} ${venta.metodoPago.nombreMostrar}',
                      ColoresApp.informacion,
                    ),
                  ),
                ],
              ),
              if (venta.cliente != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.person_rounded,
                        color: ColoresApp.principal,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Cliente: ${venta.cliente}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: ColoresApp.principal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirPillInformacion(String etiqueta, String valor, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiqueta,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: ColoresApp.textoSecundario,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            valor,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: color,
              letterSpacing: -0.3,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _construirEstadoVacio(ProveedorHistorialVentas proveedor) {
    final tieneFiltros = proveedor.tieneFiltrosAplicados;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: ColoresApp.principal.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                tieneFiltros
                    ? Icons.search_off_rounded
                    : Icons.receipt_long_rounded,
                size: 60,
                color: ColoresApp.principal,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              tieneFiltros ? 'Sin Resultados' : '¡Comienza a Vender!',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: ColoresApp.textoPrincipal,
                letterSpacing: -0.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              tieneFiltros
                  ? 'No encontramos ventas que coincidan con tus filtros. Prueba ajustando los criterios de búsqueda.'
                  : 'Cuando realices tu primera venta, aparecerá aquí en el historial junto con todos los detalles.',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w400,
                color: ColoresApp.textoSecundario,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            if (tieneFiltros)
              Container(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => proveedor.limpiarFiltros(),
                  icon: const Icon(Icons.clear_all_rounded, size: 20),
                  label: const Text(
                    'Limpiar Filtros',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.4,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColoresApp.principal,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _construirVistaEstadisticasDetalladas(
      ProveedorHistorialVentas proveedor) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          _construirTarjetaResumenFinanciero(proveedor),
          const SizedBox(height: 16),
          _construirTarjetaEstadisticasMetodosPago(proveedor),
          const SizedBox(height: 16),
          _construirTarjetaTopProductos(proveedor),
        ]),
      ),
    );
  }

  Widget _construirTarjetaResumenFinanciero(
      ProveedorHistorialVentas proveedor) {
    final resumen = proveedor.obtenerResumenFinanciero();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '💰 Resumen Financiero',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 20),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.2,
              children: [
                _construirTarjetaEstadistica(
                  'Total Ventas',
                  '${resumen['totalVentas']}',
                  Icons.receipt_long_rounded,
                  ColoresApp.principal,
                ),
                _construirTarjetaEstadistica(
                  'Ingresos',
                  'S/ ${(resumen['montoTotal'] as double).toStringAsFixed(2)}',
                  Icons.attach_money_rounded,
                  ColoresApp.exitoso,
                ),
                _construirTarjetaEstadistica(
                  'Promedio',
                  'S/ ${(resumen['ventaPromedio'] as double).toStringAsFixed(2)}',
                  Icons.trending_up_rounded,
                  ColoresApp.informacion,
                ),
                _construirTarjetaEstadistica(
                  'Mayor Venta',
                  'S/ ${(resumen['montoMejorVenta'] as double).toStringAsFixed(2)}',
                  Icons.star_rounded,
                  ColoresApp.advertencia,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirTarjetaEstadisticasMetodosPago(
      ProveedorHistorialVentas proveedor) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '💳 Métodos de Pago',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _ayudanteDB.obtenerEstadisticasMetodosPago(
                fechaInicio: proveedor.fechaInicioFiltro ??
                    DateTime.now().subtract(const Duration(days: 30)),
                fechaFin: proveedor.fechaFinFiltro ?? DateTime.now(),
              ),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                return Column(
                  children: snapshot.data!.map((estadistica) {
                    final metodo = estadistica['metodo_pago'] as String;
                    final cantidad =
                        estadistica['cantidad_transacciones'] as int;
                    final total = estadistica['total_ingresos'] as double;
                    final metodoPago = MetodoPago.desdeTexto(metodo);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F2F7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Text(
                            metodoPago.icono,
                            style: const TextStyle(fontSize: 24),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  metodoPago.nombreMostrar,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                Text(
                                  '$cantidad transacciones',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: ColoresApp.textoSecundario,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'S/ ${total.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: ColoresApp.exitoso,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirTarjetaTopProductos(ProveedorHistorialVentas proveedor) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🏆 Top Productos',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: proveedor.obtenerProductosMasVendidos(limite: 5),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.data!.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ColoresApp.advertencia.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline_rounded,
                            color: ColoresApp.advertencia, size: 20),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'No hay datos de productos aún',
                            style: TextStyle(
                              fontSize: 15,
                              color: ColoresApp.advertencia,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: snapshot.data!.asMap().entries.map((entrada) {
                    final indice = entrada.key;
                    final producto = entrada.value;
                    final nombre = producto['nombre'] as String;
                    final cantidad = producto['total_vendido'] as double;
                    final ingresos = producto['ingresos_totales'] as double;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _obtenerColorRanking(indice).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _obtenerColorRanking(indice).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: _obtenerColorRanking(indice),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${indice + 1}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nombre,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.3,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${cantidad.toStringAsFixed(0)} unidades',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: ColoresApp.textoSecundario,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'S/ ${ingresos.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: ColoresApp.exitoso,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirEstadoError(ProveedorHistorialVentas proveedor) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: ColoresApp.error.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 50,
                color: ColoresApp.error,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Algo Salió Mal',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: ColoresApp.textoPrincipal,
                letterSpacing: -0.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'No pudimos cargar las ventas en este momento.',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w400,
                color: ColoresApp.textoSecundario,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Container(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => proveedor.actualizar(),
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: const Text(
                  'Intentar de Nuevo',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColoresApp.principal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _obtenerColorEstado(Venta venta) {
    if (!venta.estaActivo) return ColoresApp.error;
    if (venta.requiereComprobante && venta.rutaComprobantePago == null)
      return ColoresApp.advertencia;
    return ColoresApp.exitoso;
  }

  Color _obtenerColorRanking(int indice) {
    switch (indice) {
      case 0:
        return const Color(0xFFFFD700);
      case 1:
        return const Color(0xFFC0C0C0);
      case 2:
        return const Color(0xFFCD7F32);
      default:
        return ColoresApp.principal;
    }
  }

  void _mostrarModalBusqueda(ProveedorHistorialVentas proveedor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.4,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E5EA),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Buscar Ventas',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: TextField(
                controller: _controladorBusqueda,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Número, cliente, vendedor...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE5E5EA)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: ColoresApp.principal, width: 2),
                  ),
                ),
                onSubmitted: (valor) {
                  proveedor.establecerConsultaBusqueda(valor);
                  Navigator.pop(context);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        proveedor.establecerConsultaBusqueda(
                            _controladorBusqueda.text);
                        Navigator.pop(context);
                      },
                      child: const Text('Buscar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColoresApp.principal,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarFiltrosAvanzados(ProveedorHistorialVentas proveedor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E5EA),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Filtros Avanzados',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarDetallesVenta(
      Venta venta, ProveedorHistorialVentas proveedor) async {
    final detalles = await proveedor.obtenerDetallesVenta(venta.id!);

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          _ModalDetallesVenta(venta: venta, detalles: detalles),
    );
  }

  void _manejarAccionMenu(
      String accion, ProveedorHistorialVentas proveedor) async {
    switch (accion) {
      case 'exportar':
        await _exportarACSV(proveedor);
        break;
      case 'email':
        await _enviarPorEmail(proveedor);
        break;
      case 'actualizar':
        await proveedor.actualizar();
        break;
    }
  }

  Future<void> _exportarACSV(ProveedorHistorialVentas proveedor) async {
    final resultado = await proveedor.exportarACSV();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            resultado.estaExitoso
                ? resultado.mensaje ?? 'Exportado correctamente'
                : resultado.error ?? 'Error al exportar',
            style: const TextStyle(fontSize: 16),
          ),
          backgroundColor:
              resultado.estaExitoso ? ColoresApp.exitoso : ColoresApp.error,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<void> _enviarPorEmail(ProveedorHistorialVentas proveedor) async {
    String email = 'rs.daysuu@gmail.com';

    final resultado = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Enviar por Email'),
        content: TextField(
          decoration: InputDecoration(
            labelText: 'Email de destino',
            hintText: 'ejemplo@correo.com',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onChanged: (valor) => email = valor,
          controller: TextEditingController(text: email),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, email),
            style: ElevatedButton.styleFrom(
              backgroundColor: ColoresApp.principal,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Enviar'),
          ),
        ],
      ),
    );

    if (resultado != null && resultado.isNotEmpty) {
      final resultadoEmail =
          await proveedor.enviarReportePorEmail(email: resultado);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              resultadoEmail.estaExitoso
                  ? resultadoEmail.mensaje ?? 'Email enviado correctamente'
                  : resultadoEmail.error ?? 'Error al enviar email',
              style: const TextStyle(fontSize: 16),
            ),
            backgroundColor: resultadoEmail.estaExitoso
                ? ColoresApp.exitoso
                : ColoresApp.error,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _controladorBusqueda.dispose();
    super.dispose();
  }
}

class _ModalDetallesVenta extends StatelessWidget {
  final Venta venta;
  final Map<String, dynamic>? detalles;

  const _ModalDetallesVenta({
    required this.venta,
    this.detalles,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE5E5EA),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Detalles de Venta',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 24),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          ColoresApp.principal.withOpacity(0.1),
                          ColoresApp.principal.withOpacity(0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: ColoresApp.principal.withOpacity(0.2)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          venta.numeroVenta,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: ColoresApp.principal,
                            letterSpacing: -0.7,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${venta.fechaFormateada} • ${venta.horaFormateada}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: ColoresApp.textoSecundario,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _construirSeccionDetalle('💰 Información de Pago', [
                    _construirFilaDetalle('Total', venta.totalFormateado),
                    _construirFilaDetalle('Método',
                        '${venta.metodoPago.icono} ${venta.metodoPago.nombreMostrar}'),
                    if (venta.tieneDescuento)
                      _construirFilaDetalle('Descuento',
                          'S/ ${venta.descuento.toStringAsFixed(2)}'),
                    if (venta.tieneImpuestos)
                      _construirFilaDetalle('Impuestos',
                          'S/ ${venta.impuestos.toStringAsFixed(2)}'),
                  ]),
                  const SizedBox(height: 20),
                  _construirSeccionDetalle('👥 Participantes', [
                    if (venta.cliente != null)
                      _construirFilaDetalle('Cliente', venta.cliente!),
                    _construirFilaDetalle('Vendedor', venta.vendedor),
                    _construirFilaDetalle(
                        'Estado', venta.estaActivo ? 'Activa' : 'Anulada'),
                  ]),
                  if (detalles != null && detalles!['detalles'] != null) ...[
                    const SizedBox(height: 20),
                    _construirSeccionProductos(detalles!['detalles']),
                  ],
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFFE5E5EA), width: 0.5),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColoresApp.principal,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Cerrar',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirSeccionDetalle(String titulo, List<Widget> hijos) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E5EA)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: ColoresApp.textoPrincipal,
              ),
            ),
            const SizedBox(height: 16),
            ...hijos,
          ],
        ),
      ),
    );
  }

  Widget _construirFilaDetalle(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$etiqueta:',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: ColoresApp.textoSecundario,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: ColoresApp.textoPrincipal,
                letterSpacing: -0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirSeccionProductos(List<dynamic> productos) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E5EA)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '🛒 Productos',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: ColoresApp.textoPrincipal,
              ),
            ),
            const SizedBox(height: 16),
            ...productos
                .map((elemento) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E5EA)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.02),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  elemento['producto_nombre'] ?? 'Producto',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Cantidad: ${elemento['cantidad']}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: ColoresApp.textoSecundario,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'S/ ${(elemento['subtotal_item'] as double).toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: ColoresApp.exitoso,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    ))
                .toList(),
          ],
        ),
      ),
    );
  }
}
