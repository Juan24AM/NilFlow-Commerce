// lib/features/products/screens/pantalla_editar_producto.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../models/producto.dart';
import '../providers/proveedor_productos.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/extensions/extensiones_contexto_build.dart';

class PantallaEditarProducto extends StatefulWidget {
  final Producto producto;

  const PantallaEditarProducto({
    super.key,
    required this.producto,
  });

  @override
  State<PantallaEditarProducto> createState() =>
      _EstadoPantallaEditarProducto();
}

class _EstadoPantallaEditarProducto extends State<PantallaEditarProducto> {
  final _claveFormulario = GlobalKey<FormState>();
  final _controladorNombre = TextEditingController();
  final _controladorDescripcion = TextEditingController();
  final _controladorCodigoBarras = TextEditingController();
  final _controladorPrecioCosto = TextEditingController();
  final _controladorPrecioVenta = TextEditingController();
  final _controladorStockMinimo = TextEditingController();

  int? _idCategoriaSeleccionada;
  String _unidadMedidaSeleccionada = 'unidad';
  bool _estaCargando = false;
  bool _tieneCambios = false;
  int _pasoActual = 0;

  static const _unidades = [
    'unidad',
    'kilogramo',
    'gramo',
    'litro',
    'mililitro',
    'paquete',
    'caja',
    'docena',
  ];

