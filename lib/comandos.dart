enum Comando { anadir, borrar, leer, ayuda, desconocido }

const _comandosPorPalabra = <String, Comando>{
  'anadir': Comando.anadir,
  'anade': Comando.anadir,
  'nuevo': Comando.anadir,
  'crear': Comando.anadir,
  'borrar': Comando.borrar,
  'borra': Comando.borrar,
  'eliminar': Comando.borrar,
  'quitar': Comando.borrar,
  'leer': Comando.leer,
  'lee': Comando.leer,
  'cuantos': Comando.leer,
  'lista': Comando.leer,
  'ayuda': Comando.ayuda,
  'comandos': Comando.ayuda,
};

Comando interpretarComando(String texto) {
  final normalizado = _normalizar(texto);
  if (normalizado.isEmpty) return Comando.desconocido;

  for (final palabra in normalizado.split(' ')) {
    final comando = _comandosPorPalabra[palabra];
    if (comando != null) return comando;
  }

  return Comando.desconocido;
}

String _normalizar(String texto) {
  return texto
      .toLowerCase()
      .replaceAll(RegExp('[áàäâ]'), 'a')
      .replaceAll(RegExp('[éèëê]'), 'e')
      .replaceAll(RegExp('[íìïî]'), 'i')
      .replaceAll(RegExp('[óòöô]'), 'o')
      .replaceAll(RegExp('[úùüû]'), 'u')
      .replaceAll('ñ', 'n')
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim();
}
