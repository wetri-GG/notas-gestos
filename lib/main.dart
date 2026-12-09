import 'dart:async';

import 'package:flutter/material.dart';
import 'package:notas_gestos/detector_agitado.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mis notas',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const NotasPage(),
    );
  }
}

class NotasPage extends StatefulWidget {
  const NotasPage({super.key});

  @override
  State<NotasPage> createState() => _NotasPageState();
}

class _NotasPageState extends State<NotasPage> {
  final List<_Nota> _notas = [];
  final TextEditingController _controlador = TextEditingController();
  final DetectorAgitado _detectorAgitado = DetectorAgitado();
  _NotaEliminada? _ultimaNotaEliminada;
  StreamSubscription<UserAccelerometerEvent>? _suscripcionAcelerometro;
  bool _agitarParaDeshacer = true;
  bool _sensorNoDisponible = false;
  int _siguienteId = 0;

  @override
  void initState() {
    super.initState();
    _iniciarEscuchaAcelerometro();
  }

  void _iniciarEscuchaAcelerometro() {
    _suscripcionAcelerometro =
        userAccelerometerEventStream(
          samplingPeriod: SensorInterval.gameInterval,
        ).listen(
          (evento) {
            if (!_agitarParaDeshacer || _ultimaNotaEliminada == null) return;

            final sacudida = _detectorAgitado.procesar(
              evento.x,
              evento.y,
              evento.z,
              DateTime.now(),
            );
            if (sacudida) _recuperarAlAgitar();
          },
          onError: (Object error, StackTrace stackTrace) {
            debugPrint('Error del acelerómetro: $error\n$stackTrace');
            _suscripcionAcelerometro = null;
            if (!mounted) return;

            setState(() {
              _agitarParaDeshacer = false;
              _sensorNoDisponible = true;
            });
          },
          cancelOnError: true,
        );
  }

  Future<void> _cancelarEscuchaAcelerometro() async {
    final suscripcion = _suscripcionAcelerometro;
    _suscripcionAcelerometro = null;
    await suscripcion?.cancel();
  }

  void _cambiarAgitarParaDeshacer(bool activado) {
    if (_sensorNoDisponible) return;

    setState(() {
      _agitarParaDeshacer = activado;
    });

    if (activado) {
      _iniciarEscuchaAcelerometro();
    } else {
      unawaited(_cancelarEscuchaAcelerometro());
    }
  }

  void _anadirNota() {
    final texto = _controlador.text.trim();
    if (texto.isEmpty) return;

    setState(() {
      _notas.add(_Nota(id: _siguienteId++, texto: texto));
      _controlador.clear();
    });
  }

  void _eliminarNota(_Nota nota, int indice) {
    setState(() {
      _ultimaNotaEliminada = _NotaEliminada(nota: nota, indice: indice);
      _notas.removeAt(indice);
    });

    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Nota borrada'),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: _deshacerEliminacion,
          ),
        ),
      );
  }

  void _deshacerEliminacion() {
    if (!_restaurarUltimaNota()) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  bool _restaurarUltimaNota() {
    final eliminada = _ultimaNotaEliminada;
    if (eliminada == null) return false;

    setState(() {
      final indice = eliminada.indice > _notas.length
          ? _notas.length
          : eliminada.indice;
      _notas.insert(indice, eliminada.nota);
      _ultimaNotaEliminada = null;
    });
    return true;
  }

  void _recuperarAlAgitar() {
    if (!_restaurarUltimaNota()) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Nota recuperada al agitar')),
      );
  }

  @override
  void dispose() {
    unawaited(_cancelarEscuchaAcelerometro());
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis notas'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Tooltip(
              message: _agitarParaDeshacer
                  ? 'Agitar para deshacer está activo'
                  : 'Agitar para deshacer está inactivo',
              child: Icon(
                Icons.vibration,
                color: _agitarParaDeshacer
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('Agitar para deshacer'),
            subtitle: _sensorNoDisponible
                ? const Text('Este dispositivo no tiene acelerómetro')
                : null,
            value: _agitarParaDeshacer,
            onChanged: _sensorNoDisponible ? null : _cambiarAgitarParaDeshacer,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controlador,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _anadirNota(),
              decoration: InputDecoration(
                labelText: 'Nueva nota',
                hintText: 'Escribe una nota',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Añadir nota',
                  onPressed: _anadirNota,
                  icon: const Icon(Icons.add),
                ),
              ),
            ),
          ),
          Expanded(
            child: _notas.isEmpty
                ? const Center(
                    child: Text('No hay notas. Añade tu primera nota.'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 16),
                    itemCount: _notas.length,
                    itemBuilder: (context, indice) {
                      final nota = _notas[indice];
                      return Dismissible(
                        key: ValueKey(nota.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Theme.of(context).colorScheme.errorContainer,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: const Icon(Icons.delete_outline),
                        ),
                        onDismissed: (_) => _eliminarNota(nota, indice),
                        child: Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: ListTile(
                            leading: const Icon(Icons.note_alt_outlined),
                            title: Text(nota.texto),
                            trailing: IconButton(
                              tooltip: 'Borrar nota',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _eliminarNota(nota, indice),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _Nota {
  const _Nota({required this.id, required this.texto});

  final int id;
  final String texto;
}

class _NotaEliminada {
  const _NotaEliminada({required this.nota, required this.indice});

  final _Nota nota;
  final int indice;
}
