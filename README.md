# session-kit-statusline

A [Claude Code](https://docs.anthropic.com/en/docs/claude-code) statusline extension that surfaces session lifecycle pressure as glanceable cues. Designed as a sidecar to [session-kit](https://github.com/jstoobz/session-kit) — works standalone, surfaces richer context when session-kit is present.

## Status

**Pre-V0.** The cue logic is currently being proven in personal dotfiles (`~/.dotfiles/claude/statusline-command.sh`) before promotion into this repo. This README documents the intended shape; code lands once the pattern earns its keep over a two-week evaluation window.

See [`jstoobz/kb` ADR-0007](https://github.com/jstoobz/kb/blob/main/adr/0007-sidecar-repos-for-harness-extensions.md) for the architectural reasoning behind shipping this as a sidecar rather than folding it into session-kit.

## Why

Claude Code's auto-compact behavior fires at a configurable context threshold (default and personal setting: 70%). Crossing that threshold unnoticed can clip mid-thought work or lose nuance that a deliberate `/relay` or `/persist` would have preserved. A statusline cue at the right thresholds turns a silent system action into a visible operator decision point.

The cue is deterministic, threshold-driven, and computed locally from the JSON Claude Code already pipes to statusline scripts. No transcript parsing, no per-session state files, no LLM-selected emojis.

## Planned cue mapping

| Range (% of context window) | Cue | Meaning |
|-----------------------------|-----|---------|
| < 55%                       | —   | Silence. Don't train the eye to ignore the bar. |
| 55–64%                      | 🗜  | Save-ready. Good window to `/persist` or `/relay`. |
| 65–69%                      | 🤲  | Relay-ready / auto-compact imminent. |
| 70–84%                      | 🔥  | Auto-compact firing zone. |
| ≥ 95%                       | 💀  | Bail to a fresh session. |

Thresholds resolved from configuration (env var, then settings.json, then default) in a later phase. V0 hardcodes around the user's 70% auto-compact setting.

## Planned layout

```
session-kit-statusline/
├── README.md
├── bin/
│   └── session-kit-statusline    # entrypoint (wired into Claude Code settings)
├── lib/
│   ├── cues.sh                   # cue_for_pct + threshold resolution
│   └── session-kit-bridge.sh     # OPTIONAL: reads $SESSION_KIT_ROOT manifest if present
├── examples/
│   ├── settings.json             # copy-paste statusline command wiring
│   └── with-session-kit.sh       # shows opt-in integration
├── Makefile                      # fmt / lint / check
└── link.sh                       # symlinks bin/ into ~/.local/bin
```

## Composition with session-kit

When `SESSION_KIT_ROOT` is set in the environment, the statusline surfaces additional segments derived from session-kit's manifest:

- Active session label
- Time since last artifact write
- Project name from the manifest entry

When `SESSION_KIT_ROOT` is unset, those segments are silently omitted. The statusline reverts to model + ctx% + cue + git, all of which work without session-kit.

The bridge reads session-kit's documented surfaces only (manifest schema, well-known file paths). It never imports session-kit code or writes to its state. Per ADR-0007: cooperative tools, not coupled tools.

## Configuration

| Variable | Default | Purpose |
|----------|---------|---------|
| `SESSION_KIT_STATUSLINE_THRESHOLD` | `70` | Auto-compact threshold; cue bands derive from this |
| `SESSION_KIT_ROOT` | unset | If set, enables session-kit bridge segments |

## Development

Formatters and linters are wired via `make`:

```bash
make tools      # verify shfmt + shellcheck installed
make fmt        # format in place
make fmt-check  # check formatting without modifying
make lint       # run shellcheck
make check      # fmt-check + lint (pre-commit gate)
```

Install required tools on macOS:

```bash
brew install shfmt shellcheck
```

## See also

- [session-kit](https://github.com/jstoobz/session-kit) — the primary tool this is a sidecar to
- [kb/ADR-0007](https://github.com/jstoobz/kb/blob/main/adr/0007-sidecar-repos-for-harness-extensions.md) — sidecar repos for Claude Code harness extensions
- [Claude Code statusline docs](https://code.claude.com/docs/en/statusline) — upstream contract this script consumes

## License

TBD.
