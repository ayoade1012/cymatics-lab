import 'package:material_ui/material_ui.dart';

import 'frequency.dart';
import 'medium.dart';

class EffectInfo {
  final String title;
  final String summary;
  final List<String> points;

  const EffectInfo({
    required this.title,
    required this.summary,
    required this.points,
  });
}

const List<String> _bandNames = [
  'Infrasound · < 20 Hz',
  'Audible · 20 Hz - 20 kHz',
  'Ultrasound · 20 kHz - 10 MHz',
  'Hypersound · > 10 MHz',
];

int _bandIndex(double hz) {
  if (hz < 20) return 0;
  if (hz <= 20000) return 1;
  if (hz <= 1e7) return 2;
  return 3;
}

const Map<Medium, List<String>> _summaries = {
  Medium.air: [
    'Slow pressure oscillations, felt as vibration more than heard.',
    'The human hearing band; air carries speech and music.',
    'Attenuated quickly in air, so useful only over short distances.',
    'Absorbed within millimetres; no practical airborne propagation.',
  ],
  Medium.water: [
    'Very long wavelengths that can travel great distances.',
    'Sound moves ~4x faster than in air and carries farther.',
    'Low loss: the basis of sonar and underwater imaging.',
    'Extremely short wavelengths used in acoustic microscopy.',
  ],
  Medium.steel: [
    'Large structural oscillations and resonance in long members.',
    'Audible ringing and vibration in metal parts.',
    'Low attenuation: ideal for flaw detection and NDT.',
    'Interacts with grain boundaries and phonon-scale structure.',
  ],
  Medium.tissue: [
    'Whole-body vibration; vestibular and tactile perception.',
    'Hearing plus tactile sensation at high amplitude.',
    'Diagnostic imaging, heating and cavitation at high intensity.',
    'Very shallow penetration; surface and high-resolution imaging.',
  ],
  Medium.cells: [
    'Whole-cell motion and membrane deformation.',
    'Mechanotransduction can be triggered at sufficient amplitude.',
    'Sonoporation and controlled membrane permeabilisation.',
    'Acoustic microscopy resolves sub-cellular structure.',
  ],
  Medium.structures: [
    'Resonance risk in bridges, towers and large shells.',
    'Audible resonance, rattling and fatigue in joints.',
    'Non-destructive testing of welds and concrete.',
    'Negligible bulk effect; micro-defect interrogation only.',
  ],
};

const Map<Medium, List<String>> _microNotes = {
  Medium.air: [
    'Molecular mean-free-path effects begin to matter.',
    'Pressure fluctuations at molecular scale are averaged out.',
    'Mean free path approaches wavelength; continuum breaks down.',
    'No continuum acoustic field exists at this scale.',
  ],
  Medium.water: [
    'Collective molecular motion follows the pressure wave.',
    'Hydrogen-bond network responds to the oscillation.',
    'Cavitation bubbles can form and collapse.',
    'Resolves molecular-scale acoustic contrast.',
  ],
  Medium.steel: [
    'Dislocation and grain-boundary motion contribute.',
    'Elastic lattice vibrations dominate.',
    'Grain size determines scattering strength.',
    'Phonon behaviour becomes the relevant description.',
  ],
  Medium.tissue: [
    'Cell membranes experience low-frequency shear.',
    'Hair-cell stereocilia convert motion to nerve signals.',
    'Thermal and mechanical bio-effects are studied here.',
    'Primarily surface heating at very high frequency.',
  ],
  Medium.cells: [
    'Membrane tension and cytoskeleton respond.',
    'Ion-channel mechanosensing is possible.',
    'Temporary pores allow controlled molecular uptake.',
    'Organelle-scale imaging becomes feasible.',
  ],
  Medium.structures: [
    'Micro-cracks open and close with the cycle.',
    'Fatigue cracks initiate at stress concentrations.',
    'Small flaws are detectable by scattered waves.',
    'Only microscopic defect signatures remain.',
  ],
};

