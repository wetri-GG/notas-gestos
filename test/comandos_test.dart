import 'package:flutter_test/flutter_test.dart';
import 'package:lista_voz/comandos.dart';

void main() {
  group('interpretarComando', () {
    test('reconoce añadir con y sin tilde y sin distinguir mayúsculas', () {
      expect(interpretarComando('añadir'), Comando.anadir);
      expect(interpretarComando('Añade'), Comando.anadir);
      expect(interpretarComando('AÑADIR'), Comando.anadir);
      expect(interpretarComando('anade'), Comando.anadir);
    });

    test('reconoce los sinónimos de añadir', () {
      expect(interpretarComando('nuevo'), Comando.anadir);
      expect(interpretarComando('crear'), Comando.anadir);
    });

    test('reconoce los sinónimos de borrar', () {
      for (final texto in ['borrar', 'borra', 'eliminar', 'quitar']) {
        expect(interpretarComando(texto), Comando.borrar);
      }
    });

    test('reconoce los sinónimos de leer y elimina las tildes', () {
      for (final texto in ['leer', 'lee', 'cuántos', 'lista']) {
        expect(interpretarComando(texto), Comando.leer);
      }
    });

    test('reconoce los sinónimos de ayuda', () {
      expect(interpretarComando('ayuda'), Comando.ayuda);
      expect(interpretarComando('comandos'), Comando.ayuda);
    });

    test('reconoce una orden dentro de una frase', () {
      expect(interpretarComando('Por favor, AÑADE uno'), Comando.anadir);
    });

    test('devuelve desconocido para texto vacío o sin una orden completa', () {
      expect(interpretarComando(''), Comando.desconocido);
      expect(interpretarComando('   '), Comando.desconocido);
      expect(interpretarComando('borrador'), Comando.desconocido);
      expect(interpretarComando('hola'), Comando.desconocido);
    });
  });
}
