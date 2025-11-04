// lib/features/products/widgets/formulario_producto.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/producto.dart';
import '../models/categoria.dart';
import '../providers/proveedor_productos.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/providers/proveedor_idioma.dart';

class FormularioProducto extends StatefulWidget {
  final Producto? producto;
  final Function(Producto) alEnviar;
  final VoidCallback? alCancelar;
  final bool estaEditando;
  final bool mostrarCamposStock;

  const FormularioProducto({
    super.key,
    this.producto,
    required this.alEnviar,
    this.alCancelar,
    this.estaEditando = false,
    this.mostrarCamposStock = true,
  });

  @override
  State<FormularioProducto> createState() => _EstadoFormularioProducto();
}

class _EstadoFormularioProducto extends State<FormularioProducto> {
  final _claveFormulario = GlobalKey<FormState>();

  late final TextEditingController _controladorNombre;
  late final TextEditingController _controladorDescripcion;
  late final TextEditingController _controladorCodigoBarras;
  late final TextEditingController _controladorPrecioCosto;
  late final TextEditingController _controladorPrecioVenta;
  late final TextEditingController _controladorStockMinimo;
  late final TextEditingController _controladorCantidadInicial;

  int? _idCategoriaSeleccionada;
  String _unidadMedidaSeleccionada = 'unidad';
  bool _estaCargando = false;

  @override
  void initState() {
    super.initState();
    _inicializarControladores();
    _cargarDatosIniciales();
  }

  void _inicializarControladores() {
    _controladorNombre =
        TextEditingController(text: widget.producto?.nombre ?? '');
    _controladorDescripcion =
        TextEditingController(text: widget.producto?.descripcion ?? '');
    _controladorCodigoBarras =
        TextEditingController(text: widget.producto?.codigoBarras ?? '');
    _controladorPrecioCosto = TextEditingController(
        text: widget.producto?.precioCosto?.toString() ?? '');
    _controladorPrecioVenta = TextEditingController(
        text: widget.producto?.precioVenta.toString() ?? '');
    _controladorStockMinimo = TextEditingController(
        text: widget.producto?.stockMinimo?.toString() ?? '5');
    _controladorCantidadInicial = TextEditingController(text: '0');

    _idCategoriaSeleccionada = widget.producto?.idCategoria;
    _unidadMedidaSeleccionada = widget.producto?.unidadMedida ?? 'unidad';
  }

