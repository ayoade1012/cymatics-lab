import 'dart:math';

/// Minimal radix-2 FFT used for microphone pitch detection.
class Fft {
  static List<double> magnitudes(List<double> input) {
    final n = input.length;
    final real = List<double>.from(input);
    final imag = List<double>.filled(n, 0.0);

    for (var i = 1, j = 0; i < n; i++) {
      var bit = n >> 1;
      while ((j & bit) != 0) {
        j ^= bit;
        bit >>= 1;
      }
      j ^= bit;
      if (i < j) {
        final tr = real[i];
        real[i] = real[j];
        real[j] = tr;
        final ti = imag[i];
        imag[i] = imag[j];
        imag[j] = ti;
      }
    }

    for (var length = 2; length <= n; length <<= 1) {
      final angle = -2 * pi / length;
      final wlenReal = cos(angle);
      final wlenImag = sin(angle);
      final half = length ~/ 2;
      for (var i = 0; i < n; i += length) {
        var wr = 1.0;
        var wi = 0.0;
        for (var j = 0; j < half; j++) {
          final uReal = real[i + j];
          final uImag = imag[i + j];
          final vr = real[i + j + half] * wr - imag[i + j + half] * wi;
          final vi = real[i + j + half] * wi + imag[i + j + half] * wr;
          real[i + j] = uReal + vr;
          imag[i + j] = uImag + vi;
          real[i + j + half] = uReal - vr;
          imag[i + j + half] = uImag - vi;
          final nextWr = wr * wlenReal - wi * wlenImag;
          wi = wr * wlenImag + wi * wlenReal;
          wr = nextWr;
        }
      }
    }

    return List<double>.generate(
      n ~/ 2,
      (i) => sqrt(real[i] * real[i] + imag[i] * imag[i]),
    );
  }
}
