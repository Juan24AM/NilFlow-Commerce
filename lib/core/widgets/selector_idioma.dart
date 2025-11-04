// lib/core/widgets/selector_idioma.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/colores_app.dart';
import '../constants/tamanos_app.dart';
import '../providers/proveedor_idioma.dart';
import '../extensions/extensiones_contexto_build.dart';

class SelectorIdioma extends StatelessWidget {
  final bool mostrarComoBoton;
  final bool compacto;
  final bool mostrarTitulo;
  final EdgeInsets? relleno;

  const SelectorIdioma({
    super.key,
    this.mostrarComoBoton = false,
    this.compacto = false,
    this.mostrarTitulo = true,
    this.relleno,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProveedorIdioma>(
      builder: (context, proveedorIdioma, child) {
        if (!proveedorIdioma.estaInicializado) {
          return _construirEstadoCarga(proveedorIdioma);
        }

        if (mostrarComoBoton) {
          return _construirBoton(context, proveedorIdioma);
        } else {
          return _construirTarjeta(context, proveedorIdioma);
        }
      },
    );
  }

  Widget _construirEstadoCarga(ProveedorIdioma proveedorIdioma) {
    return mostrarComoBoton
        ? const SizedBox(width: 40, height: 40)
        : Card(
            child: Padding(
              padding: relleno ?? const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2)),
                  const SizedBox(width: 16),
                  Text(proveedorIdioma.traducir('cargando_idioma')),
                ],
              ),
            ),
          );
  }

  Widget _construirBoton(
      BuildContext context, ProveedorIdioma proveedorIdioma) {
    return IconButton(
      onPressed: () => _mostrarDialogoIdioma(context, proveedorIdioma),
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            proveedorIdioma.banderaIdiomaActual,
            style: const TextStyle(fontSize: 20),
          ),
          if (!compacto) ...[
            const SizedBox(width: 4),
            const Icon(Icons.arrow_drop_down, size: 16),
          ],
        ],
      ),
      tooltip: proveedorIdioma.traducir('cambiar_idioma'),
    );
  }

  Widget _construirTarjeta(
      BuildContext context, ProveedorIdioma proveedorIdioma) {
    return Card(
      child: InkWell(
        onTap: () => _mostrarDialogoIdioma(context, proveedorIdioma),
        borderRadius: BorderRadius.circular(TamanosApp.radioTarjeta),
        child: Padding(
          padding: relleno ?? const EdgeInsets.all(TamanosApp.paddingMedium),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(TamanosApp.paddingSmall),
                decoration: BoxDecoration(
                  color: ColoresApp.principal.withOpacity(0.1),
                  borderRadius:
                      BorderRadius.circular(TamanosApp.radioContenedor),
                ),
                child: const Icon(
                  Icons.language,
                  color: ColoresApp.principal,
                  size: TamanosApp.iconoLarge,
                ),
              ),
              const SizedBox(width: TamanosApp.paddingMedium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (mostrarTitulo)
                      Text(
                        proveedorIdioma.traducir('idioma'),
                        style: const TextStyle(
                          fontSize: TamanosApp.textoMedium,
                          color: ColoresApp.textoSecundario,
                        ),
                      ),
                    Text(
                      '${proveedorIdioma.banderaIdiomaActual} ${proveedorIdioma.nombreIdiomaActual}',
                      style: const TextStyle(
                        fontSize: TamanosApp.textoLarge,
                        fontWeight: FontWeight.w600,
                        color: ColoresApp.textoPrincipal,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: TamanosApp.iconoSmall,
                color: ColoresApp.textoTerciario,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarDialogoIdioma(
      BuildContext context, ProveedorIdioma proveedorIdioma) {
    showDialog(
      context: context,
      builder: (contextoDialogo) => Consumer<ProveedorIdioma>(
        builder: (context, provIdioma, child) {
          return AlertDialog(
            title: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.language,
                      color: ColoresApp.principal,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        provIdioma.traducir('seleccionar_idioma'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            content: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.8,
                maxHeight: MediaQuery.of(context).size.height * 0.5,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        provIdioma.traducir('elegir_idioma_preferido'),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    ...provIdioma.idiomasDisponibles.map((idioma) {
                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 4),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () async {
                              try {
                                final exito = await provIdioma
                                    .cambiarIdioma(idioma.codigo);
                                if (exito && contextoDialogo.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        provIdioma.traducir(
                                            'idioma_cambiado_exitosamente'),
                                      ),
                                      backgroundColor: ColoresApp.exitoso,
                                      duration: const Duration(seconds: 2),
                                    ),
                                  );
                                } else if (contextoDialogo.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        provIdioma
                                            .traducir('error_cambiar_idioma'),
                                      ),
                                      backgroundColor: ColoresApp.error,
                                      duration: const Duration(seconds: 3),
                                    ),
                                  );
                                }
                              } catch (e) {
                                if (contextoDialogo.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '${provIdioma.traducir('error_cambiar_idioma')}: $e',
                                      ),
                                      backgroundColor: ColoresApp.error,
                                      duration: const Duration(seconds: 3),
                                    ),
                                  );
                                }
                              }

                              if (contextoDialogo.mounted) {
                                Navigator.pop(contextoDialogo);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 12,
                              ),
                              decoration: idioma.estaSeleccionado
                                  ? BoxDecoration(
                                      color:
                                          ColoresApp.principal.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: ColoresApp.principal
                                            .withOpacity(0.3),
                                        width: 1,
                                      ),
                                    )
                                  : null,
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    alignment: Alignment.center,
                                    child: Text(
                                      idioma.bandera,
                                      style: const TextStyle(fontSize: 20),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      idioma.nombre,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: idioma.estaSeleccionado
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                        color: idioma.estaSeleccionado
                                            ? ColoresApp.principal
                                            : ColoresApp.textoPrincipal,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ),
                                  if (idioma.estaSeleccionado)
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: const BoxDecoration(
                                        color: ColoresApp.principal,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(contextoDialogo),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                ),
                child: Text(
                  provIdioma.traducir('cerrar'),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
            contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          );
        },
      ),
    );
  }
}

