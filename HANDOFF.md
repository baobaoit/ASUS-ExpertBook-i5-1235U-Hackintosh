# Handoff: rodgod-rr kexts (2026-12-31)

## Goal
macOS 26.7.4: CpuTopologyRebuild (CTR) -> IntelHybridCores (IHC), then WhateverXe (WEX) -> XeGfx **0.2.1-2**. One feature branch per step, PR into `develop/test-rodgod-rr-kexts`. User speaks Vietnamese.

## Where we stopped
- Branch `feature/xegfx-intel-graphics` = develop `603219d` + this file. No XeGfx change yet.
- CTR off (#12), IHC 0.5.2 on (#13) in the repo; **booted from USB 2026-12-31**: selftest `ok`, `state 1`, 2P+8E. Speed and long-run stability not tested.
- The internal EFI boots. It is the way back: do not change it. Agents never write to an EFI partition from macOS, USB included: the user copies.
- `config.plist` is skip-worktree with the real SMBIOS. Never commit it; never put the placeholder one on the USB.
- IHC 0.5.1 took 97 % longer than CTR here (branch `004-intel-hybrid-cores`). 0.5.2 has no fix aimed at it.
- Why 0.2.1-2 (XeGfx issue #23, Vivobook i5-1235U `46a8`): 0.3.0 and 0.3.1 freeze hard, with and without IHC; 0.2.1-2 ran 7 h 22 min clean. Not proven; a 2-3 day test is pending. 0.3.2 has no fix for it. CTR + XeGfx panics (#7).
- Our GPU `4628` is in the 0.2.1-2 ID table; no user report.
- 0.2.1-2 has no signing in its app (new in 0.3.0). AMFIAnchor 0.1.2 already runs here (`InstallStatus` 1).

## Next steps
1. Use the USB boot for 1-2 days: freezes? slow under load? Solve that first.
2. No speed benchmark (user declined, 2026-12-31): judge by daily use.
3. Read #23 again; confirm the version. Back up data, try Recovery.
4. Boot USB on WEX with CTR **and** IHC off: not tried here (the Vivobook also had HT off).
5. Own key: read, then run `setup-ca.sh` (repo `jigyanshu-codes/ASUS-X1504ZA-AlderLake-Hackintosh`, `Utilities/amfianchor`). Add only `XeGfxLocalAnchor.kext` after `AMFIAnchorInjector`; reboot, `InstallStatus` 1 and one more anchor. Keys never enter the repo.
6. On WEX, from the 0.2.1-2 zip (check SHA-256): `sudo bash instalar.sh ensaio`, `sudo ADHOC=1 bash instalar.sh instalar`, then `resign-xegfx.sh`. Boot the internal EFI: WEX must still work.
7. After the user agrees, edit the EFI here, the user copies it to the USB: WEX, CTR, IHC off; iGPU `device-id=FFFF0000`, delete both `framebuffer-*`; remove `-allow3d -disablegfxfirmware -igfxdvmt`; add `-xegfxteste xegfxboot=1 -skaleaoff`.
8. Stable for days: re-enable one at a time (IHC, Skalea).

Remove: `sudo bash /Library/XeGfx-G15/instalar.sh voltar`. No `spindump`/`stackshot` with XeGfx.

## Open decisions
- `-skaleaoff` on the first XeGfx boot: proposed, not agreed.
- User declined `hctest.sh`, `hcoff.nsh`, `cpu-cores.md`; keep the CTR comment.
- `knowledge/opencore-efi.md` still says the internal EFI is not boot-tested: fix it.
