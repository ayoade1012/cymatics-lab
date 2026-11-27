# Sharp Studio — Official Store Deployment Plan

App: **Cymatics Lab** · Developer identity: **Sharp Studio (individual / sole trader)**
Public contact: **ayoade1012@gmail.com**
Version: `1.0.0+1` · Package IDs below are now final and must not change after first submission.

Ready-to-upload artwork is in `assets/branding/final/` (`store-icon-512.png`,
`feature-graphic-1024x500.png`, `app-icon-1024.png`). See `BRAND.md`.

| Platform | Bundle / package ID | Status |
|---|---|---|
| Google Play | `com.sharpstudio.cymaticslab` | Ready for upload once account + signed AAB exist |
| Apple App Store | `com.sharpstudio.cymaticslab` | Ready for Xcode archive once enrollment + Mac exist |
| Microsoft Store | `com.sharpstudio.cymaticslab` (MSIX identity set in Partner Center) | Listing draft ready; packaging needs Windows |

## What I can and cannot do

I can prepare all code, identifiers, permissions, signing configuration, listing
copy, privacy policy, screenshots plans, CI workflows, and ad/content drafts.

I **cannot** create developer or social accounts: registration needs your legal
name, government ID, phone, payment method, and email/2FA codes. Those stay in
your hands. I can walk you through each signup step and review what you enter.

## 1. Google Play (do this first — cheapest and fastest)

**Fees / requirements**
- One-time **$25 USD** registration fee.
- Personal account is correct for an individual / sole trader. You cannot switch
  to an organisation account later, so choose deliberately.
- New personal accounts need a **closed test with at least 12 testers for 14 days**
  before you can request public release.
- Government ID and a public developer name (use "Sharp Studio").

**Account setup (you)**
1. Go to <https://play.google.com/console/signup> and sign in with a dedicated
   Google account, e.g. `sharp.studio@gmail.com`. Use 2FA.
2. Choose **Personal / Individual**, developer name **Sharp Studio**, verify your
   identity and pay $25.
3. Create the app: **Cymatics Lab**, default language English (US).

**Build we need to upload**
- Google Play requires an **Android App Bundle (.aab)**, not the APK.
- It must be signed with a dedicated **upload key** (not the debug key currently
  used for local builds).

**Create the upload keystore (one time — keep this file safe)**
```bash
keytool -genkeypair -v -storetype PKCS12 \
  -keystore ~/sharpstudio-upload.jks \
  -alias sharpstudio \
  -keyalg RSA -keysize 2048 -validity 10000
```
Then add these GitHub repository secrets (Settings → Secrets → Actions):
- `ANDROID_UPLOAD_KEYSTORE_B64` — `base64 -w0 ~/sharpstudio-upload.jks`
- `ANDROID_UPLOAD_STORE_PASSWORD`
- `ANDROID_UPLOAD_KEY_ALIAS` = `sharpstudio`
- `ANDROID_UPLOAD_KEY_PASSWORD`

Then run the **Google Play AAB** workflow manually, or push a `v*` tag once the
tag trigger is enabled in `.github/workflows/play-aab.yml`. Upload the resulting
`app-release.aab`.

**Play Console forms**
- **App access:** all features are available without credentials → "All functionality available."
- **Sensitive permissions:** declare `RECORD_AUDIO` — microphone used only for
  on-device pitch detection; no audio is recorded, stored, or transmitted.
- **Data safety:** no data collected, no data shared, no analytics SDKs in this build.
- **Content rating:** complete the questionnaire (no violence, no gambling, etc.).
- **Target API:** declare compliance with Play's target API policy.
- **Privacy policy URL:** publish `PRIVACY.md` at a public URL and paste it in.
- **Store listing:** copy from the drafts below.

**Assets needed**
- 512×512 PNG app icon (from the chosen Sharp Studio logo).
- 1024×500 feature graphic.
- 2–8 phone screenshots (1080×1920 recommended) and optional tablet screenshots.
- Short description (≤80 chars) and full description (≤4000 chars) below.

### Google Play listing draft

**Short description**
> Visualise sound from 1 Hz to 1 GHz in 2D, 3D and 4D. Play a tone, sing into the mic, and export your pattern.

