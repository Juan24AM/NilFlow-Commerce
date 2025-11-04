// lib/features/inventory/screens/pantalla_agregar_lote.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/proveedor_inventario.dart';
import '../../products/providers/proveedor_productos.dart';
import '../../products/models/producto.dart';
import '../../products/models/extensiones_producto.dart';
import '../../products/models/lote.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/providers/proveedor_idioma.dart';

class PantallaAgregarLote extends StatefulWidget {
  final Producto? productoPreseleccionado;

  const PantallaAgregarLote({
    super.key,
    this.productoPreseleccionado,
  });

  @override
  State<PantallaAgregarLote> createState() => _EstadoPantallaAgregarLote();
}

class _EstadoPantallaAgregarLote extends State<PantallaAgregarLote> {
  final _claveFormulario = GlobalKey<FormState>();
  final _controladorNumeroLote = TextEditingController();
  final _controladorCantidad = TextEditingController();
  final _controladorPrecioCompra = TextEditingController();
  final _controladorNotas = TextEditingController();

  Producto? _productoSeleccionado;
  DateTime? _fechaVencimiento;
  bool _estaCargando = false;
  int _pasoActual = 0;

  @override
  void initState() {
    super.initState();
    _productoSeleccionado = widget.productoPreseleccionado;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _verificarProductosYMostrarDialogo();
    });
  }

  void _verificarProductosYMostrarDialogo() {
    final proveedorProductos = context.read<ProveedorProductos>();

    if (widget.productoPreseleccionado == null &&
        proveedorProductos.productos.isEmpty) {
      Future.microtask(() => _mostrarDialogoSinProductos());
    }
  }

  void _mostrarDialogoSinProductos() {
    showDialog(
      context: context,
      barrierDismissible: false,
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
                context.go('/agregar-producto');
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
              onPressed: () {
                Navigator.pop(context);
                context.go('/inventario');
              },
              icon: const Icon(Icons.arrow_back, size: 20),
              label: const Text(
                'Volver al Inventario',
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColoresApp.fondo,
      appBar: AppBar(
        title: const Text(
          'Agregar Nuevo Lote',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: ColoresApp.principal,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/inventario');
            }
          },
        ),
        actions: [
          if (_pasoActual == 2)
            Container(
              margin: const EdgeInsets.only(right: 8),
              child: TextButton.icon(
                onPressed: _estaCargando ? null : _guardarLote,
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
                    fontSize: 18,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Consumer<ProveedorProductos>(
        builder: (context, proveedor, child) {
          if (proveedor.error != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(proveedor.error!),
                  backgroundColor: ColoresApp.error,
                ),
              );
              proveedor.limpiarError();
            });
          }

          return Form(
            key: _claveFormulario,
            child: Column(
              children: [
                _construirIndicadorProgreso(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _construirPasoActual(),
                  ),
                ),
                _construirBotonesNavegacion(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _construirIndicadorProgreso() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              _construirIndicadorPaso(0, 'Información\nBásica', Icons.info),
              _construirLineaPaso(0),
              _construirIndicadorPaso(1, 'Producto', Icons.inventory_2),
              _construirLineaPaso(1),
              _construirIndicadorPaso(2, 'Detalles\nFinales', Icons.summarize),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _obtenerTituloPaso(),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: ColoresApp.textoPrincipal,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _construirIndicadorPaso(int paso, String etiqueta, IconData icono) {
    final estaActivo = paso == _pasoActual;
    final estaCompletado = paso < _pasoActual;

    return Expanded(
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: estaCompletado
                  ? ColoresApp.exitoso
                  : estaActivo
                      ? ColoresApp.principal
                      : ColoresApp.borde,
              shape: BoxShape.circle,
            ),
            child: Icon(
              estaCompletado ? Icons.check : icono,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            etiqueta,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: estaActivo
                  ? ColoresApp.principal
                  : ColoresApp.textoSecundario,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _construirLineaPaso(int paso) {
    final estaCompletado = paso < _pasoActual;

    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(top: 25),
        color: estaCompletado ? ColoresApp.exitoso : ColoresApp.borde,
      ),
    );
  }

  String _obtenerTituloPaso() {
    switch (_pasoActual) {
      case 0:
        return 'Paso 1: Información del Lote';
      case 1:
        return 'Paso 2: Selección de Producto';
      case 2:
        return 'Paso 3: Detalles Finales';
      default:
        return '';
    }
  }

  Widget _construirPasoActual() {
    switch (_pasoActual) {
      case 0:
        return _construirPasoInformacionBasica();
      case 1:
        return _construirPasoSeleccionProducto();
      case 2:
        return _construirPasoDetallesFinales();
      default:
        return Container();
    }
  }

  Widget _construirPasoInformacionBasica() {
    return Column(
      children: [
        _construirCampoTextoGrande(
          controlador: _controladorNumeroLote,
          etiqueta: 'Número de Lote (Opcional)',
          pista: 'Ej: ABC123, LOT-001',
          icono: Icons.batch_prediction,
          textoAyuda: 'Se genera automáticamente si está vacío',
        ),
        const SizedBox(height: 20),
        _construirCampoTextoGrande(
          controlador: _controladorCantidad,
          etiqueta: 'Cantidad',
          pista: '0',
          icono: Icons.inventory,
          tipoTeclado: TextInputType.number,
          esRequerido: true,
          validador: (valor) {
            if (valor == null || valor.trim().isEmpty) {
              return 'La cantidad es obligatoria';
            }
            if (int.tryParse(valor) == null) {
              return 'Ingrese una cantidad válida';
            }
            if (int.parse(valor) <= 0) {
              return 'La cantidad debe ser mayor a cero';
            }
            return null;
          },
        ),
        const SizedBox(height: 24),
        _construirSeccionVencimiento(),
      ],
    );
  }

  Widget _construirPasoSeleccionProducto() {
    return Column(
      children: [
        if (widget.productoPreseleccionado != null) ...[
          _construirTarjetaProductoPreseleccionado(),
        ] else ...[
          _construirSeccionSelectorProducto(),
        ],
      ],
    );
  }

  Widget _construirPasoDetallesFinales() {
    return Column(
      children: [
        _construirCampoTextoGrande(
          controlador: _controladorPrecioCompra,
          etiqueta: 'Precio de Compra (Opcional)',
          pista: '0.00',
          icono: Icons.attach_money,
          textoPrefico: '\$ ',
          tipoTeclado: const TextInputType.numberWithOptions(decimal: true),
          textoAyuda: 'Precio específico de este lote',
        ),
        const SizedBox(height: 24),
        _construirCampoTextoGrande(
          controlador: _controladorNotas,
          etiqueta: 'Observaciones (Opcional)',
          pista: 'Notas sobre este lote...',
          icono: Icons.note,
          lineasMaximas: 3,
        ),
        const SizedBox(height: 32),
        _construirSeccionResumen(),
      ],
    );
  }

  Widget _construirTarjetaProductoPreseleccionado() {
    final producto = widget.productoPreseleccionado!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColoresApp.principal.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ColoresApp.principal.withOpacity(0.3),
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ColoresApp.principal.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.inventory_2,
              color: ColoresApp.principal,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Producto Preseleccionado',
                  style: TextStyle(
                    fontSize: 14,
                    color: ColoresApp.textoSecundario,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  producto.nombre,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ColoresApp.principal,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Código: ${producto.codigoParaMostrar}',
                  style: const TextStyle(
                    fontSize: 16,
                    color: ColoresApp.textoSecundario,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: ColoresApp.exitoso.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: ColoresApp.exitoso,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Stock: ${producto.stockActualSeguro} ${producto.unidadMedidaParaMostrar}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: ColoresApp.exitoso,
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
    );
  }

  Widget _construirSeccionSelectorProducto() {
    return Consumer<ProveedorProductos>(
      builder: (context, proveedor, child) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ColoresApp.borde, width: 2),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.inventory_2,
                      size: 28, color: ColoresApp.principal),
                  SizedBox(width: 12),
                  Text(
                    'Seleccionar Producto',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: ColoresApp.textoPrincipal,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (proveedor.productos.isEmpty) ...[
                const Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 48,
                        color: ColoresApp.textoTerciario,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No hay productos disponibles',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: ColoresApp.textoPrincipal,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Agrega un producto primero',
                        style: TextStyle(
                          fontSize: 14,
                          color: ColoresApp.textoSecundario,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                DropdownButtonFormField<Producto>(
                  value: _productoSeleccionado,
                  decoration: const InputDecoration(
                    hintText: 'Seleccionar producto',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  style: const TextStyle(
                      fontSize: 16, color: ColoresApp.textoPrincipal),
                  items: proveedor.productos.map((producto) {
                    return DropdownMenuItem<Producto>(
                      value: producto,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            producto.nombre,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Stock: ${producto.stockActualSeguro} ${producto.unidadMedidaParaMostrar}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: ColoresApp.textoTerciario,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (producto) {
                    setState(() {
                      _productoSeleccionado = producto;
                    });
                  },
                  validator: (valor) {
                    if (valor == null) {
                      return 'Debe seleccionar un producto';
                    }
                    return null;
                  },
                ),
                if (_productoSeleccionado != null) ...[
                  const SizedBox(height: 20),
                  _construirInfoProductoSeleccionado(_productoSeleccionado!),
                ],
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _construirInfoProductoSeleccionado(Producto producto) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColoresApp.fondo,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Información del Producto',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: ColoresApp.textoPrincipal,
            ),
          ),
          const SizedBox(height: 12),
          _construirFilaInfo('Código', producto.codigoParaMostrar),
          _construirFilaInfo('Stock Actual',
              '${producto.stockActualSeguro} ${producto.unidadMedidaParaMostrar}'),
          _construirFilaInfo('Stock Mínimo',
              '${producto.stockMinimoSeguro} ${producto.unidadMedidaParaMostrar}'),
          if (producto.nombreCategoria != null)
            _construirFilaInfo('Categoría', producto.nombreCategoria!),
          _construirFilaInfo('Precio de Venta',
              '\$${producto.precioVenta.toStringAsFixed(2)}'),
        ],
      ),
    );
  }

  Widget _construirSeccionVencimiento() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColoresApp.borde, width: 2),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.calendar_today, size: 24, color: ColoresApp.principal),
              SizedBox(width: 12),
              Flexible(
                child: Text(
                  'Fecha de Vencimiento (Opcional)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ColoresApp.textoSecundario,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: _seleccionarFechaVencimiento,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: ColoresApp.borde),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _fechaVencimiento != null
                        ? '${_fechaVencimiento!.day}/${_fechaVencimiento!.month}/${_fechaVencimiento!.year}'
                        : 'Seleccionar fecha',
                    style: TextStyle(
                      fontSize: 16,
                      color: _fechaVencimiento != null
                          ? ColoresApp.textoPrincipal
                          : ColoresApp.textoTerciario,
                    ),
                  ),
                  Icon(
                    _fechaVencimiento != null
                        ? Icons.edit_calendar
                        : Icons.calendar_today,
                    color: ColoresApp.principal,
                  ),
                ],
              ),
            ),
          ),
          if (_fechaVencimiento != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _fechaVencimiento = null;
                });
              },
              icon: const Icon(Icons.clear, size: 18),
              label: const Text('Quitar fecha'),
              style: TextButton.styleFrom(
                foregroundColor: ColoresApp.error,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _construirSeccionResumen() {
    final producto = _productoSeleccionado ?? widget.productoPreseleccionado;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColoresApp.principal.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ColoresApp.principal.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.summarize, color: ColoresApp.principal, size: 24),
              SizedBox(width: 12),
              Text(
                'Resumen del Lote',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.principal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (producto != null) ...[
            _construirFilaResumen('Producto', producto.nombre),
            _construirFilaResumen('Código', producto.codigoParaMostrar),
          ],
          _construirFilaResumen(
              'Número de Lote',
              _controladorNumeroLote.text.isEmpty
                  ? 'Se generará automáticamente'
                  : _controladorNumeroLote.text),
          _construirFilaResumen('Cantidad',
              '${_controladorCantidad.text} ${producto?.unidadMedidaParaMostrar ?? 'unidades'}'),
          if (_fechaVencimiento != null)
            _construirFilaResumen('Fecha de Vencimiento',
                '${_fechaVencimiento!.day}/${_fechaVencimiento!.month}/${_fechaVencimiento!.year}'),
          if (_controladorPrecioCompra.text.isNotEmpty)
            _construirFilaResumen(
                'Precio de Compra', '\$${_controladorPrecioCompra.text}'),
          if (_controladorNotas.text.isNotEmpty)
            _construirFilaResumen('Observaciones', _controladorNotas.text),
        ],
      ),
    );
  }

  Widget _construirCampoTextoGrande({
    required TextEditingController controlador,
    required String etiqueta,
    String? pista,
    IconData? icono,
    String? textoPrefico,
    String? textoAyuda,
    int lineasMaximas = 1,
    TextInputType? tipoTeclado,
    bool esRequerido = false,
    String? Function(String?)? validador,
  }) {
    return Container(
      child: TextFormField(
        controller: controlador,
        decoration: InputDecoration(
          labelText: esRequerido ? '$etiqueta *' : etiqueta,
          labelStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color:
                esRequerido ? ColoresApp.principal : ColoresApp.textoSecundario,
          ),
          hintText: pista,
          hintStyle: const TextStyle(fontSize: 14),
          prefixIcon: icono != null ? Icon(icono, size: 24) : null,
          prefixText: textoPrefico,
          helperText: textoAyuda,
          helperStyle: const TextStyle(fontSize: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: ColoresApp.borde, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: ColoresApp.principal, width: 1.5),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(16),
        ),
        style: const TextStyle(fontSize: 16),
        maxLines: lineasMaximas,
        keyboardType: tipoTeclado,
        validator: validador,
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  Widget _construirFilaInfo(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$etiqueta:',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: ColoresApp.textoSecundario,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: const TextStyle(
                fontSize: 12,
                color: ColoresApp.textoPrincipal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirFilaResumen(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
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

  Widget _construirBotonesNavegacion() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewPadding.bottom + 16,
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _estaCargando
                  ? null
                  : () {
                      if (_pasoActual == 0) {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/inventario');
                        }
                      } else {
                        setState(() {
                          _pasoActual--;
                        });
                      }
                    },
              icon: Icon(
                _pasoActual == 0 ? Icons.close : Icons.arrow_back,
                size: 24,
              ),
              label: Text(
                _pasoActual == 0 ? 'Cancelar' : 'Anterior',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    _pasoActual == 0 ? ColoresApp.error : ColoresApp.principal,
                side: BorderSide(
                  color: _pasoActual == 0
                      ? ColoresApp.error
                      : ColoresApp.principal,
                  width: 2,
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _estaCargando
                  ? null
                  : () {
                      if (_pasoActual < 2) {
                        if (_validarPasoActual()) {
                          setState(() {
                            _pasoActual++;
                          });
                        }
                      } else {
                        _guardarLote();
                      }
                    },
              icon: _estaCargando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      _pasoActual < 2 ? Icons.arrow_forward : Icons.save,
                      size: 24,
                    ),
              label: Text(
                _pasoActual < 2 ? 'Siguiente' : 'Guardar Lote',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColoresApp.principal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _validarPasoActual() {
    switch (_pasoActual) {
      case 0:
        if (_controladorCantidad.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('La cantidad es obligatoria'),
              backgroundColor: ColoresApp.error,
            ),
          );
          return false;
        }
        if (int.tryParse(_controladorCantidad.text) == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ingrese una cantidad válida'),
              backgroundColor: ColoresApp.error,
            ),
          );
          return false;
        }
        if (int.parse(_controladorCantidad.text) <= 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('La cantidad debe ser mayor a cero'),
              backgroundColor: ColoresApp.error,
            ),
          );
          return false;
        }
        return true;

      case 1:
        if (_productoSeleccionado == null &&
            widget.productoPreseleccionado == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Debe seleccionar un producto'),
              backgroundColor: ColoresApp.error,
            ),
          );
          return false;
        }
        return true;

      default:
        return true;
    }
  }

  Future<void> _seleccionarFechaVencimiento() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: ColoresApp.principal,
            ),
          ),
          child: child!,
        );
      },
    );

    if (fecha != null) {
      setState(() {
        _fechaVencimiento = fecha;
      });
    }
  }

  Future<void> _guardarLote() async {
    if (!_claveFormulario.currentState!.validate()) return;

    final producto = _productoSeleccionado ?? widget.productoPreseleccionado;
    if (producto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debe seleccionar un producto'),
          backgroundColor: ColoresApp.error,
        ),
      );
      return;
    }

    if (_controladorCantidad.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La cantidad es obligatoria'),
          backgroundColor: ColoresApp.error,
        ),
      );
      return;
    }

    setState(() {
      _estaCargando = true;
    });

    try {
      final proveedorProductos = context.read<ProveedorProductos>();

      final exito = await proveedorProductos.agregarLote(
        producto.id!,
        Lote(
          idProducto: producto.id!,
          numeroLote: _controladorNumeroLote.text.trim().isEmpty
              ? null
              : _controladorNumeroLote.text.trim(),
          cantidadInicial: int.parse(_controladorCantidad.text),
          cantidadActual: int.parse(_controladorCantidad.text),
          fechaVencimiento: _fechaVencimiento,
          precioCosto: _controladorPrecioCompra.text.trim().isEmpty
              ? null
              : double.tryParse(_controladorPrecioCompra.text),
          observaciones: _controladorNotas.text.trim().isEmpty
              ? null
              : _controladorNotas.text.trim(),
          activo: true,
        ),
      );

      if (exito && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Text('¡Lote agregado exitosamente!'),
              ],
            ),
            backgroundColor: ColoresApp.exitoso,
            duration: Duration(seconds: 3),
          ),
        );

        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/inventario');
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                      proveedorProductos.error ?? 'Error al agregar el lote'),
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
    _controladorNumeroLote.dispose();
    _controladorCantidad.dispose();
    _controladorPrecioCompra.dispose();
    _controladorNotas.dispose();
    super.dispose();
  }
}
