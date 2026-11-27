import 'dart:math';
import 'dart:typed_data';

/// Generates a short mono 16-bit PCM WAV file for the given frequency.
Uint8List makeToneWav(
  double frequency, {
  double seconds = 0.6,
  int sampleRate = 44100,
}) {
  final f = frequency.clamp(20.0, 20000.0);
  final sampleCount = (seconds * sampleRate).round();
  final pcm = ByteData(sampleCount * 2);
  final fadeSamples = (sampleRate * 0.02).round();

  for (var i = 0; i < sampleCount; i++) {
    final t = i / sampleRate;
    final fadeIn = i / fadeSamples;
    final fadeOut = (sampleCount - i) / fadeSamples;
    final envelope = min(1.0, min(fadeIn, fadeOut)).clamp(0.0, 1.0);
    final value = sin(2 * pi * f * t) * envelope * 0.28;
    pcm.setInt16(i * 2, (value * 32767).round(), Endian.little);
  }

  final dataLength = sampleCount * 2;
  final header = ByteData(44);
  void writeAscii(int offset, String text) {
    for (var i = 0; i < text.length; i++) {
      header.setUint8(offset + i, text.codeUnitAt(i));
    }
  }

  writeAscii(0, 'RIFF');
  header.setUint32(4, 36 + dataLength, Endian.little);
  writeAscii(8, 'WAVE');
  writeAscii(12, 'fmt ');
  header.setUint32(16, 16, Endian.little);
  header.setUint16(20, 1, Endian.little);
  header.setUint16(22, 1, Endian.little);
  header.setUint32(24, sampleRate, Endian.little);
  header.setUint32(28, sampleRate * 2, Endian.little);
  header.setUint16(32, 2, Endian.little);
  header.setUint16(34, 16, Endian.little);
  writeAscii(36, 'data');
  header.setUint32(40, dataLength, Endian.little);

  final bytes = BytesBuilder(copy: false)
    ..add(header.buffer.asUint8List())
    ..add(pcm.buffer.asUint8List());
  return bytes.takeBytes();
}
