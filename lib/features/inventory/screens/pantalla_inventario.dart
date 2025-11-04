// lib/features/inventory/screens/pantalla_inventario.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/proveedor_inventario.dart';
import '../../products/providers/proveedor_productos.dart';
import '../../products/models/producto.dart';
import '../../products/models/lote.dart';
import '../../products/models/extensiones_lote.dart';
import '../../products/models/extensiones_producto.dart';
import '../../../core/constants/colores_app.dart';

class PantallaInventario extends StatefulWidget {
  const PantallaInventario({super.key});

  @override
  State<PantallaInventario> createState() => _EstadoPantallaInventario();
}

class _EstadoPantallaInventario extends State<PantallaInventario> {
  final TextEditingController _controladorBusqueda = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProveedorInventario>().inicializarSiEsNecesario();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColoresApp.fondo,
      appBar: AppBar(
        title: const Text(
          'Mi Inventario',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor: ColoresApp.principal,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 26),
            onPressed: () => context.read<ProveedorInventario>().refrescar(),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: Consumer<ProveedorInventario>(
        builder: (context, proveedor, child) {
          if (proveedor.estaCargando) {
            return _construirEstadoCargando();
          }

          if (proveedor.error != null) {
            return _construirEstadoError(proveedor);
          }

          return Column(
            children: [
              _construirTarjetasResumen(proveedor),
              _construirNavegacionSimple(proveedor),
              Expanded(
                child: _construirVistaActual(proveedor),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _construirEstadoCargando() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            strokeWidth: 4,
            color: ColoresApp.principal,
          ),
          SizedBox(height: 20),
          Text(
            'Cargando inventario...',
            style: TextStyle(
              fontSize: 17,
              color: ColoresApp.textoSecundario,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirEstadoError(ProveedorInventario proveedor) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.warning_amber,
              size: 70,
              color: ColoresApp.advertencia,
            ),
            const SizedBox(height: 20),
            const Text(
              'No se pudo cargar el inventario',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: ColoresApp.textoPrincipal,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              proveedor.error!,
              style: const TextStyle(
                fontSize: 15,
                color: ColoresApp.textoSecundario,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  proveedor.limpiarError();
                  proveedor.refrescar();
                },
                icon: const Icon(Icons.refresh, size: 26),
                label: const Text(
                  'Intentar de Nuevo',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColoresApp.principal,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirTarjetasResumen(ProveedorInventario proveedor) {
    final estadisticas = proveedor.obtenerEstadisticasInventario();

    return Container(
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: _TarjetaMejorada(
                  titulo: 'Total Productos',
                  valor: '${estadisticas['totalProductos']}',
                  icono: Icons.inventory_2,
                  color: ColoresApp.principal,
                  alTocar: () => proveedor.establecerFiltroActual('todos'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _TarjetaMejorada(
                  titulo: 'Con Stock',
                  valor: '${estadisticas['productosStock']}',
                  icono: Icons.check_circle,
                  color: ColoresApp.exitoso,
                  alTocar: () => proveedor.establecerFiltroActual('todos'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _TarjetaMejorada(
                  titulo: 'Stock Bajo',
                  valor: '${estadisticas['productosStockBajo']}',
                  icono: Icons.warning,
                  color: ColoresApp.advertencia,
                  esAlerta: (estadisticas['productosStockBajo'] as int) > 0,
                  alTocar: () => proveedor.establecerFiltroActual('stock_bajo'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _TarjetaMejorada(
                  titulo: 'Vencidos',
                  valor: '${estadisticas['lotesVencidos']}',
                  icono: Icons.dangerous,
                  color: ColoresApp.error,
                  esAlerta: (estadisticas['lotesVencidos'] as int) > 0,
                  alTocar: () => proveedor.establecerFiltroActual('vencidos'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _construirNavegacionSimple(ProveedorInventario proveedor) {
    final estadisticas = proveedor.obtenerEstadisticasInventario();

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 40,
            child: TextField(
              controller: _controladorBusqueda,
              decoration: InputDecoration(
                hintText: 'Buscar productos...',
                hintStyle: const TextStyle(fontSize: 14),
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _controladorBusqueda.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _controladorBusqueda.clear();
                          proveedor.establecerConsultaBusqueda('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: ColoresApp.fondo,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              style: const TextStyle(fontSize: 14),
              onChanged: (valor) => proveedor.establecerConsultaBusqueda(valor),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 50,
            child: Row(
              children: [
                Expanded(
                  child: _BotonPestanaMejorado(
                    etiqueta: 'Todos',
                    icono: Icons.list_alt,
                    estaSeleccionado: proveedor.filtroActual == 'todos',
                    alTocar: () => proveedor.establecerFiltroActual('todos'),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _BotonPestanaMejorado(
                    etiqueta: 'Stock Bajo',
                    icono: Icons.warning,
                    estaSeleccionado: proveedor.filtroActual == 'stock_bajo',
                    contadorInsignia:
                        estadisticas['productosStockBajo'] as int?,
                    alTocar: () =>
                        proveedor.establecerFiltroActual('stock_bajo'),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _BotonPestanaMejorado(
                    etiqueta: 'Vencidos',
                    icono: Icons.dangerous,
                    estaSeleccionado: proveedor.filtroActual == 'vencidos',
                    contadorInsignia: estadisticas['lotesVencidos'] as int?,
                    alTocar: () => proveedor.establecerFiltroActual('vencidos'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirVistaActual(ProveedorInventario proveedor) {
    switch (proveedor.filtroActual) {
      case 'todos':
        return _construirListaTodosProductos(proveedor);
      case 'stock_bajo':
        return _construirListaStockBajo(proveedor);
      case 'vencidos':
        return _construirListaLotesVencidos(proveedor);
      case 'por_vencer':
        return _construirListaLotesProximosVencer(proveedor);
      default:
        return _construirListaTodosProductos(proveedor);
    }
  }

  Widget _construirListaTodosProductos(ProveedorInventario proveedor) {
    final productos = proveedor.obtenerProductosFiltrados();

    if (productos.isEmpty) {
      return _construirEstadoVacio(
        icono: Icons.inventory_2_outlined,
        titulo: proveedor.consultaBusqueda.isNotEmpty
            ? 'No se encontraron productos'
            : 'No hay productos',
        subtitulo: proveedor.consultaBusqueda.isNotEmpty
            ? 'Intenta con otra búsqueda'
            : 'Usa el botón + en la navegación inferior para agregar productos',
        etiquetaAccion:
            proveedor.consultaBusqueda.isNotEmpty ? 'Limpiar Búsqueda' : null,
        alEjecutarAccion: proveedor.consultaBusqueda.isNotEmpty
            ? () {
                _controladorBusqueda.clear();
                proveedor.establecerConsultaBusqueda('');
              }
            : null,
      );
    }

    return RefreshIndicator(
      onRefresh: proveedor.refrescar,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: productos.length,
        itemBuilder: (context, index) {
          return _TarjetaProductoMejorada(
            producto: productos[index],
            alTocar: () =>
                _mostrarDetallesProducto(productos[index], proveedor),
            alAgregarStock: () =>
                _mostrarDialogoAgregarLote(context, productos[index]),
          );
        },
      ),
    );
  }

  Widget _construirListaStockBajo(ProveedorInventario proveedor) {
    final productos = proveedor.obtenerProductosFiltrados();

    if (productos.isEmpty) {
      return _construirEstadoVacio(
        icono: Icons.check_circle,
        titulo: '¡Excelente!',
        subtitulo: 'Todos tus productos tienen stock suficiente',
        etiquetaAccion: 'Ver Todos los Productos',
        alEjecutarAccion: () => proveedor.establecerFiltroActual('todos'),
      );
    }

    return RefreshIndicator(
      onRefresh: proveedor.refrescar,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ColoresApp.advertencia.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ColoresApp.advertencia, width: 2),
            ),
            child: const Row(
              children: [
                Icon(Icons.warning, color: ColoresApp.advertencia, size: 26),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Estos productos necesitan más stock',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: ColoresApp.advertencia,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: productos.length,
              itemBuilder: (context, index) {
                return _TarjetaProductoMejorada(
                  producto: productos[index],
                  alTocar: () =>
                      _mostrarDetallesProducto(productos[index], proveedor),
                  alAgregarStock: () =>
                      _mostrarDialogoAgregarLote(context, productos[index]),
                  mostrarInsigniaUrgente: true,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirListaLotesVencidos(ProveedorInventario proveedor) {
    final lotes = proveedor.obtenerLotesFiltrados();

    if (lotes.isEmpty) {
      return _construirEstadoVacio(
        icono: Icons.check_circle,
        titulo: '¡Perfecto!',
        subtitulo: 'No tienes productos vencidos',
        etiquetaAccion: 'Ver Inventario',
        alEjecutarAccion: () => proveedor.establecerFiltroActual('todos'),
      );
    }

    return RefreshIndicator(
      onRefresh: proveedor.refrescar,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ColoresApp.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ColoresApp.error, width: 2),
            ),
            child: const Row(
              children: [
                Icon(Icons.dangerous, color: ColoresApp.error, size: 26),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Productos vencidos - Retirar de la venta',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: ColoresApp.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: lotes.length,
              itemBuilder: (context, index) {
                return _TarjetaLoteMejorada(
                  lote: lotes[index],
                  alTocar: () => _mostrarOpcionesLote(lotes[index], proveedor),
                  mostrarInsigniaVencido: true,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirListaLotesProximosVencer(ProveedorInventario proveedor) {
    final lotes = proveedor.lotesProximosVencer;

    if (lotes.isEmpty) {
      return _construirEstadoVacio(
        icono: Icons.check_circle,
        titulo: '¡Todo bien!',
        subtitulo: 'No tienes productos próximos a vencer',
        etiquetaAccion: 'Ver Inventario',
        alEjecutarAccion: () => proveedor.establecerFiltroActual('todos'),
      );
    }

    return RefreshIndicator(
      onRefresh: proveedor.refrescar,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: lotes.length,
        itemBuilder: (context, index) {
          return _TarjetaLoteMejorada(
            lote: lotes[index],
            alTocar: () => _mostrarOpcionesLote(lotes[index], proveedor),
            mostrarInsigniaProximoVencer: true,
          );
        },
      ),
    );
  }

  Widget _construirEstadoVacio({
    required IconData icono,
    required String titulo,
    required String subtitulo,
    String? etiquetaAccion,
    VoidCallback? alEjecutarAccion,
  }) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 20,
        bottom: MediaQuery.of(context).viewPadding.bottom + 200,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height * 0.4,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icono,
              size: 60,
              color: ColoresApp.textoTerciario,
            ),
            const SizedBox(height: 16),
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ColoresApp.textoPrincipal,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitulo,
              style: const TextStyle(
                fontSize: 14,
                color: ColoresApp.textoSecundario,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            if (etiquetaAccion != null && alEjecutarAccion != null) ...[
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: alEjecutarAccion,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColoresApp.principal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    etiquetaAccion,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void navegarAAgregarLote(BuildContext context, [Producto? producto]) {
    try {
      final proveedorProductos = context.read<ProveedorProductos>();

      if (producto == null && proveedorProductos.productos.isEmpty) {
        _mostrarDialogoSinProductos(context);
      } else {
        context.push('/add-lote', extra: producto);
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
              child: Text(
                'No hay productos registrados',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Para agregar un lote, primero debes registrar al menos un producto.',
              style: TextStyle(fontSize: 16, height: 1.4),
            ),
            SizedBox(height: 16),
            Text(
              '¿Qué te gustaría hacer?',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                context.push('/agregar-producto');
              },
              icon: const Icon(Icons.add_circle, size: 20),
              label: const Text(
                'Agregar Primer Producto',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColoresApp.principal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, size: 20),
              label: const Text(
                'Cancelar',
                style: TextStyle(fontSize: 16),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoAgregarLote(BuildContext context, [Producto? producto]) {
    navegarAAgregarLote(context, producto);
  }

  void _mostrarDetallesProducto(
      Producto producto, ProveedorInventario proveedor) {
    final lotes = proveedor.obtenerLotesParaProducto(producto.id!);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ModalDetallesProducto(
        producto: producto,
        lotes: lotes,
        alAgregarStock: () {
          Navigator.pop(context);
          _mostrarDialogoAgregarLote(context, producto);
        },
      ),
    );
  }

  void _mostrarOpcionesLote(Lote lote, ProveedorInventario proveedor) {
    showModalBottomSheet(
      context: context,
      builder: (context) => _ModalOpcionesLote(
        lote: lote,
        alMarcarVencido: () async {
          Navigator.pop(context);
          final exito = await proveedor.marcarLoteComoVencido(
            lote.id!,
            'Marcado como vencido por el usuario',
          );

          if (exito && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Lote marcado como vencido'),
                backgroundColor: ColoresApp.exitoso,
              ),
            );
          } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    Text(proveedor.error ?? 'Error al marcar como vencido'),
                backgroundColor: ColoresApp.error,
              ),
            );
          }
        },
        alAjustarStock: () {
          Navigator.pop(context);
          _mostrarDialogoAjustarStock(lote, proveedor);
        },
      ),
    );
  }

  void _mostrarDialogoAjustarStock(Lote lote, ProveedorInventario proveedor) {
    showDialog(
      context: context,
      builder: (context) => _DialogoAjustarStock(
        lote: lote,
        alAjustar: (nuevaCantidad, motivo) async {
          final exito = await proveedor.ajustarStockLote(
            idLote: lote.id!,
            nuevaCantidad: nuevaCantidad,
            motivo: motivo,
          );

          if (exito && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Stock ajustado correctamente'),
                backgroundColor: ColoresApp.exitoso,
              ),
            );
          } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(proveedor.error ?? 'Error al ajustar stock'),
                backgroundColor: ColoresApp.error,
              ),
            );
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    _controladorBusqueda.dispose();
    super.dispose();
  }
}

class _TarjetaMejorada extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icono;
  final Color color;
  final bool esAlerta;
  final VoidCallback? alTocar;

  const _TarjetaMejorada({
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.color,
    this.esAlerta = false,
    this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: esAlerta ? BorderSide(color: color, width: 1.5) : BorderSide.none,
      ),
      child: InkWell(
        onTap: alTocar,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(8),
          height: 85,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icono, size: 20, color: color),
                  if (alTocar != null)
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 12,
                      color: ColoresApp.textoTerciario,
                    ),
                ],
              ),
              Text(
                valor,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: esAlerta ? color : ColoresApp.exitoso,
                ),
              ),
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: ColoresApp.textoSecundario,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BotonPestanaMejorado extends StatelessWidget {
  final String etiqueta;
  final IconData icono;
  final bool estaSeleccionado;
  final int? contadorInsignia;
  final VoidCallback alTocar;

  const _BotonPestanaMejorado({
    required this.etiqueta,
    required this.icono,
    required this.estaSeleccionado,
    this.contadorInsignia,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: alTocar,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        decoration: BoxDecoration(
          color: estaSeleccionado ? ColoresApp.principal : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: estaSeleccionado ? ColoresApp.principal : ColoresApp.borde,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  icono,
                  size: 18,
                  color: estaSeleccionado
                      ? Colors.white
                      : ColoresApp.textoSecundario,
                ),
                if (contadorInsignia != null && contadorInsignia! > 0)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: ColoresApp.error,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 12,
                        minHeight: 12,
                      ),
                      child: Text(
                        '$contadorInsignia',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              etiqueta,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: estaSeleccionado
                    ? Colors.white
                    : ColoresApp.textoSecundario,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaProductoMejorada extends StatelessWidget {
  final Producto producto;
  final VoidCallback alTocar;
  final VoidCallback alAgregarStock;
  final bool mostrarInsigniaUrgente;

  const _TarjetaProductoMejorada({
    required this.producto,
    required this.alTocar,
    required this.alAgregarStock,
    this.mostrarInsigniaUrgente = false,
  });

  @override
  Widget build(BuildContext context) {
    final stockActual = producto.stockActualSeguro;
    final stockMinimo = producto.stockMinimoSeguro;
    final tieneStockBajo = producto.tieneStockBajo;
    final sinStock = producto.sinStock;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: mostrarInsigniaUrgente
            ? const BorderSide(color: ColoresApp.advertencia, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: alTocar,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: sinStock
                      ? ColoresApp.error.withOpacity(0.1)
                      : tieneStockBajo
                          ? ColoresApp.advertencia.withOpacity(0.1)
                          : ColoresApp.exitoso.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.inventory_2,
                  size: 30,
                  color: sinStock
                      ? ColoresApp.error
                      : tieneStockBajo
                          ? ColoresApp.advertencia
                          : ColoresApp.exitoso,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            producto.nombre,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: ColoresApp.textoPrincipal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    onPressed: alAgregarStock,
                    icon: const Icon(Icons.add_circle),
                    color: ColoresApp.principal,
                    iconSize: 30,
                  ),
                  const Text(
                    'Agregar',
                    style: TextStyle(
                      fontSize: 12,
                      color: ColoresApp.principal,
                      fontWeight: FontWeight.w600,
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

class _TarjetaLoteMejorada extends StatelessWidget {
  final Lote lote;
  final VoidCallback alTocar;
  final bool mostrarInsigniaVencido;
  final bool mostrarInsigniaProximoVencer;

  const _TarjetaLoteMejorada({
    required this.lote,
    required this.alTocar,
    this.mostrarInsigniaVencido = false,
    this.mostrarInsigniaProximoVencer = false,
  });

  @override
  Widget build(BuildContext context) {
    final estaVencido = lote.estaVencido;
    final proximoVencer = lote.proximoAVencer;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: alTocar,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: estaVencido
                      ? ColoresApp.error.withOpacity(0.1)
                      : proximoVencer
                          ? ColoresApp.advertencia.withOpacity(0.1)
                          : ColoresApp.informacion.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.batch_prediction,
                  size: 26,
                  color: estaVencido
                      ? ColoresApp.error
                      : proximoVencer
                          ? ColoresApp.advertencia
                          : ColoresApp.informacion,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lote.nombreProducto ?? 'Producto',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: ColoresApp.textoPrincipal,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Lote: ${lote.numeroLoteParaMostrar}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: ColoresApp.textoSecundario,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Cantidad: ${lote.cantidadActual}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: ColoresApp.textoPrincipal,
                      ),
                    ),
                    if (lote.fechaVencimiento != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        lote.textoEstadoVencimiento,
                        style: TextStyle(
                          fontSize: 14,
                          color: estaVencido
                              ? ColoresApp.error
                              : proximoVencer
                                  ? ColoresApp.advertencia
                                  : ColoresApp.textoTerciario,
                          fontWeight: (estaVencido || proximoVencer)
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (mostrarInsigniaVencido ||
                  mostrarInsigniaProximoVencer ||
                  estaVencido ||
                  proximoVencer)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: estaVencido || mostrarInsigniaVencido
                        ? ColoresApp.error
                        : ColoresApp.advertencia,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    estaVencido || mostrarInsigniaVencido
                        ? 'VENCIDO'
                        : 'POR VENCER',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModalDetallesProducto extends StatelessWidget {
  final Producto producto;
  final List<Lote> lotes;
  final VoidCallback alAgregarStock;

  const _ModalDetallesProducto({
    required this.producto,
    required this.lotes,
    required this.alAgregarStock,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: ColoresApp.textoTerciario,
                borderRadius: BorderRadius.circular(2.5),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    producto.nombre,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: ColoresApp.textoPrincipal,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _ChipDetalle(
                        etiqueta: 'Stock Total',
                        valor: '${producto.stockActualSeguro}',
                        color: producto.sinStock
                            ? ColoresApp.error
                            : producto.tieneStockBajo
                                ? ColoresApp.advertencia
                                : ColoresApp.exitoso,
                      ),
                      _ChipDetalle(
                        etiqueta: 'Stock Mínimo',
                        valor: '${producto.stockMinimoSeguro}',
                        color: ColoresApp.informacion,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: lotes.isEmpty
                  ? const Center(
                      child: Text(
                        'No hay lotes registrados',
                        style: TextStyle(
                          fontSize: 17,
                          color: ColoresApp.textoTerciario,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: lotes.length,
                      itemBuilder: (context, index) {
                        return _TarjetaLoteMejorada(
                          lote: lotes[index],
                          alTocar: () {},
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: alAgregarStock,
                  icon: const Icon(Icons.add_circle, size: 26),
                  label: const Text(
                    'Agregar Stock',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColoresApp.principal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModalOpcionesLote extends StatelessWidget {
  final Lote lote;
  final VoidCallback alMarcarVencido;
  final VoidCallback alAjustarStock;

  const _ModalOpcionesLote({
    required this.lote,
    required this.alMarcarVencido,
    required this.alAjustarStock,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50,
            height: 5,
            decoration: BoxDecoration(
              color: ColoresApp.textoTerciario,
              borderRadius: BorderRadius.circular(2.5),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Opciones del Lote',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${lote.nombreProducto} - ${lote.numeroLoteParaMostrar}',
            style: const TextStyle(
              fontSize: 16,
              color: ColoresApp.textoSecundario,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ListTile(
            leading:
                const Icon(Icons.edit, color: ColoresApp.principal, size: 26),
            title: const Text(
              'Ajustar Cantidad',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text('Cambiar la cantidad actual del lote'),
            onTap: alAjustarStock,
          ),
          const Divider(),
          ListTile(
            leading:
                const Icon(Icons.dangerous, color: ColoresApp.error, size: 26),
            title: const Text(
              'Marcar como Vencido',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            subtitle: const Text('Retirar todo el stock por vencimiento'),
            onTap: alMarcarVencido,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancelar',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogoAjustarStock extends StatefulWidget {
  final Lote lote;
  final Function(int, String) alAjustar;

  const _DialogoAjustarStock({
    required this.lote,
    required this.alAjustar,
  });

  @override
  State<_DialogoAjustarStock> createState() => _EstadoDialogoAjustarStock();
}

class _EstadoDialogoAjustarStock extends State<_DialogoAjustarStock> {
  final _controladorCantidad = TextEditingController();
  final _controladorMotivo = TextEditingController();
  final _claveFormulario = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _controladorCantidad.text = widget.lote.cantidadActual.toString();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Ajustar Stock',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      content: Form(
        key: _claveFormulario,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${widget.lote.nombreProducto}\nLote: ${widget.lote.numeroLoteParaMostrar}',
              style: const TextStyle(
                fontSize: 16,
                color: ColoresApp.textoSecundario,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _controladorCantidad,
              decoration: const InputDecoration(
                labelText: 'Nueva Cantidad',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.inventory),
              ),
              style: const TextStyle(fontSize: 16),
              keyboardType: TextInputType.number,
              validator: (valor) {
                if (valor == null || valor.isEmpty) {
                  return 'Ingrese una cantidad';
                }
                final cantidad = int.tryParse(valor);
                if (cantidad == null || cantidad < 0) {
                  return 'Cantidad inválida';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controladorMotivo,
              decoration: const InputDecoration(
                labelText: 'Motivo',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.note),
              ),
              style: const TextStyle(fontSize: 16),
              validator: (valor) {
                if (valor == null || valor.trim().isEmpty) {
                  return 'Ingrese el motivo del ajuste';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_claveFormulario.currentState!.validate()) {
              final nuevaCantidad = int.parse(_controladorCantidad.text);
              final motivo = _controladorMotivo.text.trim();

              Navigator.pop(context);
              widget.alAjustar(nuevaCantidad, motivo);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: ColoresApp.principal,
          ),
          child: const Text(
            'Ajustar',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controladorCantidad.dispose();
    _controladorMotivo.dispose();
    super.dispose();
  }
}

class _ChipDetalle extends StatelessWidget {
  final String etiqueta;
  final String valor;
  final Color color;

  const _ChipDetalle({
    required this.etiqueta,
    required this.valor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Text(
            valor,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          etiqueta,
          style: const TextStyle(
            fontSize: 14,
            color: ColoresApp.textoSecundario,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