**Full description**
> Cymatics Lab turns a frequency into a living pattern.
>
> Set any frequency from 1 Hz to 1 GHz with the slider, preset chips, or exact
> input (try 440, 1kHz, 2.4 GHz, 1e6). Explore the same field three ways:
> 2D Chladni-style nodal lines, a rotating 3D vibration membrane, and a 4D
> time-projected tesseract.
>
> Choose a medium — air, water, steel, living tissue, cells, or structures —
> and switch between micro and macro scale to see how wavelength and damping
> change the pattern. The Effects tab explains what each band does.
>
> Extras:
> • Play a generated sine tone preview (20 Hz–20 kHz)
> • Sing or play a note into the microphone for live pitch detection
> • Export the current view as a PNG
> • Freeze the animation and toggle wavefronts
>
> Built by Sharp Studio. The visuals are an artistic, educational standing-wave
> model, not a physically exact vibrating-plate simulation, and make no medical
> claims.

## 2. Apple App Store

**Fees / requirements**
- **$99 USD/year** Apple Developer Program membership.
- Final archive and upload **must be done on a Mac with Xcode** — I cannot do
  that from this Linux machine. I can prepare everything else.
- HTTPS is used by the web demo only; the app itself has no server calls.

**Already prepared in the repo**
- Bundle ID `com.sharpstudio.cymaticslab` (set in the Xcode project).
- `NSMicrophoneUsageDescription` in `ios/Runner/Info.plist` — required or the
  app will crash when the mic is used and Apple will reject it.

**Remaining steps (you, on a Mac)**
1. Enrol at <https://developer.apple.com/programs/enroll/> as an
   **Individual / Sole Proprietor** using "Sharp Studio" as the public name.
2. Open `ios/Runner.xcworkspace` in Xcode, set the team, and create an
   App ID + provisioning profile for the bundle ID above.
3. Archive and distribute to **TestFlight**, then submit for review.
4. App Privacy "nutrition label": no data collected, no tracking.
5. Export compliance: no proprietary encryption.

### App Store listing draft

**Name (≤30 chars)**
> Cymatics Lab

**Subtitle (≤30 chars)**
> Sound made visible, 1Hz–1GHz

**Keywords**
> cymatics,sound,wave,frequency,visualizer,chladni,tone,mic,physics,4d

**Description**
> Cymatics Lab turns a frequency into a living pattern.
>
> Set any frequency from 1 Hz to 1 GHz using the slider, presets, or exact
> input. Explore it in 2D nodal lines, a rotating 3D membrane, and a 4D
> time-projected tesseract.
>
> Pick a medium — air, water, steel, living tissue, cells, or structures —
> and switch between micro and macro scale. Play a tone, sing into the
> microphone to drive the visual with your pitch, and export the result as
> a PNG.
>
> An artistic, educational visualiser by Sharp Studio. Not a scientific
> instrument and not a medical device.

## 3. Microsoft Store

**Fees / requirements**
- Partner Center account at <https://partner.microsoft.com/> (individual
  registration has a small one-time fee; check current pricing at signup).
- Packaging as MSIX needs Windows. Flutter's Windows build output plus an MSIX
  packaging step produces the upload package.

**Ready**
- Listing copy below, privacy policy, and the final identity name.

**Needed from you**
1. Create the Partner Center account and reserve the app name **Cymatics Lab**.
2. Provide a Windows machine (or a Windows CI runner) for MSIX packaging and
   signing with a certificate you create there.
3. Complete the age rating and privacy questionnaire.

### Microsoft Store listing draft

**Title**
> Cymatics Lab

**Short description**
> Visualise sound from 1 Hz to 1 GHz in 2D, 3D and 4D.

**Description**
> Cymatics Lab maps a frequency onto an artistic standing-wave field.
> Explore 2D nodal patterns, a 3D vibrating membrane, and a 4D projection.
> Choose air, water, steel, living tissue, cells, or structures at micro or
> macro scale. Play a tone, detect a pitch from your microphone (mobile), and
> export PNG images. By Sharp Studio. Educational/artistic model, not a
> scientific instrument or medical device.

## Shared release checklist

- [ ] Logo option chosen → generate 512×512 icon + feature graphic
- [ ] Store accounts created by you ($25 Google, $99/yr Apple, Partner Center)
- [ ] Upload keystore generated and secrets added to GitHub
- [ ] Privacy policy published at a public URL
- [ ] Screenshots captured from the final branded build
- [ ] Closed test with 12 testers for 14 days (Google)
- [ ] TestFlight review (Apple)
- [ ] Store pages submitted, then version bumps via `pubspec.yaml` `version:`
- [ ] Social accounts announced (see `SOCIAL.md`)

## Important marketing guardrail

Do not claim the app measures real physical cymatics, cures anything, or has
medical/therapeutic effects. Describe it as an **artistic, educational
visualiser**. This keeps store reviews and ad platforms happy.
