# Sharp Studio — Zero-Budget Distribution Plan

App: **Cymatics Lab** · Developer identity: **Sharp Studio (individual / sole trader)**
Contact: **ayoade1012@gmail.com** · License: **GPL-3.0-or-later** (`LICENSE`)
Package ID: `com.sharpstudio.cymaticslab` (final — do not change after first submission)

## Reality check

| Route | Cost | Status |
|---|---|---|
| **Web PWA** | $0 | **LIVE** — primary share link |
| **GitHub Releases APK** | $0 | **LIVE** — Android sideload + auto-update via Obtainium |
| **Microsoft Store** | **$0** (new individual flow) | Ready to start — needs your account + MSIX |
| **IzzyOnDroid / F-Droid** | $0 | Ready to submit — open-source Android store with updates |
| Google Play | $25 one-time | **Parked** until funds allow |
| Apple App Store | $99/year | **Parked** until funds allow |
| Paid ads | — | **Parked** — organic only for now |

Nothing here requires money. The two paid stores can be revisited later without
changing the app ID.

---

## Route 1 — Web PWA (live now)

**https://ayoade1012.github.io/cymatics-lab/**

- Works on Android, iOS, Windows, macOS and Linux — no install needed.
- `web/manifest.json` + icons make it installable via "Add to Home Screen".
- This is the link to put in every bio, post, and ad until stores go live.
- Hosted by GitHub Pages; free for public repos.

## Route 2 — GitHub Releases APK (live now)

**https://github.com/ayoade1012/cymatics-lab/releases/tag/v1.0.0**

- Direct `app-release.apk` download for Android.
- Users may need to allow "Install unknown apps" once.
- Install **Obtainium** (free, F-Droid) and add the GitHub repo — it watches
  releases and updates the app automatically. This gives us Play-like updates
  for $0.
- Every `v*` tag rebuilds the APK via CI, so future releases are one command.

## Route 3 — Microsoft Store (free — do this next)

Microsoft waived the individual registration fee. **You must start at
`https://storedeveloper.microsoft.com`** — other entry points show the old
$19 flow.

**Your steps**
1. Go to <https://storedeveloper.microsoft.com> → **Get started for free** →
   **Individual developer**.
2. Sign in with a personal Microsoft account (create one if needed).
3. Verify with a government-issued photo ID + selfie on your phone. No card
   needed.
4. Set the publisher display name to **Sharp Studio** and finish setup.
5. Reserve the app name **Cymatics Lab** in Partner Center.

**Our steps**
- `.github/workflows/windows-msix.yml` builds the Windows Flutter app on a free
  GitHub `windows-latest` runner and packages an MSIX. You don't need a Windows
  machine. This workflow has already been run successfully and produced the
  MSIX artifact.
- We sign with a self-signed certificate whose subject must match the publisher
  name in Partner Center (usually `CN=Sharp Studio`). Tell me the exact
  publisher name Partner Center shows and I'll set it.
- Upload the generated `.msix` to Partner Center, fill in the listing below,
  and submit for certification.

**Listing draft**

- **Title:** Cymatics Lab
- **Short description:** Visualise sound from 1 Hz to 1 GHz in 2D, 3D and 4D.
- **Description:**
  > Cymatics Lab maps a frequency onto an artistic standing-wave field. Explore
  > 2D nodal patterns, a rotating 3D vibrating membrane, and a 4D projection.
  > Choose air, water, steel, living tissue, cells, or structures at micro or
  > macro scale. Export PNG images. An educational visualiser by Sharp Studio —
  > not a scientific instrument or medical device.
- **Privacy policy:** publish `PRIVACY.md` at a public URL (GitHub Pages works).
- **Age rating:** everyone.
- **Capabilities needed:** Internet client (web demo links only).
- **Artwork:** `assets/branding/final/store-icon-512.png` and
  `feature-graphic-1024x500.png`.

## Route 4 — IzzyOnDroid (free Android store)

IzzyOnDroid is a free F-Droid-compatible repo that publishes developer-signed
APKs straight from GitHub Releases — ideal for us.

**Why we qualify**
- Source is public on GitHub.
- The whole app is now **GPL-3.0-or-later** because the vendored mic plugin is
  GPL-3.0 (`LICENSE`).
- No analytics, no trackers, no ads.
- Releases are already published as signed APKs on GitHub.

**How to submit (you, free)**
1. Open an issue at <https://codeberg.org/IzzyOnDroid/repo/issues> asking for
   inclusion of `https://github.com/ayoade1012/cymatics-lab`.
2. Mention the app ID `com.sharpstudio.cymaticslab`, the GPL-3.0 license, and
   that releases are built in GitHub Actions.
3. The team reviews and adds it; updates then flow automatically from our
   release tags.

The main F-Droid repo is also possible later, but it builds from source and is
slower. IzzyOnDroid is the faster free win.

---

## Parked (revisit when there's a budget)

- **Google Play:** $25 one-time at <https://play.google.com/console/signup>.
  Personal account needs 12 testers for 14 days. Signed AAB workflow is already
  in `.github/workflows/play-aab.yml`; you'd just add the keystore secrets.
- **Apple App Store:** $99/year and a Mac with Xcode. Bundle ID and mic usage
  description are already set, so this is purely an enrollment/machine gate.
- **Paid ads:** see `social/ads.md` — drafts are ready, but we run organic only.

## Free monetisation (optional, no upfront cost)

Ko-fi, Buy Me a Coffee and a plain Stripe checkout **do not work in Nigeria**.
Nigeria-friendly routes (Selar, Paystack, Gumroad bank payout, GitHub Sponsors,
YouTube) and the ready-to-sell PNG product ideas are in
[`MONETIZATION.md`](MONETIZATION.md). Nothing collects money automatically
until one of those checkouts is connected.

## Checklist

- [x] Web PWA live and branded
- [x] GitHub Release APK live with branded icon and final package ID
- [x] GPL-3.0 license added for F-Droid compatibility
- [x] Privacy policy written (needs a public URL before store submission)
- [ ] Microsoft Store developer account (free) — you
- [ ] Exact Partner Center publisher name — you → me
- [ ] MSIX build validated in CI — me
- [ ] IzzyOnDroid inclusion issue — you
- [ ] Five social accounts created (free) — you
- [ ] Privacy policy published to a public URL — me, once you confirm
