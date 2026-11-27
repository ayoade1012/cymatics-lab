# Cymatics Lab

**An official Sharp Studio app.** Brand direction: [`BRAND.md`](BRAND.md) ·
Store deployment plan: [`STORE.md`](STORE.md) · Earning plan (Nigeria):
[`MONETIZATION.md`](MONETIZATION.md) · Privacy policy:
[`PRIVACY.md`](PRIVACY.md) · Social plan: [`SOCIAL.md`](SOCIAL.md) and
[`social/`](social/)

**Try the web demo:** https://ayoade1012.github.io/cymatics-lab/

An interactive Flutter visualiser that maps a frequency control
(**1 Hz → 1 GHz**) onto three views of a standing-wave field:

- **2D** — Chladni-style nodal lines plus radiating wavefronts
- **3D** — the same field rendered as a rotating, shaded vibration membrane
- **4D** — time added as the fourth axis via a rotating tesseract projection
- **Effects** — qualitative effects by medium and scale at the chosen frequency

Frequency can be set with the log slider, preset chips, exact text input
(`440`, `1kHz`, `2.4 GHz`, `1e6`), or live microphone pitch detection on
Android/iOS.

## Extras

- **Play tone** — generates an audible sine preview (clamped to 20 Hz–20 kHz).
- **Mic input** — detects a sung or played pitch and drives the visualisation
  (Android/iOS only).
- **Export PNG** — saves the current 2D/3D/4D view as a PNG. On web it triggers
  a browser download; on desktop/mobile it writes to the app documents folder.
- **Effects tab** — explains what each frequency band does in air, water,
  steel, living tissue, cells, and large structures, at micro or macro scale.

## Media and scales

Choose **Air, Water, Steel, Living tissue, Cells, or Structures**. The medium
changes wavelength and attenuation in the visual field. Switch between
**Micro** and **Macro** scale to change spatial detail. The Effects tab shows:

- what the frequency band does in that medium,
- micro-structural vs macro-structural consequences,
- approximate wavelength in that medium,
- the active frequency band reference.

## Run locally

```bash
cd ~/Documents/Default\ Project/cymatics_lab
source ../cross_platform_demo/setup_env.sh
flutter pub get
flutter run
```

Release builds:

```bash
flutter build apk --release
flutter build web --release --base-href /cymatics-lab/
flutter build linux --release
```

On Linux, `audioplayers` needs the GStreamer development packages available to
`pkg-config` (for example `libgstreamer1.0-dev` and
`libgstreamer-plugins-base1.0-dev`).

All six platform folders are included (`android`, `ios`, `web`, `windows`,
`macos`, `linux`).

## How the frequency mapping works

Actual cymatic figures depend on the resonant modes of a specific physical
plate, so no single pattern is “correct” for a given frequency. This app uses
an artistic/educational model:

```
p = log10(frequency) / 9          # 0 at 1 Hz, 1 at 1 GHz
spatial frequency = (1.4 + 15 * p) * mediumFactor * scaleFactor
animation speed   = 0.35 + 2.2 * p
```

The field is a sum of four drifting plane waves. Bright dots are near nodal
lines (low displacement); colour in 3D encodes height. In 4D, the fourth
coordinate `w` is projected through a perspective divide and rotated, while
the wave field modulates the vertices.

The frequency chips cover 1 Hz, 10 Hz, 100 Hz, 440 Hz (musical A), 1 kHz,
10 kHz, 1 MHz, and 1 GHz. Band labels show infrasound / audible / ultrasound /
hypersound.

## Controls

- Drag the slider, type an exact frequency, or tap a preset chip.
- Use the bottom navigation to switch between 2D, 3D, 4D, and Effects.
- Freeze/play the animation; toggle wavefronts in 2D.
- Use the speaker button for a tone preview, the mic button for live pitch,
  and the download button to export the current pattern.
- Tap **?** for the model explanation in-app.

## Publishing

`.github/workflows/pages.yml` builds and deploys the web demo to GitHub Pages
on every push to `main`. `.github/workflows/release.yml` builds an Android
release APK when a `v*` tag is pushed. `.github/workflows/windows-msix.yml`
packages an MSIX for the (free) Microsoft Store using a free Windows runner.
`.github/workflows/play-aab.yml` is parked for Google Play until there's a
budget. See [`STORE.md`](STORE.md) for the full zero-budget distribution plan.

## Files

- `lib/frequency.dart` — log-scale mapping, formatting, and parsing
- `lib/wave_field.dart` — standing-wave math with medium/scale factors
- `lib/medium.dart` — media, speeds, attenuation, wavelength formatting
- `lib/effects.dart` — effects catalogue and Effects tab
- `lib/painters.dart` — 2D/3D/4D `CustomPainter` implementations
- `lib/tone.dart` — WAV tone generation
- `lib/pitch.dart`, `lib/fft.dart` — microphone pitch detection
- `plugins/mic_stream` — vendored mic plugin with modern Android Gradle config
- `lib/export.dart` — platform-aware PNG saving
- `lib/main.dart` — UI, animation controller, and controls