class SelectorIdiomaPopup extends StatelessWidget {
  const SelectorIdiomaPopup({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProveedorIdioma>(
      builder: (context, proveedorIdioma, child) {
        if (!proveedorIdioma.estaInicializado) {
          return const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          );
        }

        return PopupMenuButton<String>(
          icon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                proveedorIdioma.banderaIdiomaActual,
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.arrow_drop_down,
                color: Colors.white,
                size: 16,
              ),
            ],
          ),
          tooltip: proveedorIdioma.traducir('cambiar_idioma'),
          onSelected: (String codigoIdioma) async {
            try {
              final exito = await proveedorIdioma.cambiarIdioma(codigoIdioma);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(exito
                        ? proveedorIdioma
                            .traducir('idioma_cambiado_exitosamente')
                        : proveedorIdioma.traducir('error_cambiar_idioma')),
                    backgroundColor:
                        exito ? ColoresApp.exitoso : ColoresApp.error,
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content:
                        Text(proveedorIdioma.traducir('error_cambiar_idioma')),
                    backgroundColor: ColoresApp.error,
                  ),
                );
              }
            }
          },
          itemBuilder: (BuildContext context) {
            return proveedorIdioma.idiomasDisponibles.map((opcion) {
              return PopupMenuItem<String>(
                value: opcion.codigo,
                child: Row(
                  children: [
                    Text(
                      opcion.bandera,
                      style: const TextStyle(fontSize: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        opcion.nombre,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: opcion.estaSeleccionado
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: opcion.estaSeleccionado
                              ? ColoresApp.principal
                              : ColoresApp.textoPrincipal,
                        ),
                      ),
                    ),
                    if (opcion.estaSeleccionado)
                      const Icon(
                        Icons.check,
                        color: ColoresApp.principal,
                        size: 18,
                      ),
                  ],
                ),
              );
            }).toList();
          },
        );
      },
    );
  }
}

