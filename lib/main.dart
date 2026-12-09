import 'package:flutter/material.dart';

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
  _NotaEliminada? _ultimaNotaEliminada;
  int _siguienteId = 0;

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
    final eliminada = _ultimaNotaEliminada;
    if (eliminada == null) return;

    setState(() {
      final indice = eliminada.indice > _notas.length
          ? _notas.length
          : eliminada.indice;
      _notas.insert(indice, eliminada.nota);
      _ultimaNotaEliminada = null;
    });
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis notas')),
      body: Column(
        children: [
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
