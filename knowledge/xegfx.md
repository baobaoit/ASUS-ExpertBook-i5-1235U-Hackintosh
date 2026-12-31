# XeGfx graphics driver — ASUS ExpertBook B1402CBA

Updated: 2026-12-31 · Status: 0.2.1-2 runs from USB (Metal 4); long-run stability and speed open

## Now
- **XeGfx 0.2.1-2** replaces WhateverXe (WEX) on the USB boot; the internal EFI stays on WEX as the way back [user 2026-12-31]
- First boot: `debug.xegfx_stage` 7, Metal 4, start confirmed by its guard, 0 failed frames, no GPU hang; key accepted (`InstallStatus` 1, `AnchorCount` 2) [V 2026-12-31 sysctl, ioreg, guard log]
- User finds it a little slower than WEX. At 8 min up: 41 slow page pins at startup (worst reloc 330 ms), none new in 40 s; GPU at 300 of 1200 MHz on light load; `debug.xegfx_spin` max 42 ms, long 4 [V 2026-12-31 sysctl]
- H.264 and HEVC decode on the GPU: 1080p test clips, 10 of 10 frames each with hardware required, by the XeGfx decoder [V 2026-12-31 VideoToolbox + `XEVT_LOG=1`]. `VTIsHardwareDecodeSupported` says no for H.264 until the Metal plugin is loaded in that process, then yes: a false alarm, nothing to fix
- Loaded with it: IntelHybridCores 0.5.2 and Skalea (user's choice). Never with WEX or CpuTopologyRebuild (panics, XeGfx issue #7) [R]
- Driver lives in macOS, shared by both boots: 4 kexts in `/Library/Extensions` (match only the fake ID `ffff`), Metal plugin in `/Library/GPUBundles`. Config values → [config-plist](config-plist.md)
- Local only, never in git: `XeGfxLocalAnchor.kext` (own public key, `.git/info/exclude`) and the XeGfx `config.plist`. The committed config is still WEX.
- Skalea 1.25x draws stripes on the Dock with XeGfx; 1.20x is clean → [display-scaling](display-scaling.md)
- **No `spindump`/`stackshot` with XeGfx loaded** (panics) [R INSTALL.md]

## Details
**Signing:** 0.2.1-2 is ad hoc signed and its app cannot sign with an own key (new in 0.3.0). Private key and certificates: `~/xegfx-amfi-signing`, never in the repo; leaf expires 2027-12-31. After every install or update sign again with `resign-xegfx.sh` (repo `jigyanshu-codes/ASUS-X1504ZA-AlderLake-Hackintosh`, `Utilities/amfianchor`), checked `rcodesign` 0.29.0 on PATH. Package and tools: `~/Downloads/XeGfx-0.2.1-2-check`.

**Install:** `sudo bash instalar.sh ensaio` (dry run), `sudo ADHOC=1 bash instalar.sh instalar`, then sign.

**Remove:** `sudo bash /Library/XeGfx-G15/instalar.sh voltar`; from Recovery `bash "/Volumes/<data>/Library/XeGfx-G15/instalar.sh" voltar "/Volumes/<data>"`. Keep the WhateverXe-Graphics pkg installed.

**If it freezes:** boot the internal EFI; then IntelHybridCores off, then `-skaleaoff`, one at a time.

## Decisions
- 0.2.1-2, not 0.3.x (2026-12-31): on a Vivobook i5-1235U (`46a8`) 0.3.0 and 0.3.1 freeze hard, with and without IntelHybridCores; 0.2.1-2 ran 7 h 22 min clean. Not proven; 0.3.2 has no fix for it [R XeGfx issue #23]. Our GPU `4628` is in its ID table, no user report.
- No speed benchmark (user, 2026-12-31): judge by daily use.
- Internal EFI moves to XeGfx only after days of stability, from Windows, with a tested WEX USB as the way back.

## Open
- [ ] HDMI out: not working on a Vivobook with XeGfx 0.3.0 [R jigyanshu-codes README].
- [ ] Freezes over days; does `debug.xegfx_spin` `long` rise above 4?
- [ ] Still slow after the shader caches fill? Try a higher `debug.xegfx_freq_min` (resets on restart).
- [ ] Issue #23: result of the 2-3 day test on 0.2.1-2.
- [ ] Publish the XeGfx config with placeholder SMBIOS and without the `XeGfxLocalAnchor` entry.

## Log
- 2026-12-31 — Installed, signed with the own key, first boot from USB OK.