  void _cargarDatosIniciales() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProveedorProductos>().cargarCategorias();
    });
  }

  @override
  Widget build(BuildContext context) {
    final proveedorIdioma = context.watch<ProveedorIdioma>();

    return Form(
      key: _claveFormulario,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _construirTituloFormulario(),
          const SizedBox(height: 24),
          _construirSeccionInformacionBasica(),
          const SizedBox(height: 20),
          _construirSeccionCodigos(),
          const SizedBox(height: 20),
          _construirSeccionPrecios(),
          const SizedBox(height: 20),
          if (widget.mostrarCamposStock) _construirSeccionStock(),
          const SizedBox(height: 32),
          _construirBotonesAccion(),
        ],
      ),
    );
  }

  Widget _construirTituloFormulario() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColoresApp.principal,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            widget.estaEditando ? Icons.edit : Icons.add_circle,
            size: 48,
            color: Colors.white,
          ),
          const SizedBox(height: 12),
          Text(
            widget.estaEditando ? 'Editar Producto' : 'Nuevo Producto',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirSeccionInformacionBasica() {
    return _construirTarjetaSeccion(
      titulo: 'Información del Producto',
      icono: Icons.inventory_2,
      hijos: [
        _construirCampoTextoGrande(
          controlador: _controladorNombre,
          etiqueta: 'Nombre del Producto',
          pista: 'Ej: Arroz Diana 1kg',
          icono: Icons.inventory_2,
          esRequerido: true,
          validador: (valor) {
            if (valor == null || valor.trim().isEmpty) {
              return 'El nombre es obligatorio';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        _construirCampoTextoGrande(
          controlador: _controladorDescripcion,
          etiqueta: 'Descripción (Opcional)',
          pista: 'Descripción del producto',
          icono: Icons.description,
          lineasMaximas: 3,
        ),
        const SizedBox(height: 20),
        _construirSelectorCategoria(),
      ],
    );
  }

  Widget _construirSeccionCodigos() {
    return _construirTarjetaSeccion(
      titulo: 'Códigos',
      icono: Icons.qr_code,
      hijos: [
        Row(
          children: [
            Expanded(
              child: _construirCampoTextoGrande(
                controlador: _controladorCodigoBarras,
                etiqueta: 'Código de Barras',
                pista: '7701234567890',
                icono: Icons.qr_code,
                tipoTeclado: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                color: ColoresApp.principal.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                onPressed: _escanearCodigoBarras,
                icon: const Icon(
                  Icons.qr_code_scanner,
                  size: 28,
                  color: ColoresApp.principal,
                ),
                tooltip: 'Escanear código',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _construirSeccionPrecios() {
    return _construirTarjetaSeccion(
      titulo: 'Precios',
      icono: Icons.attach_money,
      hijos: [
        Row(
          children: [
            Expanded(
              child: _construirCampoTextoGrande(
                controlador: _controladorPrecioCosto,
                etiqueta: 'Precio de Compra',
                pista: '0.00',
                icono: Icons.shopping_cart,
                textoPrefico: '\$ ',
                tipoTeclado:
                    const TextInputType.numberWithOptions(decimal: true),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _construirCampoTextoGrande(
                controlador: _controladorPrecioVenta,
                etiqueta: 'Precio de Venta',
                pista: '0.00',
                icono: Icons.sell,
                textoPrefico: '\$ ',
                tipoTeclado:
                    const TextInputType.numberWithOptions(decimal: true),
                esRequerido: true,
                validador: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Precio obligatorio';
                  }
                  final precio = double.tryParse(valor);
                  if (precio == null || precio <= 0) {
                    return 'Precio inválido';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
        if (_mostrarMargenGanancia()) ...[
          const SizedBox(height: 16),
          _construirIndicadorMargenGanancia(),
        ],
      ],
    );
  }

  Widget _construirSeccionStock() {
    return _construirTarjetaSeccion(
      titulo: 'Configuración de Stock',
      icono: Icons.inventory,
      hijos: [
        Row(
          children: [
            Expanded(
              child: _construirCampoTextoGrande(
                controlador: _controladorStockMinimo,
                etiqueta: 'Stock Mínimo',
                pista: '5',
                icono: Icons.warning,
                tipoTeclado: TextInputType.number,
                textoAyuda: 'Alerta cuando esté bajo',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _construirSelectorUnidad(),
            ),
          ],
        ),
        if (!widget.estaEditando) ...[
          const SizedBox(height: 20),
          _construirCampoTextoGrande(
            controlador: _controladorCantidadInicial,
            etiqueta: 'Cantidad Inicial',
            pista: '0',
            icono: Icons.add_box,
            tipoTeclado: TextInputType.number,
            esRequerido: true,
            validador: (valor) {
              if (valor == null || valor.trim().isEmpty) {
                return 'Cantidad obligatoria';
              }
              final cantidad = int.tryParse(valor);
              if (cantidad == null || cantidad < 0) {
                return 'Cantidad inválida';
              }
              return null;
            },
          ),
        ],
      ],
    );
  }

  Widget _construirTarjetaSeccion({
    required String titulo,
    required IconData icono,
    required List<Widget> hijos,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ColoresApp.principal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icono,
                    color: ColoresApp.principal,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ColoresApp.textoPrincipal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ...hijos,
          ],
        ),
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
    return TextFormField(
      controller: controlador,
      decoration: InputDecoration(
        labelText: esRequerido ? '$etiqueta *' : etiqueta,
        labelStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w500,
        ),
        hintText: pista,
        hintStyle: const TextStyle(fontSize: 16),
        prefixIcon: icono != null
            ? Icon(icono, size: 28, color: ColoresApp.principal)
            : null,
        prefixText: textoPrefico,
        helperText: textoAyuda,
        helperStyle: const TextStyle(fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: ColoresApp.borde,
            width: 2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: ColoresApp.principal,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: ColoresApp.superficieClara,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 20,
        ),
      ),
      style: const TextStyle(fontSize: 18),
      maxLines: lineasMaximas,
      keyboardType: tipoTeclado,
      validator: validador,
    );
  }

  Widget _construirSelectorCategoria() {
    return Consumer<ProveedorProductos>(
      builder: (context, proveedor, child) {
        return DropdownButtonFormField<int?>(
          value: _idCategoriaSeleccionada,
          decoration: InputDecoration(
            labelText: 'Categoría',
            labelStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
            prefixIcon: const Icon(
              Icons.category,
              size: 28,
              color: ColoresApp.principal,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(width: 2),
            ),
            filled: true,
            fillColor: ColoresApp.superficieClara,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 20,
            ),
          ),
          style: const TextStyle(
            fontSize: 18,
            color: ColoresApp.textoPrincipal,
          ),
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('Sin categoría'),
            ),
            ...proveedor.categorias.map((categoria) {
              return DropdownMenuItem<int?>(
                value: categoria.id,
                child: Text(categoria.nombre),
              );
            }),
          ],
          onChanged: (valor) {
            setState(() {
              _idCategoriaSeleccionada = valor;
            });
          },
        );
      },
    );
  }

  Widget _construirSelectorUnidad() {
    final unidades = [
      'unidad',
      'kilogramo',
      'gramo',
      'litro',
      'mililitro',
      'paquete',
      'caja',
      'docena',
    ];

    return DropdownButtonFormField<String>(
      value: _unidadMedidaSeleccionada,
      decoration: InputDecoration(
        labelText: 'Unidad',
        labelStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: const Icon(
          Icons.straighten,
          size: 28,
          color: ColoresApp.principal,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(width: 2),
        ),
        filled: true,
        fillColor: ColoresApp.superficieClara,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 20,
        ),
      ),
      style: const TextStyle(
        fontSize: 18,
        color: ColoresApp.textoPrincipal,
      ),
      items: unidades.map((unidad) {
        return DropdownMenuItem<String>(
          value: unidad,
          child: Text(unidad),
        );
      }).toList(),
      onChanged: (valor) {
        setState(() {
          _unidadMedidaSeleccionada = valor!;
        });
      },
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
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.trending_up, color: color, size: 28),
            const SizedBox(width: 12),
            Text(
              'Margen de ganancia: ${margen.toStringAsFixed(1)}%',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _construirBotonesAccion() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton.icon(
            onPressed: _estaCargando ? null : _manejarEnvio,
            icon: _estaCargando
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(
                    widget.estaEditando ? Icons.save : Icons.add_circle,
                    size: 28,
                  ),
            label: Text(
              widget.estaEditando ? 'Guardar Cambios' : 'Crear Producto',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: ColoresApp.principal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 60,
          child: OutlinedButton.icon(
            onPressed: _estaCargando ? null : widget.alCancelar,
            icon: const Icon(Icons.close, size: 28),
            label: const Text(
              'Cancelar',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: ColoresApp.textoSecundario,
              side: const BorderSide(
                color: ColoresApp.textoSecundario,
                width: 2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }

  bool _mostrarMargenGanancia() {
    return _controladorPrecioCosto.text.isNotEmpty &&
        _controladorPrecioVenta.text.isNotEmpty;
  }

  void _escanearCodigoBarras() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Función de escaneo próximamente'),
        backgroundColor: ColoresApp.informacion,
      ),
    );
  }

  void _manejarEnvio() {
    if (!_claveFormulario.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor complete todos los campos obligatorios'),
          backgroundColor: ColoresApp.error,
        ),
      );
      return;
    }

    setState(() {
      _estaCargando = true;
    });

    try {
      final producto = Producto(
        id: widget.producto?.id,
        nombre: _controladorNombre.text.trim(),
        descripcion: _controladorDescripcion.text.trim().isEmpty
            ? null
            : _controladorDescripcion.text.trim(),
        idCategoria: _idCategoriaSeleccionada,
        codigoBarras: _controladorCodigoBarras.text.trim().isEmpty
            ? null
            : _controladorCodigoBarras.text.trim(),
        precioCosto: double.tryParse(_controladorPrecioCosto.text),
        precioVenta: double.parse(_controladorPrecioVenta.text),
        stockMinimo: int.tryParse(_controladorStockMinimo.text),
        unidadMedida: _unidadMedidaSeleccionada,
        activo: true,
      );

      widget.alEnviar(producto);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: ColoresApp.error,
        ),
      );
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
    _controladorNombre.dispose();
    _controladorDescripcion.dispose();
    _controladorCodigoBarras.dispose();
    _controladorPrecioCosto.dispose();
    _controladorPrecioVenta.dispose();
    _controladorStockMinimo.dispose();
    _controladorCantidadInicial.dispose();
    super.dispose();
  }
}
