# Contract: remote build result

Workflow `.github/workflows/charge-limit.yml`, runner `macos-26-intel`, read-only repository permission. It runs on a push that touches `tools/charge-limit/**` or the workflow, or manually.

Artifact `charge-limit` holds `charge-limit.tar.gz` (tar keeps the executable bits):

| Path | Content |
|---|---|
| `BBAsusChargeLimit.kext/Contents/Info.plist` | ID `io.github.baobaoit.BBAsusChargeLimit` |
| `BBAsusChargeLimit.kext/Contents/MacOS/BBAsusChargeLimit` | x86_64 kext bundle |
| `chargelimit` | x86_64 program |
| `io.github.baobaoit.chargelimit.plist` | LaunchDaemon |
| `install.sh` | `install`, `uninstall [--force]`; needs no developer tools |
| `BUILD-INFO.txt` | Commit, Xcode version, SHA-256 of `BBAsusChargeLimit`, `chargelimit` and `rootcheck` |

A second artifact, `charge-limit-tests`, holds `charge-limit-tests.tar.gz` with `rootcheck` (x86_64), a test program that is never installed.

The build fails unless all of these pass:

- Both programs compile and link; the kext is an x86_64 kext bundle without `cxa_atexit`.
- CLI checks without the kext:

| Command | Exit |
|---|---|
| no arguments, `set`, `set 79`, `85`, `101`, `abc`, `080`, `+80` | 2 |
| `set 80` without root | 4 |
| `get`; `set 80` with root | 3 |
| `apply` with root, no saved choice | 0 |
| `apply` with root, saved choice damaged (empty, `85`, `80` plus extra text) | 1 |
| `apply` with root, saved choice `80` | 3 |

## Installed files

| Path | Owner, mode |
|---|---|
| `/Library/PrivilegedHelperTools/io.github.baobaoit.chargelimit` | root:wheel 755 |
| `/usr/local/bin/chargelimit` | link to the file above |
| `/Library/LaunchDaemons/io.github.baobaoit.chargelimit.plist` | root:wheel 644, runs the first path with `apply` |

`uninstall` sets 100 first and stops if that fails, unless `--force` is given. It then removes these files and the saved choice.
