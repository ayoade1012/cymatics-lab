import 'dart:math';

double _log10(double value) => log(value) / log(10.0);

/// Maps the UI slider to a logarithmic 1 Hz - 1 GHz frequency scale.
class FrequencyRange {
  static const double minHz = 1.0;
  static const double maxHz = 1000000000.0;
  static const double decades = 9.0; // log10(1e9 / 1)

  static double fromSlider(double t) =>
      pow(10.0, t.clamp(0.0, 1.0) * decades).toDouble();

  static double toSlider(double hz) =>
      (_log10(hz.clamp(minHz, maxHz)) / decades).clamp(0.0, 1.0);

  static String format(double hz) {
    if (hz < 1000) {
      return '${hz.toStringAsFixed(hz < 10 ? 1 : 0)} Hz';
    } else if (hz < 1e6) {
      return '${(hz / 1e3).toStringAsFixed(hz < 1e4 ? 1 : 0)} kHz';
    } else if (hz < 1e9) {
      return '${(hz / 1e6).toStringAsFixed(hz < 1e7 ? 1 : 0)} MHz';
    }
    return '${(hz / 1e9).toStringAsFixed(hz < 1e10 ? 2 : 1)} GHz';
  }

  /// Parses free-form input such as `440`, `1kHz`, `2.4 GHz` or `1e6`.
  static double? tryParse(String text) {
    final match = RegExp(
      r'^\s*(\d+(?:\.\d+)?(?:[eE][+-]?\d+)?)\s*([kKmMgG]?)[hH]?[zZ]?\s*$',
    ).firstMatch(text);
    if (match == null) return null;
    final value = double.tryParse(match.group(1)!) ?? 440;
    final suffix = match.group(2)!.toLowerCase();
    final multiplier = switch (suffix) {
      'k' => 1e3,
      'm' => 1e6,
      'g' => 1e9,
      _ => 1.0,
    };
    return (value * multiplier).clamp(minHz, maxHz);
  }

  static double parse(String text) => tryParse(text) ?? 440;

  static String band(double hz) {
    if (hz < 20) return 'Infrasound';
    if (hz <= 20000) return 'Audible';
    if (hz <= 1e7) return 'Ultrasound';
    return 'Hypersound';
  }
}
