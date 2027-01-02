# OpenCore 1.0.9 Reference Manual (Configuration.pdf) — markdown copy

- Last updated: 2027-01-02
- Status: **Reported** (upstream documentation, verbatim conversion)
- Source: `acidanthera/OpenCorePkg` tag `1.0.9`, `Docs/Configuration.tex` —
  the LaTeX source the bundled `OpenCore-1.0.9-RELEASE/Docs/Configuration.pdf`
  is built from. SHA256 of the `.tex` used:
  `68642a0dfd6c512e42e4f74c442a3ec78dcd6256219e8628910d061b22d3e320`
- Conversion: pandoc 3.9, `-f latex -t gfm --wrap=none`, then split by
  top-level section (title page dropped). Content is unedited.

**Agents: read the one section file you need instead of re-reading the
PDF.** Each file is the full upstream text for that section, including
every key's Type / Failsafe / Description. Use `Grep` on this folder for a
key name (e.g. `ProvideCurrentCpuInfo`) to jump to it.

This folder is generated reference material, not a project note: do not
edit the section files by hand — regenerate them when OpenCore is
upgraded, and record machine-specific decisions in the topic notes
(`../opencore-efi.md` etc.).

## Sections

| File | Section | Subsections |
|---|---|---|
| [01-introduction.md](01-introduction.md) | Introduction | Generic Terms |
| [02-configuration.md](02-configuration.md) | Configuration | Terms; Processing; Structure |
| [03-setup.md](03-setup.md) | Setup | Directory Structure; Installation and Upgrade; Contribution; Coding conventions; Debugging |
| [04-acpi.md](04-acpi.md) | ACPI | Add; Delete; Patch; Quirks |
| [05-booter.md](05-booter.md) | Booter | MmioWhitelist; Patch; Quirks |
| [06-deviceproperties.md](06-deviceproperties.md) | DeviceProperties | Properties; Common Properties |
| [07-kernel.md](07-kernel.md) | Kernel | Add; Block; Emulate; Force; Patch; Quirks; Scheme |
| [08-misc.md](08-misc.md) | Misc | Boot Algorithm; Boot; **Debug** (logging `Target`, `DisplayLevel`); Entry; Security; Serial |
| [09-nvram.md](09-nvram.md) | NVRAM | Mandatory / Recommended / Other Variables |
| [10-platforminfo.md](10-platforminfo.md) | PlatformInfo | DataHub; Generic; Memory; PlatformNVRAM; SMBIOS |
| [11-uefi.md](11-uefi.md) | UEFI | Drivers; Tools; OpenCanopy; OpenRuntime; ResetNvramEntry; FirmwareSettings; APFS; AppleInput; Audio; Input; Output; ProtocolOverrides; Quirks; ReservedMemory |
| [12-troubleshooting.md](12-troubleshooting.md) | Troubleshooting | Legacy Apple OS; UEFI Secure Boot; Windows support; Debugging; Tips and Tricks |

## Regenerate (when upgrading OpenCore)

1. Download `Docs/Configuration.tex` for the new tag from
   `https://raw.githubusercontent.com/acidanthera/OpenCorePkg/<tag>/Docs/Configuration.tex`.
2. `pandoc -f latex -t gfm --wrap=none Configuration.tex -o raw.md`
   (pandoc is available as the `pypandoc_binary` pip wheel).
3. Split on top-level `# ` headings outside code fences into
   `NN-<slug>.md`, prepend the source comment, update this README
   (version, SHA256, date) and the `AGENTS.md` row.

## log

- 2027-01-02 — Regenerated from 1.0.9 with pandoc 3.9; the same steps on the
  1.0.8 source reproduce the old copy byte for byte.
- 2026-12-19 — Created from OpenCorePkg 1.0.8 `Configuration.tex`
  (SHA256 above) via pandoc 3.9; 12 section files, content unedited.
