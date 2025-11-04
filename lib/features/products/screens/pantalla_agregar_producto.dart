// lib/features/products/screens/pantalla_agregar_producto.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/proveedor_productos.dart';
import '../models/producto.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/extensions/extensiones_contexto_build.dart';

class PantallaAgregarProducto extends StatefulWidget {
  const PantallaAgregarProducto({super.key});

  @override
  State<PantallaAgregarProducto> createState() =>
      _EstadoPantallaAgregarProducto();
}

class _EstadoPantallaAgregarProducto extends State<PantallaAgregarProducto> {
  final _claveFormulario = GlobalKey<FormState>();
  final _controladorNombre = TextEditingController();
  final _controladorDescripcion = TextEditingController();
  final _controladorCodigoBarras = TextEditingController();
  final _controladorPrecioCosto = TextEditingController();
  final _controladorPrecioVenta = TextEditingController();
  final _controladorStockMinimo = TextEditingController();
  final _controladorCantidadInicial = TextEditingController();
  final _controladorObservaciones = TextEditingController();

  int? _idCategoriaSeleccionada;
  String _unidadMedidaSeleccionada = 'unidad';
  DateTime? _fechaVencimiento;
  bool _estaCargando = false;
  bool _tieneCambios = false;
  int _pasoActual = 0;

