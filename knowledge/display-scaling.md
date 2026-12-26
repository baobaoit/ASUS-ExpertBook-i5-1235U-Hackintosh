# Display scaling (Skalea)

Updated: 2026-12-26 · Status: Skalea.kext in the repo EFI, enabled; not booted yet

## Now
- Goal: same UI size as today's 1600×900, but drawn at the panel's native 1920×1080 = Skalea **1.20×**. Before Skalea macOS runs a plain 1600×900 mode (1600×900 pixels, stretched, not HiDPI) [V 2026-12-26 CoreGraphics]
- `Skalea.kext` 1.0.43 (release [v1.0.43.1](https://github.com/ConradZn/Skalea/releases/tag/v1.0.43.1), zip sha256 `114238f1…95b79` matches GitHub), `Kernel > Add` #29, Min 25.0.0 / Max 25.99.99 [V 2026-12-26 ocvalidate exit 0]
- In the repo EFI only; not on the USB or internal EFI yet.
- Has exact patches for builds 25G429 (26.7.4) and 25G450 (26.7.5) [R source]; this machine runs 25G429 [V 2026-12-26 sw_vers]
- Kill switch: boot-arg `-skaleaoff`. Does not run in Recovery, the installer or safe mode (`AllowNormal` only) [R source]
- **Disable it before every macOS update:** on an unknown 26.x build it only logs a warning and still applies every patch whose bytes match [R source]

## Details
**What it does:** adds nine modes (1.125×–1.875×) at native pixels by patching CoreDisplay, SkyLight, QuartzCore, AppKit, CoreGraphics and Finder pages in memory; nothing on disk changes [R source].

**Shared hook:** routes `_cs_validate_page`, as do RestrictEvents, BlueToolFixup and BTLEAdvFixup. Lilu 1.7.2 chains these and panics only if a short jump is involved; Skalea uses `routeMultipleLong`, which is chainable [R source]. The other three already run together (`BTLEAdvHookRouted=1`) [V 2026-12-26 ioreg]; all four together: [?]. Loaded after BTLEAdvFixup so the working order is unchanged.

**Boot test (USB):**
1. `ioreg -rn Skalea | grep Skalea_` → `Skalea_Status=active`, `Skalea_Build=25G429`; note `Skalea_PatchedPages`.
2. `ioreg -l -w0 | grep BTLEAdvHookRouted` → still `1`.
3. Pick 1.20× (UI 1600×900, pixels 1920×1080). Check text, Finder (rename, drag, relaunch), Chrome, CPU use, Wi-Fi, Bluetooth, restart, shutdown.
4. Trouble: add `-skaleaoff`, or boot the internal EFI.

## Decisions
- Skalea over 2× HiDPI tools (BetterDisplay): native pixels, less iGPU work (2026-12-26).
- `Skalea.app` left out: closed-source binary, and the modes come from the kext. Use it only if macOS does not list them.

## Open
- [ ] USB boot test (steps above). No report found of Skalea with WhateverXe or Alder Lake.
- [ ] Are the new modes selectable without `Skalea.app`?

## Log
- 2026-12-26 — Skalea 1.0.43 added to the repo EFI; ocvalidate exit 0 on local + committed copy. Six days old upstream, with same-day hotfixes: re-check releases before wider use.
