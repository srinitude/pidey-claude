# PI_VS_CLAUDE_CODE_GAPS

This repo targets the closest honest Claude Code approximation of Pi from `badlogic/pi-mono`, not fake parity.

Validated sources:
- Pi: `../pi-mono/packages/coding-agent/README.md`
- Anthropic Claude Code docs: `settings`, `permission-modes`, `permissions`, `memory`, `output-styles`, `hooks`, `tools-reference`, `sub-agents`, `cli-reference`, `features-overview`

## Matched exactly

- **Project memory file exists as `CLAUDE.md` at repo root.** Anthropic documents `./CLAUDE.md` as a project instruction file, and this repo uses the exact user-provided contents verbatim.
- **Configuration is project-local and committed.** The main behavior lives in `.claude/settings.json` plus a project output style and project hook script, matching the goal of repo-scoped configuration instead of user-global setup.
- **Shared behavior is carried by committed repo files instead of requiring user-global setup.** The main profile lives in `CLAUDE.md`, `.claude/settings.json`, the project output style, and the project hook script, which matches Pi's context-file-first extension philosophy.

## Only approximated

- **Pi's literal four-tool default (`read`, `write`, `edit`, `bash`).**
  - Closest Claude Code match: recommend launching with `--tools "Bash,Read,Edit,Write"`.
  - Repo-level fallback: a `PreToolUse` hook denies every tool except `Bash`, `Read`, `Edit`, and `Write`.
  - Why only approximate: Anthropic documents `--tools` as a CLI flag, not a committed project setting, so the exact four-tool surface cannot be persisted purely via repo config.

- **No permission popups by default.**
  - Closest Claude Code match: project `defaultMode` is `bypassPermissions`.
  - Why only approximate: Anthropic documents that `bypassPermissions` is still not a full no-popup model, because protected-path writes can still prompt.

- **No built-in subagents.**
  - Closest Claude Code match: `Agent` is denied in settings for non-bypass modes, and the project hook blocks it even in `bypassPermissions` mode.
  - Why only approximate: Claude Code still ships built-in subagent infrastructure and docs-backed entry points like `--agent`, `/agents`, and built-in agents such as `Explore`, `Plan`, and `general-purpose`.

- **No built-in plan mode.**
  - Closest Claude Code match: the Pi-like output style tells Claude not to use plan mode, and the project blocks `EnterPlanMode` / `ExitPlanMode` tool usage.
  - Why only approximate: Anthropic does not document a project setting that removes plan mode from the CLI/UI, so a user can still enter it manually.

- **No built-in todos / task workflow.**
  - Closest Claude Code match: `Task*`, `TodoWrite`, scheduled-task env, and task-oriented tool usage are blocked or disabled.
  - Why only approximate: task and todo concepts remain product features in Claude Code even when this repo blocks the related tools.

- **Pi-like minimal main-agent behavior.**
  - Closest Claude Code match: either the committed `pi-like` output style or the replacement prompt in `PI_SYSTEM_PROMPT.md`, which `pidey-claude` passes through Claude Code's documented `--system-prompt-file` flag.
  - Why only approximate: even with `--system-prompt-file`, the surrounding product is still Claude Code, not Pi.

## Cannot be matched due to Claude Code platform constraints

- **`CLAUDE.md` is not the system prompt.** Anthropic explicitly documents that `CLAUDE.md` loads as context after the built-in system prompt, so it cannot by itself make Claude Code's core behavior identical to Pi. This is why this repo includes both a committed output style and a replacement prompt file, `PI_SYSTEM_PROMPT.md`.

- **Committed project config cannot fully remove the dangerous-mode confirmation.** Anthropic documents `skipDangerousModePermissionPrompt`, but also documents that it is ignored in `.claude/settings.json`. So a repo cannot force fully silent entry into `bypassPermissions` mode.

- **`bypassPermissions` skips the permission layer.** Anthropic explicitly documents that permission rules do not apply in `bypassPermissions`. That is why this repo needs a `PreToolUse` hook for real enforcement; pure `permissions.deny` is insufficient in the closest Pi-like permission mode.

- **Protected-path prompts remain.** Anthropic documents that writes to protected paths still prompt even in `bypassPermissions`, including most of `.claude/`. Pi does not have this protected-path popup model.

- **There is no documented project setting equivalent of persistent `--tools`.** Exact four-tool startup requires a launch flag in Claude Code.

- **A static `--system-prompt-file` cannot preserve Pi's dynamic runtime suffix.** Pi appends `Current date` and `Current working directory` at runtime. `PI_SYSTEM_PROMPT.md` intentionally omits those dynamic lines, so the replacement prompt is Pi-derived rather than a byte-for-byte runtime reproduction.

- **Project config cannot prevent an operator from launching Claude Code with system-prompt override flags.** Anthropic documents `--system-prompt`, `--system-prompt-file`, `--append-system-prompt`, and `--append-system-prompt-file` as CLI flags. This repo can lock prompt-related files against in-session tampering, but it cannot stop a human from starting Claude Code with different prompt flags.

- **Official hooks cannot block `InstructionsLoaded`.** Anthropic documents `InstructionsLoaded` as observability-only with no decision control. So nested `CLAUDE.md` prevention is implemented by blocking file creation; if such files already exist on disk, the documented suppression mechanism is `claudeMdExcludes` rather than a blocking hook. Because Anthropic documents `claudeMdExcludes` as static glob patterns against absolute paths, this repo uses the documented `--settings` CLI flag in `./pidey-claude` to inject project-root-specific exclude patterns dynamically.

- **Project config cannot fully suppress user-global Claude Code extensions.** Anthropic documents `--setting-sources` for settings files, but not a single repo setting that disables all user-global `CLAUDE.md`, plugins, or other extension sources. `--bare` is not a valid solution here because Anthropic documents that it disables `CLAUDE.md`, hooks, skills, plugins, MCP, auto memory, and even drops the `Write` tool.

- **Claude Code still contains extra product surface Pi intentionally does not ship.** Subagents, plan mode, tasks/todos, web tools, MCP, output-style infrastructure, and protected-path permissions are all first-class Claude Code platform features. This repo can block or discourage them, but cannot make the product stop being Claude Code.
