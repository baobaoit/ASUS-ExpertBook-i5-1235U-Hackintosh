# Handoff: rodgod-rr kexts (2026-12-30)

## Goal
macOS 26.7.4: CpuTopologyRebuild (CTR) -> IntelHybridCores (IHC), then WhateverXe (WEX) -> XeGfx 0.3.1. One feature branch per step, PR into `develop/test-rodgod-rr-kexts`. User speaks Vietnamese.

## Where we stopped
- Branch `feature/xegfx-intel-graphics` = develop `603219d` + this file. No XeGfx change yet.
- PR #9 merged: CTR off (#12), IHC 0.5.2 on (#13). ocvalidate exit 0. **No boot result yet.**
- User: the internal EFI boots. It is the way back: do not change it.
- Repo `config.plist` has placeholder SMBIOS. Never copy it over the USB/local one, never commit the real one.
- IHC 0.5.1 took 97 % longer than CTR here (39.97 s / 20.26 s), branch `004-intel-hybrid-cores`. 0.5.2 has no fix aimed at it.
- XeGfx: no report for GPU `4628`. Hard freezes on another i5-1235U, cause unknown (issue #23). Panics with CTR (issue #7).
- XeGfx Setup installs 4 kexts in `/Library/Extensions`, none in the EFI; they match only the fake ID `ffff`.

## Next steps
1. Is IHC 0.5.2 on the USB? If not: back up the USB EFI, copy the kext, edit the CTR and IHC entries as in the repo.
2. Boot USB: `sysctl debug.hc_selftest debug.hc_stat hw.nperflevels hw.physicalcpu` -> `ok`, `state 1`, 2, 10. Slow or freezing: solve that first.
3. Back up data, try Recovery. XeGfx Setup 0.3.1: diagnosis only (a WEX conflict is expected).
4. App: Make the key, then Test EFI with only "Signature with AMFI on" (adds `XeGfxSetupAnchor.kext`). Reboot, check the key is accepted. The private key never enters the repo.
5. Install the driver while on WEX, then boot the internal EFI: WEX must still work. Keep WhateverXe-Graphics installed.
6. After the user agrees, edit the EFI here, then the USB: WEX off; iGPU `device-id=FFFF0000`, delete both `framebuffer-*`; remove `-allow3d -disablegfxfirmware -igfxdvmt`; add `-xegfxteste xegfxboot=1`.
7. Stable for hours: re-enable one at a time (IHC, Skalea, optional `XeGfxWebKit`).

Remove the driver: app > Remove, or `sudo bash /Library/XeGfx-G15/instalar.sh voltar`. No `spindump`/`stackshot` with XeGfx loaded.

## Open decisions
- First XeGfx boot with IHC off and `-skaleaoff`, to isolate faults? Proposed, not agreed.
- User declined `hctest.sh`, `hcoff.nsh`, `cpu-cores.md`, and wants the CTR comment unchanged.
- `knowledge/opencore-efi.md` still says the internal EFI is not boot-tested: fix it.