class BotonCambiarIdioma extends StatelessWidget {
  const BotonCambiarIdioma({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProveedorIdioma>(
      builder: (context, proveedorIdioma, child) {
        if (!proveedorIdioma.estaInicializado) {
          return const CircularProgressIndicator();
        }

        return FloatingActionButton.small(
          onPressed: () => _ciclarEntreIdiomas(context, proveedorIdioma),
          backgroundColor: ColoresApp.principal,
          foregroundColor: Colors.white,
          tooltip: proveedorIdioma.traducir('cambiar_idioma'),
          child: Text(
            proveedorIdioma.banderaIdiomaActual,
            style: const TextStyle(fontSize: 16),
          ),
        );
      },
    );
  }

  void _ciclarEntreIdiomas(
      BuildContext context, ProveedorIdioma proveedorIdioma) async {
    final idiomas = proveedorIdioma.idiomasDisponibles;
    final indiceActual =
        idiomas.indexWhere((idioma) => idioma.estaSeleccionado);
    final indiceSiguiente = (indiceActual + 1) % idiomas.length;
    final siguienteIdioma = idiomas[indiceSiguiente];

    try {
      final exito = await proveedorIdioma.cambiarIdioma(siguienteIdioma.codigo);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(exito
                ? proveedorIdioma.traducir('idioma_cambiado_exitosamente')
                : proveedorIdioma.traducir('error_cambiar_idioma')),
            backgroundColor: exito ? ColoresApp.exitoso : ColoresApp.error,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(proveedorIdioma.traducir('error_cambiar_idioma')),
            backgroundColor: ColoresApp.error,
          ),
        );
      }
    }
  }
}

class IndicadorIdiomaCompacto extends StatelessWidget {
  final bool mostrarNombre;
  final double tamanoIcono;

  const IndicadorIdiomaCompacto({
    super.key,
    this.mostrarNombre = false,
    this.tamanoIcono = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProveedorIdioma>(
      builder: (context, proveedorIdioma, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: ColoresApp.principal.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: ColoresApp.principal.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                proveedorIdioma.banderaIdiomaActual,
                style: TextStyle(fontSize: tamanoIcono),
              ),
              if (mostrarNombre) ...[
                const SizedBox(width: 4),
                Text(
                  proveedorIdioma.nombreIdiomaActual,
                  style: TextStyle(
                    fontSize: tamanoIcono - 2,
                    fontWeight: FontWeight.w500,
                    color: ColoresApp.principal,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class ListaSeleccionIdioma extends StatelessWidget {
  final Function(String)? alSeleccionar;
  final String? idiomaSeleccionado;

  const ListaSeleccionIdioma({
    super.key,
    this.alSeleccionar,
    this.idiomaSeleccionado,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ProveedorIdioma>(
      builder: (context, proveedorIdioma, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              proveedorIdioma.traducir('seleccionar_idioma'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: ColoresApp.textoPrincipal,
              ),
            ),
            const SizedBox(height: 12),
            ...proveedorIdioma.idiomasDisponibles.map((opcionIdioma) {
              final estaSeleccionado = idiomaSeleccionado ==
                      opcionIdioma.codigo ||
                  (idiomaSeleccionado == null && opcionIdioma.estaSeleccionado);

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  tileColor: estaSeleccionado
                      ? ColoresApp.principal.withOpacity(0.1)
                      : ColoresApp.superficie,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color: estaSeleccionado
                          ? ColoresApp.principal
                          : ColoresApp.borde,
                      width: estaSeleccionado ? 2 : 1,
                    ),
                  ),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: estaSeleccionado
                          ? ColoresApp.principal
                          : ColoresApp.textoSecundario,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        opcionIdioma.bandera,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    opcionIdioma.nombre,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          estaSeleccionado ? FontWeight.bold : FontWeight.w500,
                      color: ColoresApp.textoPrincipal,
                    ),
                  ),
                  subtitle: Text(
                    opcionIdioma.codigo.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 14,
                      color: ColoresApp.textoSecundario,
                    ),
                  ),
                  trailing: estaSeleccionado
                      ? const Icon(
                          Icons.check_circle,
                          color: ColoresApp.principal,
                          size: 24,
                        )
                      : null,
                  onTap: () {
                    proveedorIdioma.cambiarIdioma(opcionIdioma.codigo);
                    alSeleccionar?.call(opcionIdioma.codigo);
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
