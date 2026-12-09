import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lista_voz/comandos.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lista por voz',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const ListaVozPage(),
    );
  }
}

class ListaVozPage extends StatefulWidget {
  const ListaVozPage({super.key});

  @override
  State<ListaVozPage> createState() => _ListaVozPageState();
}

class _ListaVozPageState extends State<ListaVozPage> {
  final SpeechToText _reconocimiento = SpeechToText();
  final FlutterTts _sintesis = FlutterTts();
  final List<int> _elementos = [];

  bool _reconocimientoDisponible = false;
  bool _sintesisDisponible = false;
  bool _escuchando = false;
  String _transcripcion = '';
  String? _errorReconocimiento;
  String? _errorSintesis;
  Comando _ultimaOrden = Comando.desconocido;

  @override
  void initState() {
    super.initState();
    unawaited(_inicializarVoz());
  }

  Future<void> _inicializarVoz() async {
    await _inicializarSintesis();

    try {
      final disponible = await _reconocimiento.initialize(
        onStatus: _alCambiarEstadoReconocimiento,
        onError: (error) {
          if (!mounted) return;
          final mensaje = error.errorMsg.toLowerCase().contains('permission')
              ? 'No hay permiso para usar el micrófono.'
              : 'El servicio de reconocimiento de voz ha fallado.';
          setState(() {
            _escuchando = false;
            _errorReconocimiento = mensaje;
            if (error.permanent) _reconocimientoDisponible = false;
          });
        },
      );
      if (!mounted) return;

      setState(() {
        _reconocimientoDisponible = disponible;
        if (!disponible) {
          _errorReconocimiento =
              'No hay permiso o servicio de reconocimiento de voz disponible.';
        }
      });
    } on PlatformException catch (error) {
      debugPrint('No se pudo inicializar el reconocimiento: $error');
      if (!mounted) return;
      setState(() {
        _reconocimientoDisponible = false;
        _errorReconocimiento = 'No se pudo iniciar el reconocimiento de voz.';
      });
    } on MissingPluginException catch (error) {
      debugPrint('No hay plugin de reconocimiento de voz: $error');
      if (!mounted) return;
      setState(() {
        _reconocimientoDisponible = false;
        _errorReconocimiento =
            'Este dispositivo no tiene servicio de reconocimiento de voz.';
      });
    }
  }

  Future<void> _inicializarSintesis() async {
    try {
      await _sintesis.setLanguage('es-ES');
      if (!mounted) return;
      setState(() {
        _sintesisDisponible = true;
      });
    } on PlatformException catch (error) {
      debugPrint('No se pudo configurar la síntesis de voz: $error');
      if (!mounted) return;
      setState(() {
        _errorSintesis = 'No se pudo configurar la voz de respuesta.';
      });
    } on MissingPluginException catch (error) {
      debugPrint('No hay plugin de síntesis de voz: $error');
      if (!mounted) return;
      setState(() {
        _errorSintesis = 'Este dispositivo no tiene síntesis de voz.';
      });
    }
  }

  void _alCambiarEstadoReconocimiento(String estado) {
    if (!mounted) return;
    setState(() {
      _escuchando = estado == 'listening';
    });
  }

  Future<void> _empezarEscucha() async {
    if (!_reconocimientoDisponible || _escuchando) return;

    setState(() {
      _transcripcion = '';
      _escuchando = true;
    });

    try {
      await _reconocimiento.listen(
        onResult: _alRecibirResultado,
        listenOptions: SpeechListenOptions(
          localeId: 'es_ES',
          listenFor: const Duration(seconds: 5),
          partialResults: true,
        ),
      );
    } on SpeechToTextNotInitializedException catch (error) {
      debugPrint('El reconocimiento no está inicializado: $error');
      if (!mounted) return;
      setState(() {
        _escuchando = false;
        _reconocimientoDisponible = false;
        _errorReconocimiento =
            'No hay permiso o servicio de reconocimiento de voz disponible.';
      });
    } on ListenFailedException catch (error) {
      debugPrint('No se pudo iniciar la escucha: ${error.message}');
      if (!mounted) return;
      setState(() {
        _escuchando = false;
        _reconocimientoDisponible = false;
        _errorReconocimiento = 'No se pudo iniciar el reconocimiento de voz.';
      });
    } on PlatformException catch (error) {
      debugPrint('No se pudo escuchar: $error');
      if (!mounted) return;
      setState(() {
        _escuchando = false;
        _reconocimientoDisponible = false;
        _errorReconocimiento = 'No se pudo acceder al reconocimiento de voz.';
      });
    } on MissingPluginException catch (error) {
      debugPrint('No hay plugin de reconocimiento de voz: $error');
      if (!mounted) return;
      setState(() {
        _escuchando = false;
        _reconocimientoDisponible = false;
        _errorReconocimiento =
            'Este dispositivo no tiene servicio de reconocimiento de voz.';
      });
    }
  }

