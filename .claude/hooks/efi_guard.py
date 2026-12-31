#!/usr/bin/env python3
"""Claude Code PreToolUse hook: keep Claude from writing to any EFI partition on macOS.

Covers the internal SSD and USB sticks. The macOS FAT driver corrupted the internal
one (knowledge/opencore-efi.md); the USB is banned too (user, 2026-12-31).
Exit 0 = allow, exit 2 = block (stderr goes to Claude). Does nothing off macOS.
A guard against likely mistakes, not a sandbox.
"""
import json
import plistlib
import re
import subprocess
import sys

DEFAULT_ID = "disk0s1"
VOLUME_NAMES = {"system", "opencore"}  # internal, USB: guarded whatever the partition type
DEFAULT_MOUNTS = {"/Volumes/SYSTEM", "/Volumes/OPENCORE", "/Volumes/EFI"}
MOUNT_VERBS = {"mount", "mountdisk"}
SAFE_VERBS = {"list", "info", "information", "unmount", "umount", "unmountdisk",
              "verifyvolume", "verifydisk", "activity", "listfilesystems", "eject"}
READERS = {"ls", "cat", "diff", "cmp", "shasum", "md5", "grep", "stat", "head",
           "tail", "wc", "file", "du", "df", "test", "[", "ocvalidate", "umount"}
COPIERS = {"cp", "rsync", "ditto"}
PREFIXES = {"sudo", "command", "time", "then", "do", "else", "if", "!"}


def _plist(*args):
    out = subprocess.run(["diskutil", *args], capture_output=True, timeout=10, check=True)
    return plistlib.loads(out.stdout)


def efi_partitions():
    """(names, mount points, whole disks) of every EFI partition, internal and USB."""
    names, mounts, disks = {DEFAULT_ID} | VOLUME_NAMES, set(DEFAULT_MOUNTS), {"disk0"}
    try:
        found = [(d["DeviceIdentifier"], p["DeviceIdentifier"])
                 for d in _plist("list", "-plist", "physical")["AllDisksAndPartitions"]
                 for p in d.get("Partitions", [])
                 if p.get("Content") == "EFI" or p.get("VolumeName", "").lower() in VOLUME_NAMES]
        if found:  # disk numbers shift when booted from USB
            names, disks = set(VOLUME_NAMES), set()
        for disk, part in found:
            info = _plist("info", "-plist", part)
            disks.add(disk.lower())
            names.add(part.lower())
            for key in ("VolumeName", "VolumeUUID", "DiskUUID"):
                if info.get(key):
                    names.add(info[key].lower())
            if info.get("MountPoint"):
                mounts.add(info["MountPoint"])
    except Exception:
        pass  # keep the defaults
    return names, mounts, disks


def check(command, names, mounts, disks):
    """Return why the command is blocked, or None."""
    text = re.sub(r"[\"'\\]", " ", command.replace("\\\n", " ").replace("\\ ", " "))
    if re.search(r"\bmountefi\b", text, re.I):
        return "MountEFI mounts the EFI as writable"
    for segment in re.split(r"&&|\|\||[;|\n()`]", text):
        words = segment.split()
        while words and (words[0] in PREFIXES or re.match(r"\w+=", words[0])):
            words.pop(0)
        if not words:
            continue
        low = [w.lower() for w in words]
        targets = {re.sub(r"^(of=)?(/dev/)?r?(?=disk\d)", "", w) for w in low}
        targets |= {w[len("/volumes/"):].rstrip("/") for w in low if w.startswith("/volumes/")}
        hit_part, hit_disk = targets & names, targets & disks
        unknown = any("$" in w for w in words)

        base = [w.rsplit("/", 1)[-1] for w in low]
        if "diskutil" in base:
            args = [w for w in low[base.index("diskutil") + 1:] if w != "quiet"]
            verb = args[0] if args else "list"
            if verb in MOUNT_VERBS:
                if (hit_part or hit_disk or unknown) and "readonly" not in args:
                    return "this mounts an EFI partition as writable (or the target is a variable)"
            elif verb not in SAFE_VERBS and (hit_part or hit_disk or unknown):
                return f"diskutil {verb} can change an EFI partition or its disk"
            continue
        if any(re.fullmatch(r"mount(_msdos)?", b) for b in base) and hit_part:
            if not re.search(r"\s-o\s*\S*\b(rdonly|ro)\b|\s-r\b", segment):
                return "this mounts an EFI partition as writable"
            continue
        if any(b.startswith("newfs") for b in base) and (hit_part or hit_disk):
            return "this formats an EFI partition or its disk"
        if any(b.startswith("fsck") for b in base) and hit_part and "-n" not in low:
            return "fsck without -n can change an EFI partition"
        if any(re.match(r"of=/dev/r?disk", w) for w in low):
            out = next(w for w in low if w.startswith("of="))
            if re.sub(r"^of=/dev/r?", "", out) in names | disks:
                return "dd writes to an EFI partition or its disk"

        inside = [m for m in mounts
                  if re.search(re.escape(m) + r"(?=/|\s|$)", segment, re.I)]
        for mount in inside:
            pattern = re.escape(mount) + r"(?=/|\s|$)"
            if re.search(r">\s*" + pattern, segment, re.I):
                return f"this writes into {mount}"
            if base[0] in READERS or (base[0] == "plutil" and {"-p", "-lint"} & set(low)):
                continue
            if base[0] == "find" and not {"-delete", "-exec", "-execdir", "-ok"} & set(low):
                continue
            if base[0] in COPIERS and not re.match(pattern, words[-1], re.I) \
                    and "--remove-source-files" not in low:
                continue
            return f"{words[0]} may write to {mount}"
    return None


def main():
    if sys.platform != "darwin":
        return 0
    data = json.load(sys.stdin)
    tool_input = data.get("tool_input", {})
    names, mounts, disks = efi_partitions()
    path = tool_input.get("file_path") or tool_input.get("notebook_path")
    if path:
        inside = any((path.lower() + "/").startswith(m.lower() + "/") for m in mounts)
        reason = "this edits a file on an EFI partition" if inside else None
    else:
        reason = check(tool_input.get("command", ""), names, mounts, disks)
    if reason:
        print(f"Blocked by efi_guard: {reason}. Never write to an EFI partition "
              "(internal SSD or USB) from macOS: the user copies, or use Windows. To look inside: "
              "sudo diskutil mount readOnly <literal disk id>.", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as error:
        print(f"efi_guard failed, blocking to be safe: {error}", file=sys.stderr)
        sys.exit(2)
