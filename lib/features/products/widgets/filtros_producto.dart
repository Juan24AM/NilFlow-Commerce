// lib/features/products/widgets/filtros_producto.dart
import 'package:flutter/material.dart';
import '../models/categoria.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/constants/tamanos_app.dart';
import '../../../core/providers/proveedor_idioma.dart';
import 'package:provider/provider.dart';

class FiltrosProducto extends StatelessWidget {
  final TextEditingController controladorBusqueda;
  final int? idCategoriaSeleccionada;
  final bool mostrarSoloStockBajo;
  final bool mostrarSinStock;
  final String ordenarPor;
  final List<Categoria> categorias;
  final Function(String) alCambiarBusqueda;
  final Function(int?) alCambiarCategoria;
  final Function(bool) alCambiarStockBajo;
  final Function(bool) alCambiarSinStock;
  final Function(String) alCambiarOrden;
  final VoidCallback alLimpiarFiltros;

  const FiltrosProducto({
    super.key,
    required this.controladorBusqueda,
    required this.idCategoriaSeleccionada,
    required this.mostrarSoloStockBajo,
    required this.mostrarSinStock,
    required this.ordenarPor,
    required this.categorias,
    required this.alCambiarBusqueda,
    required this.alCambiarCategoria,
    required this.alCambiarStockBajo,
    required this.alCambiarSinStock,
    required this.alCambiarOrden,
    required this.alLimpiarFiltros,
  });

