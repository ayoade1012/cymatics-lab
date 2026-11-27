import 'dart:ui' as ui;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'effects.dart';
import 'export.dart';
import 'frequency.dart';
import 'medium.dart';
import 'painters.dart';
import 'pitch.dart';
import 'tone.dart';
import 'wave_field.dart';

void main() => runApp(const CymaticsApp());

class CymaticsApp extends StatefulWidget {
  const CymaticsApp({super.key});

  @override
  State<CymaticsApp> createState() => _CymaticsAppState();
}

class _CymaticsAppState extends State<CymaticsApp>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final TextEditingController _inputController;
  late final AudioPlayer _audioPlayer;
  final MicPitchDetector _pitchDetector = MicPitchDetector();
  final GlobalKey _boundaryKey = GlobalKey();

  double _slider = FrequencyRange.toSlider(440);
  int _view = 0;
  bool _playing = true;
  bool _showWavefronts = true;
  double _micLevel = 0;
  Medium _medium = Medium.air;
  Scale _scale = Scale.macro;

  static const presets = <double>[
    1,
    10,
    100,
    440,
    1000,
    10000,
    1000000,
    1000000000,
  ];

  @override
  void initState() {
    super.initState();
    _inputController = TextEditingController(text: '440 Hz');
    _audioPlayer = AudioPlayer();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _inputController.dispose();
    _audioPlayer.dispose();
    _pitchDetector.stop();
    super.dispose();
  }

  double get frequency => FrequencyRange.fromSlider(_slider);

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _setFrequency(double hz) {
    final clamped = hz.clamp(FrequencyRange.minHz, FrequencyRange.maxHz);
    setState(() {
      _slider = FrequencyRange.toSlider(clamped);
      _inputController.text = FrequencyRange.format(clamped);
    });
  }

  void _togglePlay() {
    setState(() {
      _playing = !_playing;
      if (_playing) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    });
  }

  Future<void> _playTone() async {
    final hz = frequency;
    final audible = hz.clamp(20.0, 20000.0);
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(
        BytesSource(makeToneWav(audible), mimeType: 'audio/wav'),
      );
      _snack(
        audible == hz
            ? 'Playing ${FrequencyRange.format(hz)}'
            : 'Preview clamped to ${FrequencyRange.format(audible)}',
      );
    } catch (error) {
      _snack('Audio playback unavailable: $error');
    }
  }

  Future<void> _toggleMic() async {
    if (_pitchDetector.isListening) {
      await _pitchDetector.stop();
      if (mounted) setState(() => _micLevel = 0);
      _snack('Microphone detection stopped');
      return;
    }

    try {
      await _pitchDetector.start((hz, level) {
        if (hz >= FrequencyRange.minHz && hz <= FrequencyRange.maxHz) {
          _setFrequency(hz);
        }
        if (mounted) setState(() => _micLevel = level);
      });
      _snack('Listening — sing or play a tone');
    } catch (error) {
      _snack('Mic unavailable: $error');
    }
    if (mounted) setState(() {});
  }

  Future<void> _exportPng() async {
    final boundary =
        _boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      _snack('Visualisation is not ready yet');
      return;
    }

    try {
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw StateError('PNG encoding failed');
      final bytes = byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );
      final safeName = FrequencyRange.format(frequency).replaceAll(
        RegExp(r'\s+'),
        '_',
      );
      final path = await savePng(bytes, 'cymatics_$safeName.png');
      _snack(path == null ? 'PNG download started' : 'Saved to $path');
    } catch (error) {
      _snack('Export failed: $error');
    }
  }

  void _showInfo() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About this visualisation'),
        content: const Text(
          'Real cymatic figures depend on the resonant modes of a physical '
          'plate, so there is no single correct shape for a given frequency.\n\n'
          'This app maps frequency logarithmically from 1 Hz to 1 GHz onto '
          'spatial complexity and animation speed. The selected medium '
          'changes wavelength and attenuation; micro/macro scale changes the '
          'spatial detail. It is an educational model, not a measurement.\n\n'
          '2D shows nodal lines, 3D a vibrating membrane, 4D time as a fourth '
          'axis via a rotating hyper-projection. The Effects tab describes '
          'qualitative outcomes for each medium and scale.\n\n'
          'Play tone generates an audible preview (clamped to 20 Hz–20 kHz), '
          'the mic button detects pitch on Android/iOS, and Export PNG saves '
          'the current view.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  CustomPainter _painterFor(WaveField field) {
    switch (_view) {
      case 1:
        return Cymatics3DPainter(field: field);
      case 2:
        return Cymatics4DPainter(field: field);
      default:
        return Cymatics2DPainter(
          field: field,
          showWavefronts: _showWavefronts,
        );
    }
  }

  Widget _visualisation(double hz) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final field = WaveField(
          hz,
          _controller.value * 20.0,
          medium: _medium,
          scale: _scale,
        );
        return CustomPaint(painter: _painterFor(field), size: Size.infinite);
      },
    );
  }

  Widget _frequencyCard(double hz) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Card(
        color: const Color(0xFF0E1828),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    FrequencyRange.format(hz),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF8BE9FD),
                        ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B3350),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      FrequencyRange.band(hz),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFB8E6FF),
                      ),
                    ),
                  ),
                ],
              ),
              TextField(
                controller: _inputController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                onChanged: (text) {
                  final parsed = FrequencyRange.tryParse(text);
                  if (parsed != null) {
                    setState(
                      () => _slider = FrequencyRange.toSlider(parsed),
                    );
                  }
                },
                onSubmitted: (text) => _setFrequency(FrequencyRange.parse(text)),
                decoration: InputDecoration(
                  isDense: true,
                  labelText: 'Exact frequency',
                  hintText: 'e.g. 440 Hz, 1kHz, 2.4 GHz',
                  suffixIcon: IconButton(
                    tooltip: 'Apply frequency',
                    onPressed: () => _setFrequency(
                      FrequencyRange.parse(_inputController.text),
                    ),
                    icon: const Icon(Icons.check_circle_outline),
                  ),
                ),
              ),
              Slider(
                value: _slider,
                min: 0,
                max: 1,
                onChanged: (value) =>
                    _setFrequency(FrequencyRange.fromSlider(value)),
                activeColor: const Color(0xFF26C6DA),
                inactiveColor: const Color(0xFF24405C),
              ),
              Wrap(
                spacing: 7,
                runSpacing: 2,
                children: [
                  for (final preset in presets)
                    ActionChip(
                      label: Text(
                        FrequencyRange.format(preset),
                        style: const TextStyle(fontSize: 11),
                      ),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _setFrequency(preset),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    const Text(
                      'Medium  ',
                      style: TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                    for (final option in Medium.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: Text(
                            '${option.emoji} ${option.label}',
                            style: const TextStyle(fontSize: 11),
                          ),
                          visualDensity: VisualDensity.compact,
                          selected: option == _medium,
                          onSelected: (_) =>
                              setState(() => _medium = option),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              SegmentedButton<Scale>(
                segments: const [
                  ButtonSegment(
                    value: Scale.micro,
                    label: Text('Micro', style: TextStyle(fontSize: 12)),
                  ),
                  ButtonSegment(
                    value: Scale.macro,
                    label: Text('Macro', style: TextStyle(fontSize: 12)),
                  ),
                ],
                selected: {_scale},
                onSelectionChanged: (values) =>
                    setState(() => _scale = values.first),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hz = frequency;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF26C6DA),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF050912),
      ),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Cymatics Lab'),
          backgroundColor: const Color(0xFF080F1C),
          actions: [
            if (_view == 0)
              IconButton(
                tooltip: 'Toggle wavefronts',
                onPressed: () =>
                    setState(() => _showWavefronts = !_showWavefronts),
                icon: Icon(
                  _showWavefronts ? Icons.radar : Icons.visibility_off,
                ),
              ),
            if (_view < 3)
              IconButton(
                tooltip: _playing ? 'Freeze' : 'Play',
                onPressed: _togglePlay,
                icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
              ),
            IconButton(
              tooltip: 'Play tone',
              onPressed: _playTone,
              icon: const Icon(Icons.volume_up),
            ),
            IconButton(
              tooltip: _pitchDetector.isListening ? 'Stop mic' : 'Listen to mic',
              onPressed: _toggleMic,
              icon: Icon(
                _pitchDetector.isListening ? Icons.mic : Icons.mic_none,
              ),
            ),
            if (_view < 3)
              IconButton(
                tooltip: 'Export PNG',
                onPressed: _exportPng,
                icon: const Icon(Icons.download),
              ),
            IconButton(
              tooltip: 'About',
              onPressed: _showInfo,
              icon: const Icon(Icons.info_outline),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              _frequencyCard(hz),
              Expanded(
                child: _view == 3
                    ? EffectsPanel(
                        hz: hz,
                        medium: _medium,
                        scale: _scale,
                        onMediumChanged: (value) =>
                            setState(() => _medium = value),
                        onScaleChanged: (value) =>
                            setState(() => _scale = value),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: RepaintBoundary(
                            key: _boundaryKey,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                _visualisation(hz),
                                Positioned(
                                  top: 14,
                                  left: 16,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0x99050A14),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      _view == 0
                                          ? '2D · ${_medium.label} nodal pattern'
                                          : _view == 1
                                              ? '3D · ${_medium.label} membrane'
                                              : '4D · time hyper-projection',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFD6F5FF),
                                      ),
                                    ),
                                  ),
                                ),
                                if (_pitchDetector.isListening)
                                  Positioned(
                                    top: 14,
                                    right: 16,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xCC050A14),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.mic,
                                            size: 14,
                                            color: Color(0xFF8BE9FD),
                                          ),
                                          const SizedBox(width: 6),
                                          SizedBox(
                                            width: 56,
                                            height: 6,
                                            child: LinearProgressIndicator(
                                              value: _micLevel.clamp(0.0, 1.0),
                                              backgroundColor:
                                                  const Color(0xFF24405C),
                                              color: const Color(0xFF26C6DA),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  bottom: 12,
                                  right: 14,
                                  child: Text(
                                    'log scale · ${_scale.name} · λ≈${wavelength(hz, _medium)}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color:
                                          Colors.white.withValues(alpha: 0.55),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
              ),
              NavigationBar(
                selectedIndex: _view,
                onDestinationSelected: (index) =>
                    setState(() => _view = index),
                backgroundColor: const Color(0xFF080F1C),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.grid_on_outlined),
                    selectedIcon: Icon(Icons.grid_on),
                    label: '2D',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.terrain_outlined),
                    selectedIcon: Icon(Icons.terrain),
                    label: '3D',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.account_tree_outlined),
                    selectedIcon: Icon(Icons.account_tree),
                    label: '4D',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.science_outlined),
                    selectedIcon: Icon(Icons.science),
                    label: 'Effects',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
