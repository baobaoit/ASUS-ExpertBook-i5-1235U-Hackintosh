# Contract: `chargelimit` command

This is the stable interface for the later app. Results go to stdout, errors to stderr.

| Command | Root | Effect |
|---|---|---|
| `chargelimit get [--json]` | optional | Shows the limit. With root it reads the controller, otherwise it shows the kext's last reading |
| `chargelimit set <80\|100>` | required | Sets, verifies, then saves |
| `chargelimit apply` | required | Sends the saved choice; used by the LaunchDaemon. Waits up to 30 s for the kext |

`<80|100>` must be exactly the text `80` or `100`.

## Exit codes

| Code | Meaning |
|---|---|
| 0 | Success. Also `apply` with no saved choice |
| 1 | Operation failed: controller error, value not kept, save failed, no reading available, or damaged saved choice |
| 2 | Wrong usage or value |
| 3 | Kext not running |
| 4 | Administrator rights missing |

Checks run in this order: usage and value (2), root (4), saved choice (0 or 1, `apply` only), kext (3), operation (0 or 1).

## Output of `get`

JSON, one line:

```json
{"limit":80,"raw":"50805050","fresh":true}
```

- `limit`: `80`, `100`, or `null` when unknown.
- `raw`: 8 lowercase hex digits ([layout](../data-model.md)). For diagnosis only.
- `fresh`: `false` means last known.

An unknown setting is a successful read (exit 0). On any error stdout is empty.

Text: `limit: 80%`, `limit: 100%` or `limit: unknown`, followed by ` (last known; use sudo to re-read)` when not fresh, then a line `EC: <raw>`.
