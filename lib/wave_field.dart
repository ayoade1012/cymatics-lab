import 'dart:math';

import 'medium.dart';

double _log10(double value) => log(value) / log(10.0);

/// A small standing-wave field used to drive all three visualisations.
///
/// This is an artistic/educational mapping, not a physical simulation of a
/// vibrating plate. The frequency is mapped logarithmically to spatial
/// complexity and visual oscillation speed so that 1 Hz .. 1 GHz all produce
/// distinct, viewable patterns instead of an invisible blur.
class WaveField {
  final double frequency;
  final double time;
  final int waveCount;
  final Medium medium;
  final Scale scale;

  late final double normalised; // 0..1 across 1 Hz .. 1 GHz
  late final double spatialFrequency;
  late final double angularSpeed;
  late final double attenuation;

  WaveField(
    this.frequency,
    this.time, {
    this.waveCount = 4,
    this.medium = Medium.air,
    this.scale = Scale.macro,
  }) {
    normalised =
        (_log10(frequency.clamp(1.0, 1e9)) / 9.0).clamp(0.0, 1.0);
    final speedFactor = (343.0 / medium.speed).clamp(0.15, 1.5);
    final scaleFactor = scale == Scale.micro ? 1.45 : 0.85;
    spatialFrequency =
        (1.4 + normalised * 15.0) * speedFactor * scaleFactor;
    angularSpeed = 0.35 + normalised * 2.2;
    attenuation = medium.attenuation * (0.25 + normalised * 1.35);
  }

  /// Radial loss caused by the selected medium at this frequency.
  double damping(double x, double y) {
    final r = sqrt(x * x + y * y) / 1.41421356;
    return exp(-attenuation * r * 1.25);
  }

  /// Height/displacement at a point in the unit-ish square [-1, 1].
  double sample(double x, double y) {
    var sum = 0.0;
    for (var i = 0; i < waveCount; i++) {
      final angle = (2 * pi * i) / waveCount + 0.22 * i;
      final drift = 0.18 * sin(time * 0.11 + i * 0.7);
      final kx = spatialFrequency * cos(angle + drift);
      final ky = spatialFrequency * sin(angle - drift);
      final phase = angularSpeed * time * (0.65 + 0.09 * i) + i * 1.83;
      sum += sin(kx * x + ky * y + phase) / (1.25 + i * 0.55);
    }
    return (sum / waveCount) * 1.7;
  }

  /// Nodal-line intensity: high values are close to a standing-wave node.
  double node(double x, double y) {
    final z = sample(x, y).abs();
    return (1.0 - (z / 0.32).clamp(0.0, 1.0)).clamp(0.0, 1.0);
  }

  /// Phase value used for colour/rotation in the 4D projection.
  double phase() => (angularSpeed * time) % (2 * pi);
}