  void _alRecibirResultado(SpeechRecognitionResult resultado) {
    if (!mounted) return;

    final comando = resultado.finalResult
        ? interpretarComando(resultado.recognizedWords)
        : _ultimaOrden;

    setState(() {
      _transcripcion = resultado.recognizedWords;
      if (resultado.finalResult) _ultimaOrden = comando;
    });

    if (!resultado.finalResult) return;
    if (comando == Comando.desconocido) {
      _mostrarOrdenNoEntendida(resultado.recognizedWords);
      return;
    }
    unawaited(_ejecutarComando(comando));
  }

  void _mostrarOrdenNoEntendida(String texto) {
    final orden = texto.trim();
    final mensaje = orden.isEmpty
        ? 'No he entendido nada. Di «ayuda» para oír las órdenes.'
        : 'No he entendido «$orden». Di «ayuda» para oír las órdenes.';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<void> _ejecutarComando(Comando comando) async {
    switch (comando) {
      case Comando.anadir:
        await _anadirElemento();
        return;
      case Comando.borrar:
        await _borrarElemento();
        return;
      case Comando.leer:
        await _leerLista();
        return;
      case Comando.ayuda:
        await _decirAyuda();
        return;
      case Comando.desconocido:
        return;
    }
  }

  Future<void> _anadirElemento() async {
    final elemento = _elementos.length + 1;
    setState(() {
      _elementos.add(elemento);
    });
    await _hablar('Añadido el elemento $elemento');
  }

  Future<void> _borrarElemento() async {
    if (_elementos.isEmpty) {
      await _hablar('La lista está vacía');
      return;
    }

    final elemento = _elementos.last;
    setState(() {
      _elementos.removeLast();
    });
    await _hablar('Borrado el elemento $elemento');
  }

  Future<void> _leerLista() async {
    final cantidad = _elementos.length;
    final nombre = cantidad == 1 ? 'elemento' : 'elementos';
    await _hablar('Hay $cantidad $nombre');
  }

  Future<void> _decirAyuda() async {
    await _hablar(
      'Puedes decir añadir, borrar, leer o ayuda. '
      'También valen nuevo, crear, eliminar, quitar, cuántos, lista y comandos.',
    );
  }

  Future<void> _hablar(String texto) async {
    if (!_sintesisDisponible) {
      if (!mounted) return;
      setState(() {
        _errorSintesis ??= 'La síntesis de voz no está disponible.';
      });
      return;
    }

    try {
      await _sintesis.speak(texto);
    } on PlatformException catch (error) {
      debugPrint('No se pudo reproducir la respuesta: $error');
      if (!mounted) return;
      setState(() {
        _errorSintesis = 'No se pudo reproducir la respuesta hablada.';
      });
    } on MissingPluginException catch (error) {
      debugPrint('No hay plugin de síntesis de voz: $error');
      if (!mounted) return;
      setState(() {
        _sintesisDisponible = false;
        _errorSintesis = 'Este dispositivo no tiene síntesis de voz.';
      });
    }
  }

  String _nombreOrden(Comando comando) {
    return switch (comando) {
      Comando.anadir => 'Añadir',
      Comando.borrar => 'Borrar',
      Comando.leer => 'Leer',
      Comando.ayuda => 'Ayuda',
      Comando.desconocido => 'Ninguna',
    };
  }

  @override
  void dispose() {
    unawaited(_reconocimiento.cancel());
    unawaited(_sintesis.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lista por voz')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: _elementos.isEmpty
                  ? const Center(child: Text('La lista está vacía'))
                  : ListView.builder(
                      itemCount: _elementos.length,
                      itemBuilder: (context, index) => ListTile(
                        leading: CircleAvatar(child: Text('${index + 1}')),
                        title: Text('Elemento ${_elementos[index]}'),
                      ),
                    ),
            ),
            if (_errorReconocimiento != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(_errorReconocimiento!),
              ),
            if (_errorSintesis != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(_errorSintesis!),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text('Transcripción: $_transcripcion'),
                  Text('Última orden: ${_nombreOrden(_ultimaOrden)}'),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Tooltip(
                        message: 'Añadir elemento',
                        child: FilledButton.icon(
                          onPressed: () => unawaited(_anadirElemento()),
                          icon: const Icon(Icons.add),
                          label: const Text('Añadir'),
                        ),
                      ),
                      Tooltip(
                        message: 'Borrar elemento',
                        child: FilledButton.icon(
                          onPressed: () => unawaited(_borrarElemento()),
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Borrar'),
                        ),
                      ),
                      Tooltip(
                        message: 'Leer cantidad de elementos',
                        child: FilledButton.icon(
                          onPressed: () => unawaited(_leerLista()),
                          icon: const Icon(Icons.volume_up),
                          label: const Text('Leer'),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: _escuchando
                        ? 'Reconociendo la orden'
                        : 'Escuchar orden',
                    onPressed: _reconocimientoDisponible
                        ? _empezarEscucha
                        : null,
                    icon: Icon(
                      _escuchando ? Icons.mic : Icons.mic_none,
                      color: _escuchando ? Colors.red : null,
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
}
