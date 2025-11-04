// lib/features/products/screens/pantalla_lista_productos.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/proveedor_productos.dart';
import '../models/producto.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/extensions/extensiones_contexto_build.dart';

class PantallaListaProductos extends StatefulWidget {
  const PantallaListaProductos({super.key});

  @override
  State<PantallaListaProductos> createState() =>
      _EstadoPantallaListaProductos();
}

class _EstadoPantallaListaProductos extends State<PantallaListaProductos> {
  final _controladorBusqueda = TextEditingController();
  String _filtroActual = 'todos';
  String _ordenarPor = 'nombre';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _inicializarDatos();
    });
  }

  void _inicializarDatos() async {
    try {
      final proveedor = context.read<ProveedorProductos>();
      await proveedor.cargarProductos();
    } catch (e) {
      print('Error inicializando datos: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProveedorProductos>(
      builder: (context, proveedor, child) {
        return Scaffold(
          backgroundColor: const Color(0xFFF2F2F7),
          body: CustomScrollView(
            slivers: [
              _construirBarraAppSliver(proveedor),
              if (proveedor.estaCargando && proveedor.productos.isEmpty)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (proveedor.error != null && proveedor.productos.isEmpty)
                SliverFillRemaining(
                  child: _construirEstadoError(proveedor),
                )
              else ...[
                _construirSeccionFiltros(proveedor),
                _construirSeccionEstadisticas(proveedor),
                _construirVistaListaProductos(proveedor),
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

  Widget _construirBarraAppSliver(ProveedorProductos proveedor) {
    return SliverAppBar(
      expandedHeight: 100,
      pinned: true,
      backgroundColor: ColoresApp.principal,
      foregroundColor: Colors.white,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          context.tr('mis_productos'),
          style: const TextStyle(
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
            onPressed: () => _mostrarHojaBusqueda(proveedor),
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
            icon: const Icon(Icons.add_rounded, size: 24),
            onPressed: () => context.go('/agregar-producto'),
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
              _construirItemMenu(Icons.refresh_rounded,
                  context.tr('actualizar'), 'actualizar'),
              _construirItemMenu(
                  Icons.download_rounded, context.tr('exportar'), 'exportar'),
              _construirItemMenu(
                  Icons.sort_rounded, context.tr('ordenar'), 'ordenar'),
            ],
          ),
        ),
      ],
    );
  }

  PopupMenuItem<String> _construirItemMenu(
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

  Widget _construirSeccionFiltros(ProveedorProductos proveedor) {
    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                context.tr('filtros_rapidos'),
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
                            context.tr('todos'),
                            Icons.inventory_2_rounded,
                            () => setState(() => _filtroActual = 'todos'),
                            estaActivo: _filtroActual == 'todos',
                            cantidad: proveedor.productos.length,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _construirSegmentoFiltro(
                            context.tr('stock_bajo'),
                            Icons.warning_rounded,
                            () => setState(() => _filtroActual = 'stock_bajo'),
                            estaActivo: _filtroActual == 'stock_bajo',
                            cantidad:
                                _obtenerProductosStockBajo(proveedor).length,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _construirSegmentoFiltro(
                            context.tr('sin_stock'),
                            Icons.error_rounded,
                            () => setState(() => _filtroActual = 'sin_stock'),
                            estaActivo: _filtroActual == 'sin_stock',
                            cantidad:
                                _obtenerProductosSinStock(proveedor).length,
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
                          child: _construirBotonOrdenar(
                            context.tr('por_nombre'),
                            Icons.sort_by_alpha_rounded,
                            () => setState(() => _ordenarPor = 'nombre'),
                            estaActivo: _ordenarPor == 'nombre',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _construirBotonOrdenar(
                            context.tr('por_stock'),
                            Icons.inventory_rounded,
                            () => setState(() => _ordenarPor = 'stock'),
                            estaActivo: _ordenarPor == 'stock',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _construirBotonOrdenar(
                            context.tr('por_precio'),
                            Icons.attach_money_rounded,
                            () => setState(() => _ordenarPor = 'precio'),
                            estaActivo: _ordenarPor == 'precio',
                          ),
                        ),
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
    VoidCallback alTocar, {
    bool estaActivo = false,
    int cantidad = 0,
  }) {
    Color color = ColoresApp.principal;
    if (etiqueta.contains('Bajo')) color = ColoresApp.advertencia;
    if (etiqueta.contains('Sin')) color = ColoresApp.error;

    return GestureDetector(
      onTap: alTocar,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: estaActivo ? color : const Color(0xFFF2F2F7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              icono,
              size: 20,
              color: estaActivo ? Colors.white : color,
            ),
            const SizedBox(height: 4),
            Text(
              cantidad.toString(),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: estaActivo ? Colors.white : color,
                letterSpacing: -0.3,
              ),
            ),
            Text(
              etiqueta,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: estaActivo ? Colors.white : color,
                letterSpacing: -0.1,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirBotonOrdenar(
    String etiqueta,
    IconData icono,
    VoidCallback alTocar, {
    bool estaActivo = false,
  }) {
    return GestureDetector(
      onTap: alTocar,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: estaActivo ? ColoresApp.informacion : const Color(0xFFF2F2F7),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icono,
              size: 16,
              color: estaActivo ? Colors.white : ColoresApp.informacion,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                etiqueta,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: estaActivo ? Colors.white : ColoresApp.informacion,
                  letterSpacing: -0.1,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirSeccionEstadisticas(ProveedorProductos proveedor) {
    return SliverToBoxAdapter(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(
                context.tr('resumen'),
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
                        context.tr('productos'),
                        '${proveedor.productos.length}',
                        Icons.inventory_2_rounded,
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
                        context.tr('stock_bajo'),
                        '${_obtenerProductosStockBajo(proveedor).length}',
                        Icons.warning_rounded,
                        ColoresApp.advertencia,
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
                        context.tr('sin_stock'),
                        '${_obtenerProductosSinStock(proveedor).length}',
                        Icons.error_rounded,
                        ColoresApp.error,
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

  Widget _construirVistaListaProductos(ProveedorProductos proveedor) {
    final productos = _obtenerProductosFiltradosYOrdenados(proveedor);

    if (productos.isEmpty) {
      return SliverFillRemaining(
        child: _construirEstadoVacio(proveedor),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, indice) {
            final producto = productos[indice];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _construirTarjetaProducto(producto, proveedor),
            );
          },
          childCount: productos.length,
        ),
      ),
    );
  }

  Widget _construirTarjetaProducto(
      Producto producto, ProveedorProductos proveedor) {
    return GestureDetector(
      onTap: () => _mostrarDetalleProducto(producto),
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
                          producto.nombre,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: ColoresApp.textoPrincipal,
                            letterSpacing: -0.5,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (producto.descripcion?.isNotEmpty == true) ...[
                          const SizedBox(height: 4),
                          Text(
                            producto.descripcion!,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: ColoresApp.textoSecundario,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: ColoresApp.exitoso.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'S/ ${producto.precioVenta.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: ColoresApp.exitoso,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _construirPildoraInfo(
                      context.tr('stock'),
                      '${(producto.stockMinimo ?? 0).toStringAsFixed(0)} ${producto.unidadMedida ?? 'u'}',
                      _obtenerColorStock(producto),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _construirPildoraInfo(
                      context.tr('categoria'),
                      context.tr('sin_categoria'),
                      ColoresApp.informacion,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _construirBotonAccion(
                      context.tr('ver_detalles'),
                      Icons.visibility_rounded,
                      () => _mostrarDetalleProducto(producto),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _construirBotonAccionRapida(
                    Icons.edit_rounded,
                    () => context.go('/edit-product/${producto.id}'),
                    ColoresApp.principal,
                  ),
                  const SizedBox(width: 8),
                  _construirBotonAccionRapida(
                    Icons.add_box_rounded,
                    () => context.go('/add-lote', extra: producto),
                    ColoresApp.exitoso,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirPildoraInfo(String etiqueta, String valor, Color color) {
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
              fontSize: 15,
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

  Widget _construirBotonAccion(
      String etiqueta, IconData icono, VoidCallback alTocar) {
    return GestureDetector(
      onTap: alTocar,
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

  Widget _construirBotonAccionRapida(
      IconData icono, VoidCallback alTocar, Color color) {
    return GestureDetector(
      onTap: alTocar,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icono,
          size: 20,
          color: color,
        ),
      ),
    );
  }

  Widget _construirEstadoVacio(ProveedorProductos proveedor) {
    final tieneFiltros = _tieneFiltrosActivos();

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
                    : Icons.inventory_2_rounded,
                size: 60,
                color: ColoresApp.principal,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              tieneFiltros
                  ? context.tr('sin_resultados')
                  : context.tr('agregar_productos'),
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
                  ? context.tr('sin_productos_filtros')
                  : context.tr('mensaje_primer_producto'),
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
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _limpiarTodosFiltros,
                  icon: const Icon(Icons.clear_all_rounded, size: 20),
                  label: Text(
                    context.tr('limpiar_filtros'),
                    style: const TextStyle(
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
              )
            else
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => context.go('/agregar-producto'),
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: Text(
                    context.tr('agregar_primer_producto'),
                    style: const TextStyle(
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

  Widget _construirEstadoError(ProveedorProductos proveedor) {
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
            Text(
              context.tr('error_carga'),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: ColoresApp.textoPrincipal,
                letterSpacing: -0.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              proveedor.error ?? context.tr('error_cargar_productos'),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w400,
                color: ColoresApp.textoSecundario,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => proveedor.cargarProductos(),
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: Text(
                  context.tr('intentar_nuevo'),
                  style: const TextStyle(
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

  Color _obtenerColorStock(Producto producto) {
    if (producto.stockMinimo == null || producto.stockMinimo! <= 0)
      return ColoresApp.error;
    if (producto.stockMinimo! < 5) return ColoresApp.advertencia;
    return ColoresApp.exitoso;
  }

  List<Producto> _obtenerProductosFiltradosYOrdenados(
      ProveedorProductos proveedor) {
    List<Producto> productos = [...proveedor.productos];

    if (_controladorBusqueda.text.isNotEmpty) {
      productos = proveedor.buscarProductos(_controladorBusqueda.text);
    }

    switch (_filtroActual) {
      case 'stock_bajo':
        productos = productos
            .where((p) => p.stockMinimo != null && p.stockMinimo! < 5)
            .toList();
        break;
      case 'sin_stock':
        productos = productos
            .where((p) => p.stockMinimo == null || p.stockMinimo! <= 0)
            .toList();
        break;
      case 'todos':
      default:
        break;
    }

    productos.sort((a, b) {
      switch (_ordenarPor) {
        case 'stock':
          return (a.stockMinimo ?? 0).compareTo(b.stockMinimo ?? 0);
        case 'precio':
          return a.precioVenta.compareTo(b.precioVenta);
        case 'nombre':
        default:
          return a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase());
      }
    });

    return productos;
  }

  List<Producto> _obtenerProductosStockBajo(ProveedorProductos proveedor) {
    return proveedor.productos
        .where((p) => p.stockMinimo != null && p.stockMinimo! < 5)
        .toList();
  }

  List<Producto> _obtenerProductosSinStock(ProveedorProductos proveedor) {
    return proveedor.productos
        .where((p) => p.stockMinimo == null || p.stockMinimo! <= 0)
        .toList();
  }

  bool _tieneFiltrosActivos() {
    return _controladorBusqueda.text.isNotEmpty ||
        _filtroActual != 'todos' ||
        _ordenarPor != 'nombre';
  }

  void _limpiarTodosFiltros() {
    setState(() {
      _controladorBusqueda.clear();
      _filtroActual = 'todos';
      _ordenarPor = 'nombre';
    });
  }

  void _mostrarHojaBusqueda(ProveedorProductos proveedor) {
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                context.tr('buscar_productos'),
                style: const TextStyle(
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
                  hintText: context.tr('buscar_placeholder'),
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
                  setState(() {});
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
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(context.tr('cancelar')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {});
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColoresApp.principal,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(context.tr('buscar')),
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

  void _manejarAccionMenu(String accion, ProveedorProductos proveedor) async {
    switch (accion) {
      case 'actualizar':
        await proveedor.cargarProductos();
        break;
      case 'exportar':
        _mostrarDialogoExportar();
        break;
      case 'ordenar':
        _mostrarHojaOrdenar();
        break;
    }
  }

  void _mostrarDialogoExportar() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.download_rounded,
                color: ColoresApp.principal, size: 24),
            const SizedBox(width: 12),
            Text(context.tr('exportar_productos')),
          ],
        ),
        content: Text(
          context.tr('funcionalidad_proximamente'),
          style: const TextStyle(fontSize: 16, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('entendido')),
          ),
        ],
      ),
    );
  }

  void _mostrarHojaOrdenar() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 280,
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
              padding: const EdgeInsets.all(20),
              child: Text(
                context.tr('ordenar_por'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  _construirOpcionOrdenar(context.tr('nombre_a_z'), 'nombre',
                      Icons.sort_by_alpha_rounded),
                  _construirOpcionOrdenar(context.tr('stock_menor_mayor'),
                      'stock', Icons.inventory_rounded),
                  _construirOpcionOrdenar(context.tr('precio_menor_mayor'),
                      'precio', Icons.attach_money_rounded),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirOpcionOrdenar(String titulo, String valor, IconData icono) {
    final estaSeleccionado = _ordenarPor == valor;

    return ListTile(
      leading: Icon(
        icono,
        color: estaSeleccionado
            ? ColoresApp.principal
            : ColoresApp.textoSecundario,
      ),
      title: Text(
        titulo,
        style: TextStyle(
          fontWeight: estaSeleccionado ? FontWeight.w600 : FontWeight.w400,
          color: estaSeleccionado
              ? ColoresApp.principal
              : ColoresApp.textoPrincipal,
        ),
      ),
      trailing: estaSeleccionado
          ? const Icon(Icons.check_rounded, color: ColoresApp.principal)
          : null,
      onTap: () {
        setState(() => _ordenarPor = valor);
        Navigator.pop(context);
      },
    );
  }

  void _mostrarDetalleProducto(Producto producto) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.info_outline,
                color: ColoresApp.principal, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.tr('detalle_producto'),
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _construirFilaDetalle(context.tr('nombre'), producto.nombre),
              if (producto.descripcion?.isNotEmpty == true)
                _construirFilaDetalle(
                    context.tr('descripcion'), producto.descripcion!),
              _construirFilaDetalle(context.tr('precio_venta'),
                  'S/ ${producto.precioVenta.toStringAsFixed(2)}'),
              if (producto.precioCosto != null)
                _construirFilaDetalle(context.tr('precio_compra'),
                    'S/ ${producto.precioCosto!.toStringAsFixed(2)}'),
              _construirFilaDetalle(context.tr('unidad_medida'),
                  producto.unidadMedida ?? 'unidad'),
              if (producto.stockMinimo != null)
                _construirFilaDetalle(context.tr('stock_minimo'),
                    '${producto.stockMinimo} ${producto.unidadMedida ?? 'u'}'),
              if (producto.codigoBarras?.isNotEmpty == true)
                _construirFilaDetalle(
                    context.tr('codigo_barras'), producto.codigoBarras!),
            ],
          ),
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, size: 18),
                  label: Text(context.tr('cerrar')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    context.go('/edit-product/${producto.id}');
                  },
                  icon: const Icon(Icons.edit, size: 18),
                  label: Text(context.tr('editar')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColoresApp.principal,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _construirFilaDetalle(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$etiqueta:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: ColoresApp.textoSecundario,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: const TextStyle(
                color: ColoresApp.textoPrincipal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controladorBusqueda.dispose();
    super.dispose();
  }
}
