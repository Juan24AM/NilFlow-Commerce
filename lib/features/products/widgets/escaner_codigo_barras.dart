// lib/features/products/widgets/escaner_codigo_barras.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/colores_app.dart';
import '../../../core/extensions/extensiones_contexto_build.dart';

class EscanerCodigoBarras extends StatefulWidget {
  const EscanerCodigoBarras({super.key});

  @override
  State<EscanerCodigoBarras> createState() => _EstadoEscanerCodigoBarras();
}

class _EstadoEscanerCodigoBarras extends State<EscanerCodigoBarras>
    with TickerProviderStateMixin {
  final _controladorCodigo = TextEditingController();
  late AnimationController _controladorAnimacion;
  late Animation<double> _animacion;
  bool _estaEscaneando = false;

  @override
  void initState() {
    super.initState();
    _controladorAnimacion = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _animacion = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controladorAnimacion,
      curve: Curves.easeInOut,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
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
            width: 60,
            height: 6,
            decoration: BoxDecoration(
              color: ColoresApp.textoTerciario,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(
                  Icons.qr_code_scanner,
                  size: 32,
                  color: ColoresApp.principal,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    context.tr('escanear_codigo'),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, size: 28),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: ColoresApp.principal,
                          width: 2,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.qr_code_2,
                                  size: 120,
                                  color: ColoresApp.principal.withOpacity(0.3),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  context.tr('coloca_codigo_aqui'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: ColoresApp.textoSecundario,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Center(
                            child: Container(
                              width: 280,
                              height: 160,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: ColoresApp.principal,
                                  width: 3,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: AnimatedBuilder(
                                animation: _animacion,
                                builder: (context, child) {
                                  return Stack(
                                    children: [
                                      if (_estaEscaneando)
                                        Positioned(
                                          top: _animacion.value * 140,
                                          left: 0,
                                          right: 0,
                                          child: Container(
                                            height: 3,
                                            decoration: BoxDecoration(
                                              color: ColoresApp.exitoso,
                                              boxShadow: [
                                                BoxShadow(
                                                  color: ColoresApp.exitoso
                                                      .withOpacity(0.5),
                                                  blurRadius: 10,
                                                  spreadRadius: 2,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      Positioned(
                                        top: 8,
                                        left: 8,
                                        child:
                                            _construirEsquina(esSupIzq: true),
                                      ),
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child:
                                            _construirEsquina(esSupDer: true),
                                      ),
                                      Positioned(
                                        bottom: 8,
                                        left: 8,
                                        child:
                                            _construirEsquina(esInfIzq: true),
                                      ),
                                      Positioned(
                                        bottom: 8,
                                        right: 8,
                                        child:
                                            _construirEsquina(esInfDer: true),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton.icon(
                      onPressed:
                          _estaEscaneando ? _detenerEscaneo : _iniciarEscaneo,
                      icon: Icon(
                        _estaEscaneando ? Icons.stop : Icons.camera_alt,
                        size: 28,
                      ),
                      label: Text(
                        _estaEscaneando
                            ? context.tr('detener')
                            : context.tr('escanear_codigo'),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _estaEscaneando
                            ? ColoresApp.error
                            : ColoresApp.principal,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    context.tr('o_ingresa_manualmente'),
                    style: const TextStyle(
                      fontSize: 16,
                      color: ColoresApp.textoSecundario,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _controladorCodigo,
                    decoration: InputDecoration(
                      labelText: context.tr('codigo_barras'),
                      labelStyle: const TextStyle(fontSize: 18),
                      hintText: '1234567890123',
                      hintStyle: const TextStyle(fontSize: 16),
                      prefixIcon: const Icon(
                        Icons.edit,
                        size: 28,
                        color: ColoresApp.principal,
                      ),
                      suffixIcon: IconButton(
                        onPressed: _controladorCodigo.clear,
                        icon: const Icon(Icons.clear),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(width: 2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: ColoresApp.principal,
                          width: 2,
                        ),
                      ),
                      filled: true,
                      fillColor: ColoresApp.fondo,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 20,
                      ),
                    ),
                    style: const TextStyle(fontSize: 18),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    onChanged: (valor) => setState(() {}),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton.icon(
                      onPressed: _controladorCodigo.text.isNotEmpty
                          ? _confirmarCodigo
                          : null,
                      icon: const Icon(Icons.check, size: 28),
                      label: Text(
                        context.tr('confirmar'),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColoresApp.exitoso,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: ColoresApp.textoTerciario,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirEsquina({
    bool esSupIzq = false,
    bool esSupDer = false,
    bool esInfIzq = false,
    bool esInfDer = false,
  }) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        border: Border(
          top: (esSupIzq || esSupDer)
              ? const BorderSide(color: ColoresApp.exitoso, width: 3)
              : BorderSide.none,
          bottom: (esInfIzq || esInfDer)
              ? const BorderSide(color: ColoresApp.exitoso, width: 3)
              : BorderSide.none,
          left: (esSupIzq || esInfIzq)
              ? const BorderSide(color: ColoresApp.exitoso, width: 3)
              : BorderSide.none,
          right: (esSupDer || esInfDer)
              ? const BorderSide(color: ColoresApp.exitoso, width: 3)
              : BorderSide.none,
        ),
      ),
    );
  }

  void _iniciarEscaneo() {
    setState(() {
      _estaEscaneando = true;
    });
    _controladorAnimacion.repeat();

    Future.delayed(const Duration(seconds: 3), () {
      if (_estaEscaneando && mounted) {
        _simularEscaneoExitoso();
      }
    });
  }

  void _detenerEscaneo() {
    setState(() {
      _estaEscaneando = false;
    });
    _controladorAnimacion.stop();
  }

  void _simularEscaneoExitoso() {
    _detenerEscaneo();

    final codigoSimulado = DateTime.now().millisecondsSinceEpoch.toString();
    _controladorCodigo.text = codigoSimulado;

    HapticFeedback.lightImpact();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Text(context.tr('codigo_escaneado_exitoso')),
          ],
        ),
        backgroundColor: ColoresApp.exitoso,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  void _confirmarCodigo() {
    final codigo = _controladorCodigo.text.trim();

    if (codigo.isEmpty) {
      _mostrarError(context.tr('campo_requerido'));
      return;
    }

    if (codigo.length < 8) {
      _mostrarError(context.tr('codigo_muy_corto'));
      return;
    }

    Navigator.pop(context, codigo);
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(mensaje)),
          ],
        ),
        backgroundColor: ColoresApp.error,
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
    _controladorAnimacion.dispose();
    _controladorCodigo.dispose();
    super.dispose();
  }
}
