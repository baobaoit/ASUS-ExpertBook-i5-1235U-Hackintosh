# Display scaling (Skalea)

Updated: 2026-12-31 · Status: works from USB boot, in daily use at 1.20×; restart/shutdown not tested yet

## Now
- In use: **1.20×** = UI 1600×900 drawn at the panel's native 1920×1080, 60 Hz [V 2026-12-31 CoreGraphics]. User's choice since 2026-12-31; 1.25× (UI 1536×864) before
- `Skalea.kext` 1.0.43 (release [v1.0.43.1](https://github.com/ConradZn/Skalea/releases/tag/v1.0.43.1), zip sha256 `114238f1…95b79` matches GitHub), `Kernel > Add` #30, Min 25.0.0 / Max 25.99.99 [V 2026-12-26 ocvalidate exit 0]
- Loaded from USB boot: `Skalea_Status=active`, 31 of 31 patches on 25G429, next to WhateverXe on Alder Lake; user reports it looks good [V 2026-12-26 ioreg + user]. Not on the internal EFI.
- Has exact patches for builds 25G429 (26.7.4) and 25G450 (26.7.5) [R source]; this machine runs 25G429 [V 2026-12-26 sw_vers]
- **1.25× with XeGfx 0.2.1-2: vertical stripes on the Dock follow the mouse**; gone at 1.20×, back at 1.25× [user 2026-12-31]. Same panel mode in both [V 2026-12-31 CoreGraphics], so tied to drawing at that scale; the hardware cursor (XeGfx issue #50) is unlikely. Not reported on WhateverXe, not compared directly
- The chosen scale survives a restart [user, tested earlier with `Skalea.app`]
- Kill switch: boot-arg `-skaleaoff`. Does not run in Recovery, the installer or safe mode (`AllowNormal` only) [R source]
- **Disable it before every macOS update:** on an unknown 26.x build it only logs a warning and still applies every patch whose bytes match [R source]

## Details
**What it does:** adds nine modes (1.125×–1.875×) at native pixels by patching CoreDisplay, SkyLight, QuartzCore, AppKit, CoreGraphics and Finder pages in memory; nothing on disk changes [R source].

**Shared hook:** routes `_cs_validate_page`, as do RestrictEvents, BlueToolFixup and BTLEAdvFixup. Lilu 1.7.2 chains these and panics only if a short jump is involved; Skalea uses `routeMultipleLong`, which is chainable [R source]. The other three already run together (`BTLEAdvHookRouted=1`) [V 2026-12-26 ioreg]; all four together work, still `1` with Skalea loaded [V 2026-12-26 ioreg]. Loaded after BTLEAdvFixup so the working order is unchanged.

**Recheck after a kext or macOS change:**
1. `ioreg -rn Skalea | grep Skalea_` → `Skalea_Status=active`, `Skalea_PatchedPages=31`. `partial` (29) right after boot is normal: pages are patched when first used [V 2026-12-26]. `PixelAlignment`, `ButtonClip`, `Progress` stay `inactive` on 25G429; `ZenButtons` needs Zen Browser.
2. `ioreg -l -w0 | grep BTLEAdvHookRouted` → still `1`.
3. Check text, Finder (rename, drag, relaunch), Chrome, CPU use, Wi-Fi, Bluetooth, restart, shutdown.
4. Trouble: add `-skaleaoff`, or boot the internal EFI.

## Decisions
- Skalea over 2× HiDPI tools (BetterDisplay): native pixels, less iGPU work (2026-12-26).
- `Skalea.app` v1.0.43.1 is used to pick the mode, in `/Applications`: the modes are only in the full CoreGraphics list, not the default one [V 2026-12-26]. Closed-source, ad-hoc signed.
- 1.20× over 1.25× (user, 2026-12-31): no Dock stripes with XeGfx, UI about 4 % smaller. Skalea 1.0.44–1.0.49 notes name no fix for them [R].
- Its sRGB profile button: leave off unless Chrome dark pages flicker on tab close hover; it changes colours in every app [R README].
- v1.0.44 skipped: its only kext change is for Zen/Firefox [R source].

## Open
- [ ] Restart and shutdown with Skalea loaded. `shutdown_stall` reports from 24-26 Dec are older than Skalea.

## Log
- 2026-12-26 — Booted from USB with Skalea; 1.25× set with `Skalea.app`; no Skalea, Finder or WindowServer crash reports after 35 min.
- 2026-12-26 — Skalea 1.0.43 added to the repo EFI; ocvalidate exit 0 on local + committed copy. Six days old upstream, with same-day hotfixes: re-check releases before wider use.
