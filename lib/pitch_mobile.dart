import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mic_stream/mic_stream.dart';

import 'fft.dart';

/// Detects the dominant microphone frequency on Android/iOS using a small FFT.
class MicPitchDetector {
  static const fftSize = 4096;
  StreamSubscription<Uint8List>? _subscription;
  Uint8List _buffer = Uint8List(0);
  int _sampleRate = 44100;
  DateTime _lastEmit = DateTime.fromMillisecondsSinceEpoch(0);

  bool get isListening => _subscription != null;

  Future<void> start(void Function(double hz, double level) onPitch) async {
    await stop();

    final mobile =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    if (!mobile) {
      throw UnsupportedError(
        'Microphone pitch detection is available on Android and iOS only.',
      );
    }

    final stream = MicStream.microphone(
      audioSource: AudioSource.DEFAULT,
      sampleRate: 44100,
      channelConfig: ChannelConfig.CHANNEL_IN_MONO,
      audioFormat: AudioFormat.ENCODING_PCM_16BIT,
    );
    _sampleRate = await MicStream.sampleRate;
    _subscription = stream.listen((chunk) {
      final combined = Uint8List(_buffer.length + chunk.length)
        ..setAll(0, _buffer)
        ..setAll(_buffer.length, chunk);
      _buffer = combined;
      final frameBytes = fftSize * 2;
      while (_buffer.length >= frameBytes) {
        final frame = Uint8List.fromList(_buffer.sublist(0, frameBytes));
        _buffer = Uint8List.fromList(_buffer.sublist(frameBytes));
        final pitch = _detect(frame);
        if (pitch != null &&
            DateTime.now().difference(_lastEmit) >
                const Duration(milliseconds: 180)) {
          _lastEmit = DateTime.now();
          onPitch(pitch.hz, pitch.level);
        }
      }
    }, onError: (Object error) {
      // Errors are surfaced by the UI when start() is called; later stream
      // errors simply stop the detector.
      _subscription?.cancel();
      _subscription = null;
    });
  }

  ({double hz, double level})? _detect(Uint8List frame) {
    final view = ByteData.sublistView(frame);
    final samples = List<double>.filled(fftSize, 0.0);
    for (var i = 0; i < fftSize; i++) {
      samples[i] = view.getInt16(i * 2, Endian.little) / 32768.0;
    }
    // Hann window reduces spectral leakage from the raw microphone chunks.
    for (var i = 0; i < fftSize; i++) {
      samples[i] *= 0.5 * (1 - cos(2 * pi * i / (fftSize - 1)));
    }

    final magnitudes = Fft.magnitudes(samples);
    final minBin = max(1, (40 * fftSize / _sampleRate).round());
    final maxBin = min(
      magnitudes.length - 2,
      (5000 * fftSize / _sampleRate).round(),
    );
    if (maxBin <= minBin) return null;

    var best = minBin;
    var bestMagnitude = 0.0;
    for (var i = minBin; i <= maxBin; i++) {
      final magnitude = magnitudes[i];
      if (magnitude > bestMagnitude) {
        bestMagnitude = magnitude;
        best = i;
      }
    }
    if (bestMagnitude < 1.5) return null;

    // Parabolic interpolation around the strongest bin for a smoother pitch.
    final a = magnitudes[best - 1];
    final b = magnitudes[best];
    final c = magnitudes[best + 1];
    final denominator = a - 2 * b + c;
    final delta = denominator == 0 ? 0.0 : (0.5 * (a - c) / denominator);
    final hz = (best + delta) * _sampleRate / fftSize;
    return (hz: hz, level: min(1.0, bestMagnitude / 200.0));
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    _buffer = Uint8List(0);
  }
}
