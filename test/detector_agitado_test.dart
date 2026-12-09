import 'package:flutter_test/flutter_test.dart';
import 'package:notas_gestos/detector_agitado.dart';

void main() {
  group('DetectorAgitado', () {
    final instante = DateTime(2026, 12, 9);

    test('no detecta movimiento en reposo', () {
      final detector = DetectorAgitado();

      expect(detector.procesar(1, 1, 1, instante), isFalse);
    });

    test('detecta una sacudida que supera el umbral', () {
      final detector = DetectorAgitado();

      expect(detector.procesar(16, 0, 0, instante), isTrue);
    });

    test('ignora una segunda sacudida durante la pausa', () {
      final detector = DetectorAgitado();

      expect(detector.procesar(16, 0, 0, instante), isTrue);
      expect(
        detector.procesar(
          16,
          0,
          0,
          instante.add(const Duration(milliseconds: 500)),
        ),
        isFalse,
      );
    });

    test('detecta otra sacudida cuando termina la pausa', () {
      final detector = DetectorAgitado();

      expect(detector.procesar(16, 0, 0, instante), isTrue);
      expect(
        detector.procesar(
          16,
          0,
          0,
          instante.add(const Duration(milliseconds: 1100)),
        ),
        isTrue,
      );
    });
  });
}
