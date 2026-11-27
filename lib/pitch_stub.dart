/// Web fallback: mic_stream uses dart:io and only has Android/iOS backends.
class MicPitchDetector {
  bool get isListening => false;

  Future<void> start(void Function(double hz, double level) onPitch) async {
    throw UnsupportedError(
      'Microphone pitch detection is available on Android and iOS only.',
    );
  }

  Future<void> stop() async {}
}