const Map<Medium, List<String>> _macroNotes = {
  Medium.air: [
    'Large air masses move; wind instruments feel this band.',
    'Everyday sound, speech and environmental noise.',
    'Used by ultrasonic cleaners and proximity sensors.',
    'Not noticeable at macroscopic distance.',
  ],
  Medium.water: [
    'Ocean swell and seiche modes can be excited.',
    'Sonar, whale song and underwater communication.',
    'High-resolution bathymetry and medical imaging.',
    'Limited to microscopic penetration depths.',
  ],
  Medium.steel: [
    'Large beams and plates can resonate dangerously.',
    'Machinery noise and singing of metal structures.',
    'Industrial cleaning and weld inspection.',
    'No significant bulk vibration at this frequency.',
  ],
  Medium.tissue: [
    'Standing on a vibrating platform affects balance.',
    'Loud sound and direct contact are perceived.',
    'Physiotherapy and diagnostic ultrasound.',
    'Superficial heating only; deep tissue is unaffected.',
  ],
  Medium.cells: [
    'Tissue-level deformation from low-frequency motion.',
    'Sound is perceived by the organism, not single cells.',
    'Microbubble contrast agents respond strongly.',
    'Single-cell detail requires acoustic microscopy.',
  ],
  Medium.structures: [
    'Bridge and building resonance is the main concern.',
    'Windows and panels rattle at matching modes.',
    'Inspection of beams, pipelines and concrete.',
    'Effect confined to surface microstructure.',
  ],
};

EffectInfo describeEffects(Medium medium, Scale scale, double hz) {
  final band = _bandIndex(hz);
  final micro = scale == Scale.micro;
  return EffectInfo(
    title: '${medium.label} · ${micro ? 'micro' : 'macro'} · ${_bandNames[band]}',
    summary: _summaries[medium]![band],
    points: [
      micro ? _microNotes[medium]![band] : _macroNotes[medium]![band],
      'Approx. wavelength: ${wavelength(hz, medium)}',
      'Current frequency: ${FrequencyRange.format(hz)}',
    ],
  );
}

class EffectsPanel extends StatelessWidget {
  final double hz;
  final Medium medium;
  final Scale scale;
  final ValueChanged<Medium> onMediumChanged;
  final ValueChanged<Scale> onScaleChanged;

  const EffectsPanel({
    super.key,
    required this.hz,
    required this.medium,
    required this.scale,
    required this.onMediumChanged,
    required this.onScaleChanged,
  });

  @override
  Widget build(BuildContext context) {
    final info = describeEffects(medium, scale, hz);
    final activeBand = _bandIndex(hz);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(
          'Effects at ${FrequencyRange.format(hz)}',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF8BE9FD),
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final option in Medium.values)
              FilterChip(
                label: Text('${option.emoji} ${option.label}'),
                selected: option == medium,
                onSelected: (_) => onMediumChanged(option),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SegmentedButton<Scale>(
          segments: const [
            ButtonSegment(value: Scale.micro, label: Text('Micro structure')),
            ButtonSegment(value: Scale.macro, label: Text('Macro structure')),
          ],
          selected: {scale},
          onSelectionChanged: (values) => onScaleChanged(values.first),
        ),
        const SizedBox(height: 16),
        Card(
          color: const Color(0xFF0E1828),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  info.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB8E6FF),
                  ),
                ),
                const SizedBox(height: 8),
                Text(info.summary, style: const TextStyle(height: 1.45)),
                const SizedBox(height: 12),
                for (final point in info.points)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('•  '),
                        Expanded(
                          child: Text(point, style: const TextStyle(height: 1.4)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Frequency bands',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < _bandNames.length; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 6),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: i == activeBand
                  ? const Color(0xFF15344D)
                  : const Color(0xFF0D1624),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _bandNames[i],
              style: TextStyle(
                color: i == activeBand
                    ? const Color(0xFF8BE9FD)
                    : Colors.white70,
                fontWeight: i == activeBand ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
        const SizedBox(height: 12),
        const Text(
          'Descriptions are qualitative educational estimates. Real outcomes '
          'depend on amplitude, duration, geometry and material properties.',
          style: TextStyle(fontSize: 12, color: Colors.white54, height: 1.4),
        ),
      ],
    );
  }
}
