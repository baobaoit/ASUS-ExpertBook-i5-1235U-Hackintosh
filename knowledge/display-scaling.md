# Display scaling (Skalea)

Updated: 2027-01-01 · Status: 1.0.50 runs from USB at 1.125×; watching Safari and the Dock in daily use

## Now
- In use: **1.125×** = UI 1707×960 drawn at the panel's native 1920×1080, 60 Hz; `backingScaleFactor` 1.125 [V 2027-01-01 CoreGraphics, AppKit]. User's choice since 2027-01-01; 1.20× (UI 1600×900) before
- Repo EFI: `Skalea.kext` 1.0.50 ([release](https://github.com/ConradZn/Skalea/releases/tag/v1.0.50), zip sha256 `28b7d931…daf29` matches GitHub), `Kernel > Add` #31, Min 25.0.0 / Max 25.99.99 [V 2027-01-01 ocvalidate exit 0]. Loaded: `Skalea_Status=active`, 30 pages, 25G429, with XeGfx [V 2027-01-01 ioreg]. Adds a 5-tile picker in System Settings > Displays (app optional), fixes Finder `SIGBUS` after sleep/memory pressure, scrolling, Screen Sharing [R release notes]
- Not on the internal EFI.
- Has exact patches for builds 25G429 (26.7.4) and 25G450 (26.7.5) [R source]; this machine runs 25G429 [V 2026-12-26 sw_vers]
- **Black grid lines in Safari at 1.20×** [user 2027-01-01]: likely seams between WebKit's 512 pt tiles, 614.4 px at 1.20× [R WebKit `TileController`]. Same bug open upstream, no reply: [Skalea #5](https://github.com/ConradZn/Skalea/issues/5), lines ~820 px apart = 512 × 1.60. XeGfx's part not ruled out [?]
- At 1.125× tiles are 576 px: no lines at 24 settled scroll positions, white page on white and on black, 1 px control line detected [V 2027-01-01 WKWebView self-capture]. Not run at 1.20×; motion and real sites not covered
- **1.25× with XeGfx 0.2.1-2 and Skalea 1.0.43: vertical stripes on the Dock follow the mouse**; gone at 1.20×, back at 1.25× [user 2026-12-31]. Same panel mode in both [V 2026-12-31 CoreGraphics], so tied to drawing at that scale; the hardware cursor (XeGfx issue #50) is unlikely. Dock at 1.125× not checked [?]
- The chosen scale survives a restart [user, tested earlier with `Skalea.app`]
- Kill switch: boot-arg `-skaleaoff`. Does not run in Recovery, the installer or safe mode (`AllowNormal` only) [R source]
- **Disable it before every macOS update:** on an unknown 26.x build it only logs a warning and still applies every patch whose bytes match [R source]

## Details
**What it does:** adds nine modes (1.125×–1.875×) at native pixels by patching CoreDisplay, SkyLight, QuartzCore, AppKit, CoreGraphics and Finder pages in memory; nothing on disk changes [R source].

**Shared hook:** routes `_cs_validate_page`, as do RestrictEvents, BlueToolFixup and BTLEAdvFixup. Lilu 1.7.2 chains these and panics only if a short jump is involved; Skalea uses `routeMultipleLong`, which is chainable [R source]. The other three already run together (`BTLEAdvHookRouted=1`) [V 2026-12-26 ioreg]; all four together work, still `1` with Skalea loaded [V 2026-12-26 ioreg]. Loaded after BTLEAdvFixup so the working order is unchanged.

**Recheck after a kext or macOS change:**
1. `ioreg -rn Skalea | grep Skalea_` → `Skalea_Status=active`; `Skalea_PatchedPages` is 30 on 1.0.50 [V 2027-01-01], was 31 on 1.0.43. `partial` (29) right after boot is normal: pages are patched when first used [V 2026-12-26]. `PixelAlignment`, `ButtonClip`, `Progress` stay `inactive` on 25G429; `ZenButtons` needs Zen Browser.
2. `ioreg -l -w0 | grep BTLEAdvHookRouted` → still `1`.
3. Check text, Finder (rename, drag, relaunch), Chrome, CPU use, Wi-Fi, Bluetooth, restart, shutdown.
4. Trouble: add `-skaleaoff`, or boot the internal EFI.

## Decisions
- Skalea over 2× HiDPI tools (BetterDisplay): native pixels, less iGPU work (2026-12-26).
- `Skalea.app` v1.0.43.1 is used to pick the mode, in `/Applications`: the modes are only in the full CoreGraphics list, not the default one [V 2026-12-26]. Closed-source, ad-hoc signed.
- 1.125× over 1.20× (user, 2027-01-01): whole-pixel WebKit tiles. 512 pt tiles are whole at 1.125, 1.25, 1.50, 1.75, 1.875×; not at 1.20, 1.333, 1.429, 1.60×.
- Not 1.25× (user, 2026-12-31): Dock stripes with XeGfx. Skalea 1.0.44–1.0.50 notes name no fix for them [R].
- Its sRGB profile button: leave off unless Chrome dark pages flicker on tab close hover; it changes colours in every app [R README].

## Open
- [ ] 1.0.50: finish the recheck list (text, Finder, Wi-Fi, Bluetooth, CPU use).
- [ ] 1.125× in daily use: Safari grid lines on bright pages, Dock stripes. If lines return, measure the spacing: ~576 px = tiles, else suspect XeGfx.
- [ ] Skalea #5: watch for a fix. Design: round both tile edges once, width = right − left, as its SkyLight patch does.
- [ ] Restart and shutdown with Skalea loaded. `shutdown_stall` reports from 24-26 Dec are older than Skalea.

## Log
- 2027-01-01 — 1.0.50 booted; 1.20× → 1.125× for Safari grid lines; seam test clean.
- 2027-01-01 — Skalea 1.0.43 → 1.0.50 in the repo EFI.
- 2026-12-26 — Booted from USB with Skalea; 1.25× set with `Skalea.app`; no Skalea, Finder or WindowServer crash reports after 35 min.
- 2026-12-26 — Skalea 1.0.43 added to the repo EFI; ocvalidate exit 0 on local + committed copy. Six days old upstream, with same-day hotfixes: re-check releases before wider use.
