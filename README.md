# Pi-like Claude Code setup

This repo configures Claude Code to imitate Pi from `badlogic/pi-mono` as closely as Anthropic's documented features allow.

It does **not** claim exact parity.

## Recommended launch

```bash
./pidey-claude --setting-sources project --dangerously-skip-permissions --tools "Bash,Read,Edit,Write"
```

Why this is the closest Pi-style launch:
- `./pidey-claude` injects a dynamic `claudeMdExcludes` setting so nested `CLAUDE.md` files are excluded based on the actual project root, not a hardcoded repo name.
- `--setting-sources project` keeps the session centered on the repo's committed settings.
- `--dangerously-skip-permissions` targets Pi's default no-popup posture as closely as Claude Code allows.
- `--tools "Bash,Read,Edit,Write"` gives the session Pi's literal four-tool working surface.

## Prompt behavior

`./pidey-claude` now always launches Claude Code with:

```bash
--system-prompt-file ./PI_SYSTEM_PROMPT.md
```

So the wrapper uses the Pi-derived replacement system prompt by default.

## What the committed repo config already does

If you run plain `claude`, the repo still applies these Pi-like defaults:
- project `CLAUDE.md` loaded from the repo root
- `bypassPermissions` as the project default permission mode
- Pi-like output style for the main agent
- auto memory disabled
- background tasks disabled
- scheduled tasks disabled
- non-Pi tools blocked by a `PreToolUse` hook

## Important caveat

Anthropic documents that `skipDangerousModePermissionPrompt` is ignored in committed `.claude/settings.json`, so Claude Code may still show a dangerous-mode confirmation before entering `bypassPermissions`.

## Files

- `CLAUDE.md` — exact project memory from the prompt
- `PI_SYSTEM_PROMPT.md` — Pi-derived replacement system prompt used by `pidey-claude`
- `pidey-claude` — wrapper that injects dynamic `claudeMdExcludes` and uses `--system-prompt-file ./PI_SYSTEM_PROMPT.md`
- `claude` — symlink alias to `pidey-claude`
- `.claude/settings.json` — committed Claude Code behavior
- `.claude/output-styles/pi-like.md` — Pi-like main-agent system-prompt shaping when not using `--system-prompt-file`
- `.claude/hooks/enforce-pi-tools.sh` — hard block for non-Pi tools, including in `bypassPermissions`
- `PI_VS_CLAUDE_CODE_GAPS.md` — exact matches, approximations, and irreducible mismatches

## Known differences from Pi

- protected-path writes can still prompt
- literal four-tool startup requires a CLI flag, not just repo config
- `PI_SYSTEM_PROMPT.md` omits Pi's dynamic date/cwd suffix because this repo uses a static replacement prompt file
- Claude Code still ships subagents, plan mode, todos/tasks, and other product features even though this repo blocks or discourages them
- full details are in `PI_VS_CLAUDE_CODE_GAPS.md`
