// lib/features/inventory/screens/pantalla_detalle_lote.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../products/models/lote.dart';
import '../../products/models/extensiones_lote.dart';
import '../../products/models/producto.dart';
import '../../products/models/extensiones_producto.dart';
import '../../products/providers/proveedor_productos.dart';
import '../providers/proveedor_inventario.dart';
import '../../../core/constants/colores_app.dart';

class PantallaDetalleLote extends StatefulWidget {
  final Lote lote;
  final Producto? producto;

  const PantallaDetalleLote({
    super.key,
    required this.lote,
    this.producto,
  });

  @override
  State<PantallaDetalleLote> createState() => _EstadoPantallaDetalleLote();
}

class _EstadoPantallaDetalleLote extends State<PantallaDetalleLote> {
  final _controladorObservaciones = TextEditingController();
  bool _estaCargando = false;
  bool _tieneCambios = false;
  late Lote _loteActual;
  Producto? _producto;

  @override
  void initState() {
    super.initState();
    _loteActual = widget.lote;
    _producto = widget.producto;
    _controladorObservaciones.text = _loteActual.observaciones ?? '';
    _controladorObservaciones.addListener(_alCambiarObservaciones);

    if (_producto == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _cargarProducto();
      });
    }
  }

  void _alCambiarObservaciones() {
    final valorNuevo = _controladorObservaciones.text.trim();
    final valorOriginal = widget.lote.observaciones ?? '';

    if (valorNuevo != valorOriginal && !_tieneCambios) {
      setState(() {
        _tieneCambios = true;
      });
    } else if (valorNuevo == valorOriginal && _tieneCambios) {
      setState(() {
        _tieneCambios = false;
      });
    }
  }

  Future<void> _cargarProducto() async {
    final proveedorProductos = context.read<ProveedorProductos>();
    final producto = proveedorProductos.productos
        .where((p) => p.id == _loteActual.idProducto)
        .firstOrNull;

    if (producto != null) {
      setState(() {
        _producto = producto;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_tieneCambios) {
          return await _mostrarDialogoCambiosSinGuardar();
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: ColoresApp.fondo,
        appBar: AppBar(
          title: const Text(
            'Detalles del Lote',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: ColoresApp.principal,
          foregroundColor: Colors.white,
          elevation: 0,
          actions: [
            if (_tieneCambios)
              Container(
                margin: const EdgeInsets.only(right: 8),
                child: TextButton.icon(
                  onPressed: _estaCargando ? null : _guardarCambios,
                  icon: _estaCargando
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save, color: Colors.white),
                  label: const Text(
                    'Guardar',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _construirTarjetaPrincipalLote(),
              const SizedBox(height: 20),
              if (_producto != null) ...[
                _construirSeccionInfoProducto(),
                const SizedBox(height: 20),
              ],
              _construirSeccionDetallesLote(),
              const SizedBox(height: 20),
              _construirSeccionEstadoLote(),
              const SizedBox(height: 20),
              _construirSeccionObservaciones(),
              const SizedBox(height: 32),
              _construirSeccionAcciones(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirTarjetaPrincipalLote() {
    final estaProximoVencer = _loteActual.fechaVencimiento != null &&
        _loteActual.fechaVencimiento!.isBefore(
          DateTime.now().add(const Duration(days: 30)),
        );

    final estaVencido = _loteActual.fechaVencimiento != null &&
        _loteActual.fechaVencimiento!.isBefore(DateTime.now());

    Color colorEstado = ColoresApp.exitoso;
    IconData iconoEstado = Icons.check_circle;
    String textoEstado = 'Activo';

    if (estaVencido) {
      colorEstado = ColoresApp.error;
      iconoEstado = Icons.warning;
      textoEstado = 'Vencido';
    } else if (estaProximoVencer) {
      colorEstado = ColoresApp.advertencia;
      iconoEstado = Icons.access_time;
      textoEstado = 'Próximo a vencer';
    } else if (!_loteActual.activo) {
      colorEstado = ColoresApp.textoTerciario;
      iconoEstado = Icons.block;
      textoEstado = 'Inactivo';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorEstado.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorEstado.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.inventory,
                  color: colorEstado,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _loteActual.numeroLoteParaMostrar,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: ColoresApp.textoPrincipal,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colorEstado.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            iconoEstado,
                            color: colorEstado,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            textoEstado,
                            style: TextStyle(
                              fontSize: 14,
                              color: colorEstado,
                              fontWeight: FontWeight.w600,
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
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ColoresApp.fondo,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Stock Actual',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ColoresApp.textoSecundario,
                  ),
                ),
                Text(
                  '${_loteActual.cantidadActual} ${_producto?.unidadMedidaParaMostrar ?? 'unidades'}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ColoresApp.principal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirSeccionInfoProducto() {
    if (_producto == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.inventory_2, color: ColoresApp.principal, size: 24),
              SizedBox(width: 12),
              Text(
                'Información del Producto',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.textoPrincipal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _construirFilaInfo('Nombre', _producto!.nombre),
          _construirFilaInfo('Código', _producto!.codigoParaMostrar),
          _construirFilaInfo('Stock Total',
              '${_producto!.stockActualSeguro} ${_producto!.unidadMedidaParaMostrar}'),
          if (_producto!.nombreCategoria != null)
            _construirFilaInfo('Categoría', _producto!.nombreCategoria!),
          _construirFilaInfo('Precio de Venta',
              '\$${_producto!.precioVenta.toStringAsFixed(2)}'),
        ],
      ),
    );
  }

  Widget _construirSeccionDetallesLote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline, color: ColoresApp.principal, size: 24),
              SizedBox(width: 12),
              Text(
                'Detalles del Lote',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.textoPrincipal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _construirFilaInfo('Cantidad Inicial',
              '${_loteActual.cantidadInicial} ${_producto?.unidadMedidaParaMostrar ?? 'unidades'}'),
          _construirFilaInfo('Cantidad Actual',
              '${_loteActual.cantidadActual} ${_producto?.unidadMedidaParaMostrar ?? 'unidades'}'),
          _construirFilaInfo('Cantidad Vendida',
              '${_loteActual.cantidadInicial - _loteActual.cantidadActual} ${_producto?.unidadMedidaParaMostrar ?? 'unidades'}'),
          if (_loteActual.precioCosto != null)
            _construirFilaInfo('Precio de Compra',
                '\$${_loteActual.precioCosto!.toStringAsFixed(2)}'),
          if (_loteActual.fechaVencimiento != null)
            _construirFilaInfo('Fecha de Vencimiento',
                _formatearFecha(_loteActual.fechaVencimiento!)),
          _construirFilaInfo('Fecha de Creación',
              _formatearFecha(_loteActual.fechaIngreso ?? DateTime.now())),
        ],
      ),
    );
  }

  Widget _construirSeccionEstadoLote() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.settings, color: ColoresApp.principal, size: 24),
              SizedBox(width: 12),
              Text(
                'Estado del Lote',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.textoPrincipal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Estado',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: ColoresApp.textoSecundario,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _loteActual.activo ? 'Activo' : 'Inactivo',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _loteActual.activo
                            ? ColoresApp.exitoso
                            : ColoresApp.error,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _loteActual.activo,
                onChanged: _alternarEstadoLote,
                activeColor: ColoresApp.exitoso,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _construirSeccionObservaciones() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.note, color: ColoresApp.principal, size: 24),
              SizedBox(width: 12),
              Text(
                'Observaciones',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.textoPrincipal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _controladorObservaciones,
            decoration: const InputDecoration(
              hintText: 'Agregar observaciones sobre este lote...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              contentPadding: EdgeInsets.all(16),
            ),
            maxLines: 4,
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _construirSeccionAcciones() {
    return Column(
      children: [
        if (_tieneCambios) ...[
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: _estaCargando ? null : _guardarCambios,
              icon: _estaCargando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save, size: 24),
              label: const Text(
                'Guardar Cambios',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColoresApp.principal,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        SizedBox(
          width: double.infinity,
          height: 56,
          child: OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Ver movimientos del lote - Próximamente'),
                ),
              );
            },
            icon: const Icon(Icons.history, size: 24),
            label: const Text(
              'Ver Movimientos',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: ColoresApp.principal,
              side: const BorderSide(color: ColoresApp.principal, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _construirFilaInfo(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$etiqueta:',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: ColoresApp.textoSecundario,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: const TextStyle(
                fontSize: 14,
                color: ColoresApp.textoPrincipal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
  }

  void _alternarEstadoLote(bool valor) {
    setState(() {
      _loteActual = _loteActual.copiarCon(activo: valor);
      _tieneCambios = true;
    });
  }

  Future<bool> _mostrarDialogoCambiosSinGuardar() async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.warning, color: ColoresApp.advertencia, size: 28),
                SizedBox(width: 12),
                Text('Cambios sin guardar'),
              ],
            ),
            content: const Text(
              'Tienes cambios sin guardar. ¿Estás seguro de que quieres descartar los cambios?',
              style: TextStyle(fontSize: 16),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  'Continuar editando',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColoresApp.error,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'Descartar cambios',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _guardarCambios() async {
    setState(() {
      _estaCargando = true;
    });

    try {
      final proveedorProductos = context.read<ProveedorProductos>();

      final loteActualizado = _loteActual.copiarCon(
        observaciones: _controladorObservaciones.text.trim().isEmpty
            ? null
            : _controladorObservaciones.text.trim(),
      );

      final exito = await proveedorProductos.actualizarLote(loteActualizado);

      if (exito && mounted) {
        setState(() {
          _tieneCambios = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('¡Lote actualizado exitosamente!'),
              ],
            ),
            backgroundColor: ColoresApp.exitoso,
            duration: Duration(seconds: 3),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(proveedorProductos.error ??
                      'Error al actualizar el lote'),
                ),
              ],
            ),
            backgroundColor: ColoresApp.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Error inesperado: $e'),
                ),
              ],
            ),
            backgroundColor: ColoresApp.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _estaCargando = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _controladorObservaciones.dispose();
    super.dispose();
  }
}
