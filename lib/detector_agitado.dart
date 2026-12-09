import 'dart:math' as math;

class DetectorAgitado {
  DetectorAgitado({
    this.umbral = 15,
    this.pausa = const Duration(seconds: 1),
  });

  final double umbral;
  final Duration pausa;

  DateTime? _ultimaSacudida;

  bool procesar(double x, double y, double z, DateTime instante) {
    final ultimaSacudida = _ultimaSacudida;
    if (ultimaSacudida != null &&
        instante.difference(ultimaSacudida) < pausa) {
      return false;
    }

    final modulo = math.sqrt(x * x + y * y + z * z);
    if (modulo <= umbral) {
      return false;
    }

    _ultimaSacudida = instante;
    return true;
  }
}