  @override
  void initState() {
    super.initState();
    _inicializarCampos();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProveedorProductos>().cargarCategorias();
    });
  }

  void _inicializarCampos() {
    _controladorNombre.text = widget.producto.nombre;
    _controladorDescripcion.text = widget.producto.descripcion ?? '';
    _controladorCodigoBarras.text = widget.producto.codigoBarras ?? '';
    _controladorPrecioCosto.text =
        widget.producto.precioCosto?.toString() ?? '';
    _controladorPrecioVenta.text = widget.producto.precioVenta.toString();
    _controladorStockMinimo.text =
        widget.producto.stockMinimo?.toString() ?? '';
    _idCategoriaSeleccionada = widget.producto.idCategoria;
    _unidadMedidaSeleccionada = widget.producto.unidadMedida ?? 'unidad';

    _configurarListeners();
  }

  void _configurarListeners() {
    _controladorNombre.addListener(_alCambiarCampo);
    _controladorDescripcion.addListener(_alCambiarCampo);
    _controladorCodigoBarras.addListener(_alCambiarCampo);
    _controladorPrecioCosto.addListener(_alCambiarCampo);
    _controladorPrecioVenta.addListener(_alCambiarCampo);
    _controladorStockMinimo.addListener(_alCambiarCampo);
  }

  void _alCambiarCampo() {
    if (!_tieneCambios) {
      setState(() {
        _tieneCambios = true;
      });
    }
  }

  void _alCambiarCategoria(int? valor) {
    if (valor != _idCategoriaSeleccionada) {
      setState(() {
        _idCategoriaSeleccionada = valor;
        _tieneCambios = true;
      });
    }
  }

  void _alCambiarUnidad(String valor) {
    if (valor != _unidadMedidaSeleccionada) {
      setState(() {
        _unidadMedidaSeleccionada = valor;
        _tieneCambios = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          final shouldPop = await _manejarRetroceso();
          if (shouldPop && mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        backgroundColor: ColoresApp.fondo,
        appBar: _construirBarraApp(),
        body: Consumer<ProveedorProductos>(
          builder: (context, proveedor, child) {
            _manejarErroresProveedor(proveedor);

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
      ),
    );
  }

  void _manejarErroresProveedor(ProveedorProductos proveedor) {
    if (proveedor.error != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _mostrarSnackBarError(proveedor.error!);
          proveedor.limpiarError();
        }
      });
    }
  }

  PreferredSizeWidget _construirBarraApp() {
    return AppBar(
      title: Text(
        '${context.tr('editar_producto')}: ${widget.producto.nombre}',
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        overflow: TextOverflow.ellipsis,
      ),
      backgroundColor: ColoresApp.principal,
      foregroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: _manejarCancelacion,
      ),
      actions: [
        if (_tieneCambios && _pasoActual == 2)
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: _estaCargando ? null : _mostrarConfirmacionGuardado,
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
              label: Text(
                context.tr('guardar'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
      ],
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
              _construirIndicadorPaso(
                  0, context.tr('informacion_basica'), Icons.info),
              _construirLineaPaso(0),
              _construirIndicadorPaso(
                  1, context.tr('precios'), Icons.attach_money),
              _construirLineaPaso(1),
              _construirIndicadorPaso(
                  2, context.tr('configuracion_stock'), Icons.inventory),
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
        return context.tr('informacion_producto');
      case 1:
        return context.tr('informacion_precio');
      case 2:
        return context.tr('informacion_stock');
      default:
        return '';
    }
  }

  Widget _construirPasoActual() {
    switch (_pasoActual) {
      case 0:
        return _construirPasoInformacionBasica();
      case 1:
        return _construirPasoPrecios();
      case 2:
        return _construirPasoStockYResumen();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _construirPasoInformacionBasica() {
    return Column(
      children: [
        _construirTarjetaInfoProducto(),
        const SizedBox(height: 24),
        _construirCampoTextoGrande(
          controlador: _controladorNombre,
          etiqueta: context.tr('nombre_producto'),
          sugerencia: 'Rice Diana 1kg / Riso Diana 1kg / Arroz Diana 1kg',
          icono: Icons.inventory_2,
          esRequerido: true,
          validador: (valor) {
            if (valor == null || valor.trim().isEmpty) {
              return context.tr('campo_requerido');
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        _construirCampoTextoGrande(
          controlador: _controladorDescripcion,
          etiqueta:
              '${context.tr('descripcion_producto')} (${context.tr('campo_opcional')})',
          sugerencia: context.tr('descripcion_producto'),
          icono: Icons.description,
          lineasMaximas: 3,
        ),
        const SizedBox(height: 24),
        _construirSeccionCategoria(),
        const SizedBox(height: 24),
        _construirSeccionCodigoBarras(),
      ],
    );
  }

  Widget _construirPasoPrecios() {
    return Column(
      children: [
        _construirCampoTextoGrande(
          controlador: _controladorPrecioVenta,
          etiqueta: context.tr('precio_venta'),
          sugerencia: '0.00',
          icono: Icons.sell,
          textoPrefijo: '\$ ',
          tipoTeclado: const TextInputType.numberWithOptions(decimal: true),
          esRequerido: true,
          validador: (valor) {
            if (valor == null || valor.trim().isEmpty) {
              return context.tr('campo_requerido');
            }
            final precio = double.tryParse(valor);
            if (precio == null || precio <= 0) {
              return context.tr('invalido');
            }
            return null;
          },
        ),
        const SizedBox(height: 24),
        _construirCampoTextoGrande(
          controlador: _controladorPrecioCosto,
          etiqueta:
              '${context.tr('precio_compra')} (${context.tr('campo_opcional')})',
          sugerencia: '0.00',
          icono: Icons.shopping_cart,
          textoPrefijo: '\$ ',
          tipoTeclado: const TextInputType.numberWithOptions(decimal: true),
          textoAyuda: context.tr('margen_ganancia'),
        ),
        const SizedBox(height: 24),
        if (_controladorPrecioCosto.text.isNotEmpty &&
            _controladorPrecioVenta.text.isNotEmpty)
          _construirIndicadorMargenGanancia(),
      ],
    );
  }

  Widget _construirPasoStockYResumen() {
    return Column(
      children: [
        _construirCampoTextoGrande(
          controlador: _controladorStockMinimo,
          etiqueta:
              '${context.tr('stock_minimo')} (${context.tr('campo_opcional')})',
          sugerencia: '5',
          icono: Icons.warning,
          tipoTeclado: TextInputType.number,
          textoAyuda: context.tr('alerta_stock_bajo'),
        ),
        const SizedBox(height: 24),
        _construirSeccionUnidad(),
        const SizedBox(height: 24),
        _construirNotaInformativa(),
        const SizedBox(height: 32),
        if (_tieneCambios) _construirResumenCambios(),
      ],
    );
  }

  Widget _construirTarjetaInfoProducto() {
    final tieneStockBajo =
        widget.producto.stockMinimo != null && widget.producto.stockMinimo! > 0;
    final colorStock =
        tieneStockBajo ? ColoresApp.advertencia : ColoresApp.exitoso;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorStock.withOpacity(0.3),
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
              color: colorStock.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.edit_note,
              color: colorStock,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.producto.nombre,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ColoresApp.textoPrincipal,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${context.tr('codigo')}: ${widget.producto.id ?? 'N/A'}',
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
                    color: colorStock.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        tieneStockBajo ? Icons.warning : Icons.check_circle,
                        color: colorStock,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${context.tr('precio_venta')}: \$${widget.producto.precioVenta.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 14,
                          color: colorStock,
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

  Widget _construirSeccionCategoria() {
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
              Row(
                children: [
                  const Icon(Icons.category,
                      size: 28, color: ColoresApp.principal),
                  const SizedBox(width: 12),
                  Text(
                    '${context.tr('categoria')} (${context.tr('campo_opcional')})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: ColoresApp.textoSecundario,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int?>(
                value: _idCategoriaSeleccionada,
                decoration: InputDecoration(
                  hintText: context.tr('seleccionar_categoria'),
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
                style: const TextStyle(
                    fontSize: 16, color: ColoresApp.textoPrincipal),
                items: proveedor.categorias.map((categoria) {
                  return DropdownMenuItem<int?>(
                    value: categoria.id,
                    child: Text(categoria.nombre),
                  );
                }).toList(),
                onChanged: _alCambiarCategoria,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _construirSeccionCodigoBarras() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColoresApp.borde, width: 1.5),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.qr_code, size: 24, color: ColoresApp.principal),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  '${context.tr('codigo_barras')} (${context.tr('campo_opcional')})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ColoresApp.textoSecundario,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _controladorCodigoBarras,
                  decoration: const InputDecoration(
                    hintText: '7701234567890',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 48,
                width: 48,
                child: ElevatedButton(
                  onPressed: _escanearCodigoBarras,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColoresApp.principal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  child: const Icon(
                    Icons.qr_code_scanner,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _construirSeccionUnidad() {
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
          Row(
            children: [
              const Icon(Icons.straighten,
                  size: 24, color: ColoresApp.principal),
              const SizedBox(width: 12),
              Text(
                context.tr('unidad_medida'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: ColoresApp.textoSecundario,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _unidadMedidaSeleccionada,
            decoration: const InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
            style:
                const TextStyle(fontSize: 16, color: ColoresApp.textoPrincipal),
            items: _unidades.map((unidad) {
              return DropdownMenuItem<String>(
                value: unidad,
                child: Text(unidad),
              );
            }).toList(),
            onChanged: (valor) => _alCambiarUnidad(valor!),
          ),
        ],
      ),
    );
  }

  Widget _construirCampoTextoGrande({
    required TextEditingController controlador,
    required String etiqueta,
    String? sugerencia,
    IconData? icono,
    String? textoPrefijo,
    String? textoAyuda,
    int lineasMaximas = 1,
    TextInputType? tipoTeclado,
    bool esRequerido = false,
    String? Function(String?)? validador,
  }) {
    return TextFormField(
      controller: controlador,
      decoration: InputDecoration(
        labelText: esRequerido ? '$etiqueta *' : etiqueta,
        labelStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color:
              esRequerido ? ColoresApp.principal : ColoresApp.textoSecundario,
        ),
        hintText: sugerencia,
        hintStyle: const TextStyle(fontSize: 14),
        prefixIcon: icono != null ? Icon(icono, size: 24) : null,
        prefixText: textoPrefijo,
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
          borderSide: const BorderSide(color: ColoresApp.principal, width: 1.5),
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
    );
  }

  Widget _construirIndicadorMargenGanancia() {
    final costo = double.tryParse(_controladorPrecioCosto.text) ?? 0;
    final venta = double.tryParse(_controladorPrecioVenta.text) ?? 0;

    if (costo > 0 && venta > 0) {
      final margen = ((venta - costo) / costo) * 100;
      final color = margen < 20
          ? ColoresApp.advertencia
          : margen < 50
              ? ColoresApp.informacion
              : ColoresApp.exitoso;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          children: [
            Icon(Icons.trending_up, color: color, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('margen_ganancia'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${margen.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _construirNotaInformativa() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColoresApp.informacion.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColoresApp.informacion.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            color: ColoresApp.informacion,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('informacion'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: ColoresApp.informacion,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Para modificar el stock del producto, ve a la sección de Inventario y agrega o edita lotes.',
                  style: const TextStyle(
                    fontSize: 14,
                    color: ColoresApp.textoSecundario,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirResumenCambios() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColoresApp.advertencia.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColoresApp.advertencia.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.edit, color: ColoresApp.advertencia),
              const SizedBox(width: 12),
              Text(
                context.tr('cambios_sin_guardar'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.advertencia,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _construirContenidoResumen(),
        ],
      ),
    );
  }

  Widget _construirContenidoResumen() {
    List<Widget> cambios = [];

    if (_controladorNombre.text != widget.producto.nombre) {
      cambios.add(_construirFilaCambio(context.tr('nombre_producto'),
          widget.producto.nombre, _controladorNombre.text));
    }

    if (_controladorDescripcion.text != (widget.producto.descripcion ?? '')) {
      cambios.add(_construirFilaCambio(
          context.tr('descripcion'),
          widget.producto.descripcion ?? context.tr('sin_descripcion'),
          _controladorDescripcion.text.isEmpty
              ? context.tr('sin_descripcion')
              : _controladorDescripcion.text));
    }

    if (_controladorPrecioVenta.text !=
        widget.producto.precioVenta.toString()) {
      cambios.add(_construirFilaCambio(
          context.tr('precio_venta'),
          '\$${widget.producto.precioVenta.toStringAsFixed(2)}',
          '\$${_controladorPrecioVenta.text}'));
    }

    if (_unidadMedidaSeleccionada !=
        (widget.producto.unidadMedida ?? 'unidad')) {
      cambios.add(_construirFilaCambio(context.tr('unidad_medida'),
          widget.producto.unidadMedida ?? 'unidad', _unidadMedidaSeleccionada));
    }

    return Column(children: cambios);
  }

  Widget _construirFilaCambio(
      String campo, String valorAnterior, String valorNuevo) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$campo:',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: ColoresApp.textoSecundario,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  valorAnterior,
                  style: const TextStyle(
                    fontSize: 14,
                    color: ColoresApp.error,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                Text(
                  valorNuevo,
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
                        _manejarCancelacion();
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
                _pasoActual == 0 ? context.tr('cancelar') : context.tr('atras'),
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
                        _mostrarConfirmacionGuardado();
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
                _pasoActual < 2
                    ? context.tr('siguiente')
                    : _tieneCambios
                        ? context.tr('guardar_cambios')
                        : context.tr('sin_cambios'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _tieneCambios || _pasoActual < 2
                    ? ColoresApp.principal
                    : ColoresApp.textoTerciario,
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
        if (_controladorNombre.text.trim().isEmpty) {
          _mostrarSnackBarError(context.tr('campo_requerido'));
          return false;
        }
        return true;

      case 1:
        if (_controladorPrecioVenta.text.trim().isEmpty) {
          _mostrarSnackBarError(context.tr('campo_requerido'));
          return false;
        }
        final precio = double.tryParse(_controladorPrecioVenta.text);
        if (precio == null || precio <= 0) {
          _mostrarSnackBarError(context.tr('invalido'));
          return false;
        }
        return true;

      default:
        return true;
    }
  }

  Future<bool> _manejarRetroceso() async {
    if (_pasoActual > 0) {
      setState(() {
        _pasoActual--;
      });
      return false;
    }
    return await _manejarCancelacion();
  }

  Future<bool> _manejarCancelacion() async {
    if (_tieneCambios) {
      return await _mostrarDialogoCambiosSinGuardar();
    }

    _navegarDeVuelta();
    return true;
  }

  Future<bool> _mostrarDialogoCambiosSinGuardar() async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                const Icon(Icons.warning,
                    color: ColoresApp.advertencia, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    context.tr('cambios_sin_guardar'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('cambios_se_perderan'),
                  style: const TextStyle(fontSize: 16, height: 1.4),
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr('guardar_cambios_pregunta'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context, false),
                  icon: const Icon(Icons.edit, size: 20),
                  label: Text(
                    context.tr('continuar_editando'),
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ColoresApp.principal,
                    side:
                        const BorderSide(color: ColoresApp.principal, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context, true),
                  icon: const Icon(Icons.delete_outline, size: 20),
                  label: Text(
                    context.tr('descartar_cambios'),
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColoresApp.error,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _mostrarConfirmacionGuardado() async {
    if (!_tieneCambios) {
      _mostrarSnackBarInfo(context.tr('sin_cambios'));
      return;
    }

    final debeGuardar = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.save, color: ColoresApp.exitoso, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.tr('confirmar'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('guardar_cambios_pregunta'),
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('cambios_sin_guardar'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ColoresApp.fondo,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: ColoresApp.borde),
              ),
              child: _construirContenidoResumen(),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pop(context, false),
              icon: const Icon(Icons.cancel, size: 20),
              label: Text(
                context.tr('cancelar'),
                style: const TextStyle(fontSize: 16),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.check_circle, size: 20),
              label: Text(
                context.tr('guardar'),
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColoresApp.exitoso,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );

    if (debeGuardar == true) {
      _actualizarProducto();
    }
  }

  Future<void> _escanearCodigoBarras() async {
    _mostrarSnackBarInfo(context.tr('escanear_codigo_barras'));
  }

  Future<void> _actualizarProducto() async {
    if (!_claveFormulario.currentState!.validate()) return;

    final errores = _validarCamposRequeridos();
    if (errores.isNotEmpty) {
      _mostrarSnackBarError(errores.first);
      return;
    }

    setState(() {
      _estaCargando = true;
    });

    try {
      final proveedor = context.read<ProveedorProductos>();

      final productoActualizado = Producto(
        id: widget.producto.id,
        nombre: _controladorNombre.text.trim(),
        descripcion: _controladorDescripcion.text.trim().isEmpty
            ? null
            : _controladorDescripcion.text.trim(),
        idCategoria: _idCategoriaSeleccionada,
        codigoBarras: _controladorCodigoBarras.text.trim().isEmpty
            ? null
            : _controladorCodigoBarras.text.trim(),
        precioCosto: _controladorPrecioCosto.text.trim().isEmpty
            ? null
            : double.tryParse(_controladorPrecioCosto.text),
        precioVenta: double.parse(_controladorPrecioVenta.text),
        stockMinimo: _controladorStockMinimo.text.trim().isEmpty
            ? null
            : int.tryParse(_controladorStockMinimo.text),
        unidadMedida: _unidadMedidaSeleccionada,
      );

      final exito = await proveedor.actualizarProducto(productoActualizado);

      if (exito && mounted) {
        _mostrarSnackBarExito(context.tr('producto_actualizado'));
        _navegarDeVuelta();
      } else if (mounted) {
        _mostrarSnackBarError(
          proveedor.error ?? context.tr('error_actualizar_producto'),
        );
      }
    } catch (e) {
      if (mounted) {
        _mostrarSnackBarError('${context.tr('error_inesperado')}: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _estaCargando = false;
        });
      }
    }
  }

  List<String> _validarCamposRequeridos() {
    final errores = <String>[];

    if (_controladorNombre.text.trim().isEmpty) {
      errores.add(context.tr('campo_requerido'));
    }

    if (_controladorPrecioVenta.text.trim().isEmpty) {
      errores.add(context.tr('campo_requerido'));
    } else {
      final precio = double.tryParse(_controladorPrecioVenta.text);
      if (precio == null || precio <= 0) {
        errores.add(context.tr('invalido'));
      }
    }

    return errores;
  }

  // ✅ CORRECCIÓN PRINCIPAL: Usar la ruta correcta en español
  void _navegarDeVuelta() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/productos'); 
    }
  }

  void _mostrarSnackBarError(String mensaje) {
    _mostrarSnackBar(
      mensaje: mensaje,
      color: ColoresApp.error,
      icono: Icons.error,
    );
  }

  void _mostrarSnackBarExito(String mensaje) {
    _mostrarSnackBar(
      mensaje: mensaje,
      color: ColoresApp.exitoso,
      icono: Icons.check_circle,
    );
  }

  void _mostrarSnackBarInfo(String mensaje) {
    _mostrarSnackBar(
      mensaje: mensaje,
      color: ColoresApp.informacion,
      icono: Icons.info,
    );
  }

  void _mostrarSnackBar({
    required String mensaje,
    required Color color,
    required IconData icono,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icono, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                mensaje,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controladorNombre.dispose();
    _controladorDescripcion.dispose();
    _controladorCodigoBarras.dispose();
    _controladorPrecioCosto.dispose();
    _controladorPrecioVenta.dispose();
    _controladorStockMinimo.dispose();
    super.dispose();
  }
}