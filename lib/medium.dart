import 'dart:math';

/// Propagation media used by the visual model and effects catalogue.
enum Medium { air, water, steel, tissue, cells, structures }

enum Scale { micro, macro }

extension MediumInfo on Medium {
  String get label {
    switch (this) {
      case Medium.air:
        return 'Air';
      case Medium.water:
        return 'Water';
      case Medium.steel:
        return 'Steel';
      case Medium.tissue:
        return 'Living tissue';
      case Medium.cells:
        return 'Cells';
      case Medium.structures:
        return 'Structures';
    }
  }

  String get emoji {
    switch (this) {
      case Medium.air:
        return '💨';
      case Medium.water:
        return '💧';
      case Medium.steel:
        return '🔩';
      case Medium.tissue:
        return '🧍';
      case Medium.cells:
        return '🔬';
      case Medium.structures:
        return '🏗️';
    }
  }

  /// Approximate longitudinal wave speed in m/s.
  double get speed {
    switch (this) {
      case Medium.air:
        return 343;
      case Medium.water:
        return 1480;
      case Medium.steel:
        return 5960;
      case Medium.tissue:
        return 1540;
      case Medium.cells:
        return 1500;
      case Medium.structures:
        return 3500;
    }
  }

  /// Relative attenuation used to damp the visual field at high frequencies.
  double get attenuation {
    switch (this) {
      case Medium.air:
        return 1.0;
      case Medium.water:
        return 0.45;
      case Medium.steel:
        return 0.25;
      case Medium.tissue:
        return 0.80;
      case Medium.cells:
        return 0.95;
      case Medium.structures:
        return 0.35;
    }
  }

  String get family {
    switch (this) {
      case Medium.tissue:
      case Medium.cells:
        return 'Living';
      default:
        return 'Non-living';
    }
  }
}

/// Approximate wavelength for a frequency in this medium, formatted nicely.
String wavelength(double hz, Medium medium) {
  final metres = medium.speed / max(hz, 1.0);
  if (metres >= 1) return '${metres.toStringAsFixed(2)} m';
  if (metres >= 0.001) return '${(metres * 1000).toStringAsFixed(2)} mm';
  if (metres >= 1e-6) return '${(metres * 1e6).toStringAsFixed(2)} µm';
  if (metres >= 1e-9) return '${(metres * 1e9).toStringAsFixed(2)} nm';
  return '${(metres * 1e12).toStringAsFixed(2)} pm';
}