  static const _unidadesMedida = [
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProveedorProductos>().cargarCategorias();
    });

    _configurarListeners();
  }

  void _configurarListeners() {
    _controladorNombre.addListener(_alCambiarCampo);
    _controladorDescripcion.addListener(_alCambiarCampo);
    _controladorCodigoBarras.addListener(_alCambiarCampo);
    _controladorPrecioCosto.addListener(_alCambiarCampo);
    _controladorPrecioVenta.addListener(_alCambiarCampo);
    _controladorStockMinimo.addListener(_alCambiarCampo);
    _controladorCantidadInicial.addListener(_alCambiarCampo);
    _controladorObservaciones.addListener(_alCambiarCampo);
  }

  void _alCambiarCampo() {
    if (!_tieneCambios) {
      setState(() {
        _tieneCambios = true;
      });
    }
  }

  void _alCambiarCategoria(int? valor) {
    setState(() {
      _idCategoriaSeleccionada = valor;
      _tieneCambios = true;
    });
  }

  void _alCambiarUnidad(String valor) {
    setState(() {
      _unidadMedidaSeleccionada = valor;
      _tieneCambios = true;
    });
  }

  void _alCambiarFecha(DateTime? fecha) {
    setState(() {
      _fechaVencimiento = fecha;
      _tieneCambios = true;
    });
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
        context.tr('agregar_producto'),
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: ColoresApp.principal,
      foregroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.close),
        onPressed: _manejarCancelacion,
      ),
      actions: [
        if (_pasoActual == 2)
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
        return _construirPasoStock();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _construirPasoInformacionBasica() {
    return Column(
      children: [
        _construirCampoTextoGrande(
          controlador: _controladorNombre,
          etiqueta: context.tr('nombre_producto'),
          sugerencia: 'Rice 1kg / Riso 1kg / Arroz 1kg',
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

  Widget _construirPasoStock() {
    return Column(
      children: [
        _construirCampoTextoGrande(
          controlador: _controladorCantidadInicial,
          etiqueta: context.tr('cantidad_inicial'),
          sugerencia: '0',
          icono: Icons.inventory,
          tipoTeclado: TextInputType.number,
          esRequerido: true,
          validador: (valor) {
            if (valor == null || valor.trim().isEmpty) {
              return context.tr('campo_requerido');
            }
            final cantidad = int.tryParse(valor);
            if (cantidad == null || cantidad < 0) {
              return context.tr('invalido');
            }
            return null;
          },
        ),
        const SizedBox(height: 24),
        _construirSeccionUnidad(),
        const SizedBox(height: 24),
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
        _construirSeccionVencimiento(),
        const SizedBox(height: 24),
        _construirCampoTextoGrande(
          controlador: _controladorObservaciones,
          etiqueta: '${context.tr('notas')} (${context.tr('campo_opcional')})',
          sugerencia: context.tr('observaciones'),
          icono: Icons.note,
          lineasMaximas: 3,
        ),
        const SizedBox(height: 32),
        _construirResumenProducto(),
      ],
    );
  }

  Widget _construirResumenProducto() {
    if (_controladorNombre.text.isEmpty &&
        _controladorPrecioVenta.text.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColoresApp.principal.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColoresApp.principal.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.summarize, color: ColoresApp.principal),
              const SizedBox(width: 12),
              Text(
                context.tr('detalles_producto'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ColoresApp.principal,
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
    return Column(
      children: [
        if (_controladorNombre.text.isNotEmpty)
          _construirFilaResumen(
              context.tr('nombre_producto'), _controladorNombre.text),
        if (_controladorDescripcion.text.isNotEmpty)
          _construirFilaResumen(
              context.tr('descripcion'), _controladorDescripcion.text),
        if (_controladorPrecioVenta.text.isNotEmpty)
          _construirFilaResumen(
              context.tr('precio_venta'), '\$${_controladorPrecioVenta.text}'),
        if (_controladorPrecioCosto.text.isNotEmpty)
          _construirFilaResumen(
              context.tr('precio_compra'), '\$${_controladorPrecioCosto.text}'),
        if (_controladorCantidadInicial.text.isNotEmpty)
          _construirFilaResumen(context.tr('cantidad_inicial'),
              '${_controladorCantidadInicial.text} $_unidadMedidaSeleccionada'),
        if (_controladorStockMinimo.text.isNotEmpty)
          _construirFilaResumen(context.tr('stock_minimo'),
              '${_controladorStockMinimo.text} $_unidadMedidaSeleccionada'),
        if (_fechaVencimiento != null)
          _construirFilaResumen(context.tr('fecha_vencimiento'),
              context.formatDate(_fechaVencimiento!)),
        if (_controladorObservaciones.text.isNotEmpty)
          _construirFilaResumen(
              context.tr('observaciones'), _controladorObservaciones.text),
      ],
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
            items: _unidadesMedida.map((unidad) {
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
          Row(
            children: [
              const Icon(Icons.calendar_today,
                  size: 24, color: ColoresApp.principal),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  '${context.tr('fecha_vencimiento')} (${context.tr('campo_opcional')})',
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
                        ? context.formatDate(_fechaVencimiento!)
                        : context.tr('seleccionar_fecha'),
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
              onPressed: () => _alCambiarFecha(null),
              icon: const Icon(Icons.clear, size: 18),
              label: Text(context.tr('remover_fecha')),
              style: TextButton.styleFrom(
                foregroundColor: ColoresApp.error,
              ),
            ),
          ],
        ],
      ),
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
                    : context.tr('crear_producto'),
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

    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/productos');
    }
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
                    context.tr('cambios_sin_guardar_producto'),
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
    final debeGuardar = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.add_circle, color: ColoresApp.exitoso, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.tr('crear_producto'),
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
              context.tr('confirmar'),
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('detalles_producto'),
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
                context.tr('crear_producto'),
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
      _guardarProducto();
    }
  }

  Future<void> _escanearCodigoBarras() async {
    _mostrarSnackBarInfo(context.tr('escanear_codigo_barras'));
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
      _alCambiarFecha(fecha);
    }
  }

  Future<void> _guardarProducto() async {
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

      final producto = Producto(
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

      final cantidadInicial =
          int.tryParse(_controladorCantidadInicial.text) ?? 0;
      final observaciones = _controladorObservaciones.text.trim().isEmpty
          ? null
          : _controladorObservaciones.text.trim();

      final exito = await proveedor.agregarProductoConStockInicial(
        producto: producto,
        numeroLote: null,
        cantidadInicial: cantidadInicial,
        fechaVencimiento: _fechaVencimiento,
        observaciones: observaciones,
      );

      if (exito && mounted) {
        _mostrarSnackBarExito(context.tr('producto_creado'));
        _navegarDeVuelta();
      } else if (mounted) {
        _mostrarSnackBarError(
          proveedor.error ?? context.tr('error_crear_producto'),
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

    if (_controladorCantidadInicial.text.trim().isEmpty) {
      errores.add(context.tr('campo_requerido'));
    } else {
      final cantidad = int.tryParse(_controladorCantidadInicial.text);
      if (cantidad == null || cantidad < 0) {
        errores.add(context.tr('invalido'));
      }
    }

    return errores;
  }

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
    _controladorCantidadInicial.dispose();
    _controladorObservaciones.dispose();
    super.dispose();
  }
}
