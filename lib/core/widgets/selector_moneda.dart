// lib/core/widgets/selector_moneda.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/colores_app.dart';
import '../providers/proveedor_moneda.dart';

class SelectorMoneda extends StatelessWidget {
  const SelectorMoneda({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProveedorMoneda>(
      builder: (context, proveedorMoneda, child) {
        return Card(
          elevation: 2,
          color: ColoresApp.fondoTarjeta,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: ColoresApp.exitoso.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        Icons.attach_money,
                        color: ColoresApp.exitoso,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Moneda',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: ColoresApp.textoPrincipal,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    border: Border.all(color: ColoresApp.borde),
                    borderRadius: BorderRadius.circular(6),
                    color: ColoresApp.fondo,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: proveedorMoneda.monedaActual,
                      isExpanded: true,
                      isDense: true,
                      icon: const Icon(
                        Icons.expand_more,
                        color: ColoresApp.textoSecundario,
                        size: 18,
                      ),
                      style: const TextStyle(
                        color: ColoresApp.textoPrincipal,
                        fontSize: 13,
                      ),
                      items: proveedorMoneda.monedasDisponibles
                          .map((codigoMoneda) {
                        final infoMoneda =
                            proveedorMoneda.obtenerInfoMoneda(codigoMoneda);
                        return DropdownMenuItem<String>(
                          value: codigoMoneda,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 24,
                                child: Text(
                                  infoMoneda['simbolo']!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: ColoresApp.exitoso,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  infoMoneda['nombre']!,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: ColoresApp.textoPrincipal,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (String? nuevaMoneda) {
                        if (nuevaMoneda != null) {
                          proveedorMoneda.establecerMoneda(nuevaMoneda);

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.check_circle,
                                      color: Colors.white, size: 16),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Moneda: ${proveedorMoneda.obtenerInfoMoneda(nuevaMoneda)['nombre']}',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ],
                              ),
                              backgroundColor: ColoresApp.exitoso,
                              duration: const Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Precios en ${proveedorMoneda.nombreMoneda}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: ColoresApp.textoSecundario,
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class SelectorMonedaCompacto extends StatelessWidget {
  final Function(String)? alCambiar;
  final bool mostrarTextoDescriptivo;

  const SelectorMonedaCompacto({
    super.key,
    this.alCambiar,
    this.mostrarTextoDescriptivo = true,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProveedorMoneda>(
      builder: (context, proveedorMoneda, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: ColoresApp.superficie,
            border: Border.all(color: ColoresApp.borde),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.monetization_on,
                color: ColoresApp.exitoso,
                size: 16,
              ),
              const SizedBox(width: 8),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: proveedorMoneda.monedaActual,
                  isDense: true,
                  style: const TextStyle(
                    color: ColoresApp.textoPrincipal,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  items: proveedorMoneda.monedasDisponibles.map((codigoMoneda) {
                    final infoMoneda =
                        proveedorMoneda.obtenerInfoMoneda(codigoMoneda);
                    return DropdownMenuItem<String>(
                      value: codigoMoneda,
                      child: Text(
                          '${infoMoneda['simbolo']} ${infoMoneda['nombre']}'),
                    );
                  }).toList(),
                  onChanged: (String? nuevaMoneda) {
                    if (nuevaMoneda != null) {
                      proveedorMoneda.establecerMoneda(nuevaMoneda);
                      alCambiar?.call(nuevaMoneda);
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class IndicadorMonedaActual extends StatelessWidget {
  final bool mostrarCodigo;
  final bool mostrarSimbolo;
  final double tamano;

  const IndicadorMonedaActual({
    super.key,
    this.mostrarCodigo = false,
    this.mostrarSimbolo = true,
    this.tamano = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProveedorMoneda>(
      builder: (context, proveedorMoneda, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: ColoresApp.exitoso.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: ColoresApp.exitoso.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (mostrarSimbolo) ...[
                Text(
                  proveedorMoneda.simboloMoneda,
                  style: TextStyle(
                    fontSize: tamano,
                    fontWeight: FontWeight.bold,
                    color: ColoresApp.exitoso,
                  ),
                ),
                if (mostrarCodigo) const SizedBox(width: 4),
              ],
              if (mostrarCodigo)
                Text(
                  proveedorMoneda.codigoMoneda,
                  style: TextStyle(
                    fontSize: tamano - 2,
                    fontWeight: FontWeight.w500,
                    color: ColoresApp.exitoso,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class ListaOpcionesMoneda extends StatelessWidget {
  final Function(String)? alSeleccionar;
  final String? monedaSeleccionada;

  const ListaOpcionesMoneda({
    super.key,
    this.alSeleccionar,
    this.monedaSeleccionada,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProveedorMoneda>(
      builder: (context, proveedorMoneda, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Seleccionar Moneda',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: ColoresApp.textoPrincipal,
              ),
            ),
            const SizedBox(height: 12),
            ...proveedorMoneda.opcionesMoneda.map((opcionMoneda) {
              final estaSeleccionada = monedaSeleccionada ==
                      opcionMoneda.codigo ||
                  (monedaSeleccionada == null && opcionMoneda.estaSeleccionada);

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  tileColor: estaSeleccionada
                      ? ColoresApp.exitoso.withOpacity(0.1)
                      : ColoresApp.superficie,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color: estaSeleccionada
                          ? ColoresApp.exitoso
                          : ColoresApp.borde,
                      width: estaSeleccionada ? 2 : 1,
                    ),
                  ),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: estaSeleccionada
                          ? ColoresApp.exitoso
                          : ColoresApp.textoSecundario,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        opcionMoneda.simbolo,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    opcionMoneda.nombre,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          estaSeleccionada ? FontWeight.bold : FontWeight.w500,
                      color: ColoresApp.textoPrincipal,
                    ),
                  ),
                  subtitle: Text(
                    opcionMoneda.codigo,
                    style: TextStyle(
                      fontSize: 14,
                      color: ColoresApp.textoSecundario,
                    ),
                  ),
                  trailing: estaSeleccionada
                      ? Icon(
                          Icons.check_circle,
                          color: ColoresApp.exitoso,
                          size: 24,
                        )
                      : null,
                  onTap: () {
                    proveedorMoneda.establecerMoneda(opcionMoneda.codigo);
                    alSeleccionar?.call(opcionMoneda.codigo);
                  },
                ),
              );
            }).toList(),
          ],
        );
      },
    );
  }
}
