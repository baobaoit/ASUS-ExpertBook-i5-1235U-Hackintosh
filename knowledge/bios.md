# BIOS — ASUS ExpertBook B1402CBA

Updated: 2026-12-20 · Status: settings Reported by user; VT-d/HT state Verified in boot log / Windows

## Now
- Version AMI `B1402CBA.317` [V 2026-12-14, see [hardware](hardware.md)]
- Secure Boot **Disabled** [R user 2026-12-19; implied by OpenCore loading]
- Fast Boot **Disabled** [R user 2026-12-19]
- VT-d **Disabled** [R user 2026-12-19; V boot log `092955` has no DMAR]
- Hyper-Threading **Enabled**, 10 cores / 12 logical [V 2026-12-19 Windows `Win32_Processor` + CPUID 0xB]
- No CFG Lock setting exposed → OpenCore `AppleXcpmCfgLock=true` [R user 2026-12-15]
- No DVMT setting → DVMT handled in config.plist (stolenmem) [R user 2026-12-15]
- No UEFI/CSM or XHCI handoff setting; NVMe mode AHCI [R user 2026-12-15]

## Details
Why these matter → [config-plist](config-plist.md):
- Secure Boot off: unsigned OpenCore/kexts won't load otherwise; config uses `SecureBootModel=Disabled`.
- VT-d off: `DisableIoMapper=true` kept anyway (patch still applies).
- HT on: needs the CPUID EBX fix + force-HT kernel patch.

## Decisions
- HT: briefly disabled 2026-12-19, then re-enabled by user decision (same day).

## Open

## Log
- 2026-12-20 — Restructured to token-lean layout.
- 2026-12-19 — User re-enabled Hyper-Threading; verified 12 logical in Windows.
- 2026-12-19 — User disabled Secure Boot, Fast Boot, VT-d; boot log `092955` confirms no DMAR.
- 2026-12-18 — Decided Secure Boot off + `SecureBootModel=Disabled`; `DisableIoMapper` + `AppleXcpmCfgLock`.
- 2026-12-15 — Created from user BIOS check.
