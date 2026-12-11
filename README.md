# Plugin for ZSH who display system load

Plugin creates a global variable `pr_load` with the 1-minute load average that can be displayed in prompts.

On Linux the load is read from `$PR_LOAD_FILE` (default `/proc/loadavg`) with zsh only, no fork.
On macOS it falls back to `sysctl -n vm.loadavg`, called at most every `PR_LOAD_INTERVAL` seconds.
The number of CPUs is read once at load (`/proc/cpuinfo` or `sysctl -n hw.ncpu`).

The segment is shown when the load is at or above `PR_LOAD_MIN`. The default `0` shows it always.
It is yellow when the load is at or above the number of CPUs.

### Example

```sh
RPROMPT='$pr_load ...'
```

## Settings

Set these before the prompt is drawn; they are read on every prompt.

| Variable | Default | Description |
|---|---|---|
| `PR_LOAD_FILE` | `/proc/loadavg` | File with the load average |
| `PR_LOAD_INTERVAL` | `30` | Seconds between `sysctl` calls on macOS |
| `PR_LOAD_MIN` | `0` | Minimum load to show, a number such as `0.5`; `0` shows it always |
| `PR_LOAD_SYMBOL` | `⇡` | Symbol before the load (U+21E1, not a Nerd Font glyph) |

## Installation

```sh
zpm load zpm-zsh/pr-load
```

Depends on [zpm-zsh/colors](https://github.com/zpm-zsh/colors); zpm loads it for you.