  @override
  Widget build(BuildContext context) {
    final proveedorIdioma = context.watch<ProveedorIdioma>();
    final tieneFiltrosActivos = _tieneFiltrosActivos();

    return Container(
      color: ColoresApp.superficie,
      padding: const EdgeInsets.only(bottom: TamanosApp.paddingSmall),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(TamanosApp.paddingMedium),
            child: TextField(
              controller: controladorBusqueda,
              decoration: InputDecoration(
                hintText: 'Buscar productos...',
                hintStyle: const TextStyle(fontSize: TamanosApp.textoLarge),
                prefixIcon:
                    const Icon(Icons.search, size: TamanosApp.iconoLarge),
                suffixIcon: controladorBusqueda.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear,
                            size: TamanosApp.iconoMedium),
                        onPressed: () {
                          controladorBusqueda.clear();
                          alCambiarBusqueda('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: ColoresApp.fondo,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: TamanosApp.paddingLarge,
                  vertical: TamanosApp.paddingMedium,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(TamanosApp.radioInput),
                  borderSide: BorderSide.none,
                ),
              ),
              style: const TextStyle(fontSize: TamanosApp.textoLarge),
              onChanged: alCambiarBusqueda,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: TamanosApp.paddingMedium),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _mostrarDialogoFiltros(context, proveedorIdioma),
                    icon: const Icon(Icons.filter_list,
                        size: TamanosApp.iconoMedium),
                    label: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Filtros',
                          style: TextStyle(fontSize: TamanosApp.textoLarge),
                        ),
                        if (tieneFiltrosActivos) ...[
                          const SizedBox(width: TamanosApp.paddingSmall),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: TamanosApp.paddingSmall,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: ColoresApp.principal,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              _obtenerContadorFiltrosActivos().toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: TamanosApp.textoSmall,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          vertical: TamanosApp.paddingMedium),
                      side: BorderSide(
                        color: tieneFiltrosActivos
                            ? ColoresApp.principal
                            : ColoresApp.divisor,
                        width: tieneFiltrosActivos ? 2 : 1,
                      ),
                      backgroundColor: tieneFiltrosActivos
                          ? ColoresApp.principal.withOpacity(0.05)
                          : Colors.transparent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (tieneFiltrosActivos)
            Container(
              height: 40,
              margin: const EdgeInsets.only(top: TamanosApp.paddingSmall),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: TamanosApp.paddingMedium),
                children: [
                  if (idCategoriaSeleccionada != null)
                    Padding(
                      padding:
                          const EdgeInsets.only(right: TamanosApp.paddingSmall),
                      child: Chip(
                        label: Text(
                          categorias
                              .firstWhere(
                                (c) => c.id == idCategoriaSeleccionada,
                                orElse: () => Categoria(nombre: 'Categoría'),
                              )
                              .nombre,
                          style:
                              const TextStyle(fontSize: TamanosApp.textoMedium),
                        ),
                        onDeleted: () => alCambiarCategoria(null),
                        deleteIcon: const Icon(Icons.close,
                            size: TamanosApp.iconoSmall),
                        backgroundColor: ColoresApp.principal.withOpacity(0.1),
                        deleteIconColor: ColoresApp.principal,
                      ),
                    ),
                  if (mostrarSoloStockBajo)
                    Padding(
                      padding:
                          const EdgeInsets.only(right: TamanosApp.paddingSmall),
                      child: Chip(
                        label: const Text(
                          'Stock Bajo',
                          style: TextStyle(fontSize: TamanosApp.textoMedium),
                        ),
                        onDeleted: () => alCambiarStockBajo(false),
                        deleteIcon: const Icon(Icons.close,
                            size: TamanosApp.iconoSmall),
                        backgroundColor:
                            ColoresApp.advertencia.withOpacity(0.2),
                        deleteIconColor: ColoresApp.advertencia,
                      ),
                    ),
                  if (mostrarSinStock)
                    Padding(
                      padding:
                          const EdgeInsets.only(right: TamanosApp.paddingSmall),
                      child: Chip(
                        label: const Text(
                          'Sin Stock',
                          style: TextStyle(fontSize: TamanosApp.textoMedium),
                        ),
                        onDeleted: () => alCambiarSinStock(false),
                        deleteIcon: const Icon(Icons.close,
                            size: TamanosApp.iconoSmall),
                        backgroundColor: ColoresApp.error.withOpacity(0.2),
                        deleteIconColor: ColoresApp.error,
                      ),
                    ),
                  if (ordenarPor != 'nombre')
                    Padding(
                      padding:
                          const EdgeInsets.only(right: TamanosApp.paddingSmall),
                      child: Chip(
                        label: Text(
                          _obtenerEtiquetaOrden(ordenarPor),
                          style:
                              const TextStyle(fontSize: TamanosApp.textoMedium),
                        ),
                        onDeleted: () => alCambiarOrden('nombre'),
                        deleteIcon: const Icon(Icons.close,
                            size: TamanosApp.iconoSmall),
                        backgroundColor: ColoresApp.acento.withOpacity(0.1),
                        deleteIconColor: ColoresApp.acento,
                      ),
                    ),
                  Padding(
                    padding:
                        const EdgeInsets.only(right: TamanosApp.paddingSmall),
                    child: ActionChip(
                      label: const Text(
                        'Limpiar todo',
                        style: TextStyle(fontSize: TamanosApp.textoMedium),
                      ),
                      onPressed: alLimpiarFiltros,
                      backgroundColor: ColoresApp.error.withOpacity(0.1),
                      labelStyle: const TextStyle(color: ColoresApp.error),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  bool _tieneFiltrosActivos() {
    return controladorBusqueda.text.isNotEmpty ||
        idCategoriaSeleccionada != null ||
        mostrarSoloStockBajo ||
        mostrarSinStock ||
        ordenarPor != 'nombre';
  }

  int _obtenerContadorFiltrosActivos() {
    int contador = 0;
    if (idCategoriaSeleccionada != null) contador++;
    if (mostrarSoloStockBajo) contador++;
    if (mostrarSinStock) contador++;
    if (ordenarPor != 'nombre') contador++;
    return contador;
  }

  String _obtenerEtiquetaOrden(String orden) {
    switch (orden) {
      case 'stock':
        return 'Ordenar por Stock';
      case 'precio':
        return 'Ordenar por Precio';
      default:
        return 'Ordenar por Nombre';
    }
  }

  void _mostrarDialogoFiltros(
      BuildContext context, ProveedorIdioma proveedorIdioma) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _DialogoFiltros(
        idCategoriaSeleccionada: idCategoriaSeleccionada,
        mostrarSoloStockBajo: mostrarSoloStockBajo,
        mostrarSinStock: mostrarSinStock,
        ordenarPor: ordenarPor,
        categorias: categorias,
        alCambiarCategoria: alCambiarCategoria,
        alCambiarStockBajo: alCambiarStockBajo,
        alCambiarSinStock: alCambiarSinStock,
        alCambiarOrden: alCambiarOrden,
        alLimpiarFiltros: alLimpiarFiltros,
        proveedorIdioma: proveedorIdioma,
      ),
    );
  }
}

class _DialogoFiltros extends StatefulWidget {
  final int? idCategoriaSeleccionada;
  final bool mostrarSoloStockBajo;
  final bool mostrarSinStock;
  final String ordenarPor;
  final List<Categoria> categorias;
  final Function(int?) alCambiarCategoria;
  final Function(bool) alCambiarStockBajo;
  final Function(bool) alCambiarSinStock;
  final Function(String) alCambiarOrden;
  final VoidCallback alLimpiarFiltros;
  final ProveedorIdioma proveedorIdioma;

  const _DialogoFiltros({
    required this.idCategoriaSeleccionada,
    required this.mostrarSoloStockBajo,
    required this.mostrarSinStock,
    required this.ordenarPor,
    required this.categorias,
    required this.alCambiarCategoria,
    required this.alCambiarStockBajo,
    required this.alCambiarSinStock,
    required this.alCambiarOrden,
    required this.alLimpiarFiltros,
    required this.proveedorIdioma,
  });

  @override
  State<_DialogoFiltros> createState() => _EstadoDialogoFiltros();
}

class _EstadoDialogoFiltros extends State<_DialogoFiltros> {
  late int? _idCategoriaTemporal;
  late bool _mostrarStockBajoTemporal;
  late bool _mostrarSinStockTemporal;
  late String _ordenTemporal;

  @override
  void initState() {
    super.initState();
    _idCategoriaTemporal = widget.idCategoriaSeleccionada;
    _mostrarStockBajoTemporal = widget.mostrarSoloStockBajo;
    _mostrarSinStockTemporal = widget.mostrarSinStock;
    _ordenTemporal = widget.ordenarPor;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: ColoresApp.fondoTarjeta,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(TamanosApp.radioTarjeta * 2),
          topRight: Radius.circular(TamanosApp.radioTarjeta * 2),
        ),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: TamanosApp.paddingMedium),
              width: 60,
              height: 5,
              decoration: BoxDecoration(
                color: ColoresApp.textoTerciario.withOpacity(0.3),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(TamanosApp.paddingLarge),
              child: Row(
                children: [
                  const Icon(Icons.filter_list,
                      size: TamanosApp.iconoExtraLarge),
                  const SizedBox(width: TamanosApp.paddingMedium),
                  const Expanded(
                    child: Text(
                      'Filtros',
                      style: TextStyle(
                        fontSize: TamanosApp.textoExtraLarge,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: TamanosApp.iconoLarge),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(
                    horizontal: TamanosApp.paddingLarge),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _construirTituloSeccion('Categoría'),
                    Card(
                      child: Column(
                        children: [
                          RadioListTile<int?>(
                            value: null,
                            groupValue: _idCategoriaTemporal,
                            title: const Text(
                              'Todas las categorías',
                              style: TextStyle(fontSize: TamanosApp.textoLarge),
                            ),
                            onChanged: (valor) {
                              setState(() => _idCategoriaTemporal = valor);
                            },
                          ),
                          if (widget.categorias.isNotEmpty)
                            const Divider(height: 1),
                          ...widget.categorias.map((categoria) =>
                              RadioListTile<int?>(
                                value: categoria.id,
                                groupValue: _idCategoriaTemporal,
                                title: Text(
                                  categoria.nombre,
                                  style: const TextStyle(
                                      fontSize: TamanosApp.textoLarge),
                                ),
                                onChanged: (valor) {
                                  setState(() => _idCategoriaTemporal = valor);
                                },
                              )),
                        ],
                      ),
                    ),
                    const SizedBox(height: TamanosApp.paddingLarge),
                    _construirTituloSeccion('Estado del Stock'),
                    Card(
                      child: Column(
                        children: [
                          CheckboxListTile(
                            value: _mostrarStockBajoTemporal,
                            title: const Text(
                              'Solo stock bajo',
                              style: TextStyle(fontSize: TamanosApp.textoLarge),
                            ),
                            secondary: const Icon(Icons.warning,
                                color: ColoresApp.advertencia),
                            onChanged: (valor) {
                              setState(() =>
                                  _mostrarStockBajoTemporal = valor ?? false);
                            },
                          ),
                          const Divider(height: 1),
                          CheckboxListTile(
                            value: _mostrarSinStockTemporal,
                            title: const Text(
                              'Solo sin stock',
                              style: TextStyle(fontSize: TamanosApp.textoLarge),
                            ),
                            secondary: const Icon(Icons.remove_circle,
                                color: ColoresApp.error),
                            onChanged: (valor) {
                              setState(() =>
                                  _mostrarSinStockTemporal = valor ?? false);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: TamanosApp.paddingLarge),
                    _construirTituloSeccion('Ordenar por'),
                    Card(
                      child: Column(
                        children: [
                          RadioListTile<String>(
                            value: 'nombre',
                            groupValue: _ordenTemporal,
                            title: const Text(
                              'Nombre',
                              style: TextStyle(fontSize: TamanosApp.textoLarge),
                            ),
                            secondary: const Icon(Icons.sort_by_alpha),
                            onChanged: (valor) {
                              setState(() => _ordenTemporal = valor!);
                            },
                          ),
                          const Divider(height: 1),
                          RadioListTile<String>(
                            value: 'stock',
                            groupValue: _ordenTemporal,
                            title: const Text(
                              'Stock',
                              style: TextStyle(fontSize: TamanosApp.textoLarge),
                            ),
                            secondary: const Icon(Icons.inventory),
                            onChanged: (valor) {
                              setState(() => _ordenTemporal = valor!);
                            },
                          ),
                          const Divider(height: 1),
                          RadioListTile<String>(
                            value: 'precio',
                            groupValue: _ordenTemporal,
                            title: const Text(
                              'Precio',
                              style: TextStyle(fontSize: TamanosApp.textoLarge),
                            ),
                            secondary: const Icon(Icons.attach_money),
                            onChanged: (valor) {
                              setState(() => _ordenTemporal = valor!);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: TamanosApp.paddingExtraLarge),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(TamanosApp.paddingLarge),
              decoration: BoxDecoration(
                color: ColoresApp.superficie,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _idCategoriaTemporal = null;
                          _mostrarStockBajoTemporal = false;
                          _mostrarSinStockTemporal = false;
                          _ordenTemporal = 'nombre';
                        });
                        widget.alLimpiarFiltros();
                        Navigator.pop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            vertical: TamanosApp.paddingLarge),
                      ),
                      child: const Text(
                        'Limpiar',
                        style: TextStyle(fontSize: TamanosApp.textoLarge),
                      ),
                    ),
                  ),
                  const SizedBox(width: TamanosApp.paddingMedium),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        widget.alCambiarCategoria(_idCategoriaTemporal);
                        widget.alCambiarStockBajo(_mostrarStockBajoTemporal);
                        widget.alCambiarSinStock(_mostrarSinStockTemporal);
                        widget.alCambiarOrden(_ordenTemporal);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            vertical: TamanosApp.paddingLarge),
                      ),
                      child: const Text(
                        'Aplicar',
                        style: TextStyle(fontSize: TamanosApp.textoLarge),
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

  Widget _construirTituloSeccion(String titulo) {
    return Padding(
      padding: const EdgeInsets.only(bottom: TamanosApp.paddingMedium),
      child: Text(
        titulo,
        style: const TextStyle(
          fontSize: TamanosApp.textoLarge,
          fontWeight: FontWeight.bold,
          color: ColoresApp.textoPrincipal,
        ),
      ),
    );
  }
}
