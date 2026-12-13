## v1.6.0 (2026-12-13)

- Refresh release: move the TriForce node session token out of the WebSocket query URL into the Authorization header (legacy query fallback for older servers), and stop sending client-claimed user_id/tier.
- Route remote client_file_edit writes through the local approval broker; allow_writes remains a prerequisite and headless denial fails closed.
- Keep the release version consistent across Python, Debian, AUR and command-line metadata.

## v1.5.4 (2026-11-11)

- Update build dependency to setuptools >=84.2.1 after successful CI and security checks.
- Include previously merged Termux installer permission preservation and Mistral Vibe bootstrap fixes.
- Keep the release version consistent across Python, Debian, AUR and command-line metadata.

## v1.5.3 (2026-10-23)

- Require CI verification that the tier-scoped TriForce model catalog is authoritative in AICoder.
- Explicitly reject using NVIDIA Build's `Free Endpoint` label as an end-user Free entitlement.
- Verify model metadata cannot introduce extra models outside the authenticated tier's allowed IDs.
- Continue to show the already implemented verified Free badges without altering inference model identifiers.

## v1.5.2 (2026-10-23)

- Consume the tier-scoped TriForce model catalog and preserve provider capability metadata.
- Display verified Free labels without modifying the model IDs used for inference.
- Add regression tests preventing unlisted models from being injected through metadata.

## v1.5.1 (2026-10-02)

- Route `ask`, `chat`, `task`, and `review` through the shared AICoder runtime so every selected provider, including linked Mistral Vibe accounts, gets the same enabled tool catalogue, workspace policy, approval handling, and continuation loop.
- Preserve CLI-specific controls on the shared runtime: `--no-agents`, temperature/token/timeout overrides, multi-turn chat history, and read-only enforcement for non-apply tasks and reviews.

## v1.5.0 (2026-09-29)

- Add local **Nova Voice** for the Linux desktop: offline Vosk wake-word/speech recognition, command routing through the normal AICoder pipeline, local Speech Dispatcher TTS, and mic pause/resume around playback to prevent self-triggering.
- Add a `voice` install extra and include the Vosk runtime in the Linux standalone release while keeping language models external/local.
- Harden account-provider reconnects around the official CLIs: update to the current stable client before explicit connect/repair, re-resolve the effective executable, report broken/shadow installations, and keep provider updates out of normal chat requests.
- Fix Claude Pro/Max account recovery on Linux by using the interactive Claude `/login` flow, single-flight connect workers, preserved actionable errors, and a real server-side auth probe before AICoder marks Claude connected.
- Distinguish provider authentication, quota/rate-limit and timeout failures in the GUI instead of collapsing them into generic runtime errors.
- Add redacted automatic/manual bug reporting with an offline retry queue and a desktop tray action.
- Mirror verified feature experiences into synchronized Project Memory so accepted revisions can be mirrored by TriForce into Claude-Mem, fail-open and fingerprint-deduplicated.
- Keep progressive capability expansion live after Project Memory/session-hook context injection by separating dynamic prompt extras from the regenerable tool-system prompt.
- Skip unauthenticated DELETE teardown for public streamable-HTTP MCP sessions while retaining cleanup for authenticated sessions.
- Keep Shared Notify account-model discovery off the GUI thread so provider CLI health checks cannot freeze tab construction or startup.

## v1.4.3 (2026-09-27)

- Classify AppArmor status diagnostics (`aa-status` / `apparmor_status`) as read-only `binary_exec` operations so log-analysis checks no longer request write approval or create huge fallback workspace backups.
- Resolve binary names against standard system administration paths such as `/usr/sbin` and `/sbin` when GUI/headless PATH omits them; `aa-status` now resolves without the model retrying an absolute path.
- Deduplicate AppArmor audit denials semantically by profile, operation, target and command while ignoring audit serial/PID noise, and apply the configured cooldown to automatic GUI log-analysis events as well as notifications.
- Bound command-runner fallback workspace backups by the tool timeout and fail closed: if a required backup exceeds its budget, the incomplete snapshot is removed and the mutating tool is not executed.
- Reproduce the original incident end to end: the read-only `aa-status` toolcall now reaches `execute` directly in milliseconds with no approval/backup phase, while five raw AppArmor denials collapse to three meaningful analyses with occurrence counts.

## v1.4.2 (2026-09-27)

- Fix frozen standalone builds launching native system tools such as `journalctl` with PyInstaller's private `_MEI` library path; external system subprocesses now restore the host loader environment so systemd/OpenSSL ABI versions cannot be shadowed by bundled libraries.
- Apply the sanitized subprocess environment to the system-log monitor and Local OS command provider, with regression coverage for `LD_LIBRARY_PATH` / `LD_LIBRARY_PATH_ORIG` handling.
- Ensure the GitHub Actions Windows onefile build explicitly bundles `aicoder/gui/design_tokens.json`, matching the Linux/macOS and Windows spec-file hotfix from 1.4.1.
- Verify the frozen Linux binary end to end: GUI reaches the Qt event loop and `aicoder systemlog analyze` successfully executes host `journalctl` without the previous `libcrypto.so.3` / `OPENSSL_3.4.0` error.

## v1.4.1 (2026-09-27)

- Fix standalone GUI startup on Linux and Windows by bundling `aicoder/gui/design_tokens.json` into the PyInstaller application image.
- Add packaging regression coverage for the shared GUI design-token asset in both release specs.
- Verify the Linux onefile binary contains the token file and that `aicoder gui` reaches the Qt event loop in an offscreen smoke test.
- Mirror verified single-agent feature experiences from local `evidence.db` into synchronized Project Memory after successful mutation + verification; accepted revisions are then mirrored by TriForce into Claude-Mem. Sync remains fail-open and deduplicated by an experience fingerprint.

## v1.4.0 (2026-09-27)

- Fix Team Runtime coding candidates getting trapped in read-only inspection loops before they could mutate the workspace; implementation nudges now happen before semantic-stall pauses.
- Keep write/repair capabilities available through candidate recovery and progressively disclose large tool catalogues without starving coding tools.
- Serialize parallel Team workers per provider while preserving cross-provider concurrency, preventing avoidable rate-limit collisions during research, brainstorm and coding stages.
- Treat project-level `AGENTS.md` as greenfield metadata correctly so fresh repositories do not inherit the wrong project assumptions.
- Persist Teamrun lifecycle checkpoints automatically into Project Memory and sync accepted revisions through TriForce into Claude-Mem history, fail-open so memory outages never abort the run.
- Verify the full Candidate -> Test -> Merge -> Atomic Write path end to end with provider-aware role placement and deterministic final verification.

## v1.3.0 (2026-09-26)

- Add local-first synchronized Project Memory backed by the existing evidence database, with offline dirty state, cursor sync, conflict preservation and tombstones.
- Add project-memory agent tools and bounded pre-coding memory context while keeping current code/runtime evidence authoritative.
- Sync accepted Project Memory revisions through TriForce and mirror history to Claude-Mem without making Claude-Mem the current-state authority.
- Preserve existing feature-experience memory and reject secret-like Project Memory content before sync.

## v1.2.9 (2026-09-16)

- Align Claude account authentication with the official CLI and keep reauthentication reachable after revoked OAuth sessions.
- Harden provider account login-state detection and surface real authentication failures instead of stale signed-in state.
- Add native cross-platform package CI and keep transient workspace-backup artifacts out of source control.

## v1.2.8 (2026-09-14)

- Consolidate task-oriented MCP tool discovery with canonical `aihelper_*` capability names and compatibility aliases.
- Add task-grouped GUI tool selection, richer usage tooltips and paired-device safety metadata.
- Harden executor reflection and portable-device mutation classification for remote Helper operations.

## v1.2.7 (2026-09-14)

- Merge offline AILinux/zombie-pc runtime work; harden portable capability execution and Loom integration.

## v1.2.6 (2026-09-11)

- Align MCP executor regression coverage with the shared MCP service routing layer used by local and Notify-shared servers.

## v1.2.5 (2026-09-11)

- Shared Notify/MCP sharing, main-chat integration, Future Lab, browser authentication and local Hugging Face hosting consolidated for the current stack release.
- Hardened provider execution and release packaging.

## v1.2.4 (2026-09-10)

- Add official account-backed model routing for ChatGPT/Codex, Claude, Mistral Vibe, and Google Antigravity with provider-aware login/status handling and fail-fast Team preflight checks.
- Add unified MCP server management across GUI and terminal flows, hardened MCP credentials/OAuth handling, and restore direct authenticated MCP calls when the backend exposes the canonical tool catalog dynamically.
- Add AI-assisted system-log monitoring and diagnostics integration.
- Harden Team Runtime task contracts, staged handoffs, candidate recovery, immutable-test handling, deterministic verification, transactional workspace persistence, cancellation cleanup, and final verification.
- Preserve virtual-environment interpreter semantics during deterministic test execution so project/AICoder pytest dependencies are not lost through resolved interpreter symlinks.
- Surface real ChatGPT/Codex provider failures such as account/workspace usage limits instead of collapsing them into a generic failed-turn error.

- Restore hardened Team coding/recovery behavior: native OpenRouter tools for workers, durable candidate handoffs, fresh regression-test gates, non-Git candidate diffs, verified-only merge inputs, richer worker diagnostics, advisor/research recovery, coordinator review, and resilient brainstorm/test-planner fallbacks.
- Let Team Runtime create/select a concrete child project automatically when only `projects_root` is active; prefer a task-specified path and otherwise generate a safe project root.
- Make Team merge pauses diagnosable and autonomously resumable in the same integration workspace; preserve the real pause/failure reason instead of collapsing it to `merge failed`.
- Fix active project selection so GUI workspace changes take effect without restart; distinguish `projects_root` (default `~/workspace`) from the concrete `workspace_root`.
- Prevent Team Runtime from treating the projects container as a project and make fallback verification safe for fresh non-Git projects.

- Prevent transactional RAM commits from following a replaced directory symlink
  outside the source workspace; reject newly persisted external symlinks.
- Add durable atomic file installation, post-commit fingerprint verification and
  complete cleanup after rollback, including cancellation during commit.
- Add agent/team run IDs, deterministic terminal events, post-cleanup team
  completion reporting and a machine-readable final change manifest.
- Prefer an explicitly selected workspace's `AGENTS.md` over unrelated ancestor
  repository instructions.

## v1.2.3 (2026-09-04)

- Fix Debian/Ubuntu upgrades where a stale `~/.local/bin/aicoder` pip launcher shadows the packaged `/usr/bin/aicoder`; the package now backs up and removes only a known broken legacy launcher.
- Include package metadata in PyInstaller builds so standalone Linux/Windows binaries report the real release version instead of `0+unknown`.
- Fix checked-in AUR `.SRCINFO` release source metadata.
- Add release verification for packaged version reporting.

## v1.2.2 (2026-09-04)

- Complete BYOK routing across `ask`, `chat`, `task`/`review`, agent, GUI and team runtimes.
- Add native Anthropic Messages API transport for securely stored Anthropic keys.
- Add CLI OS-keyring management with `aicoder credentials set|delete <provider>`.
- Keep provider secrets out of state, history and logs; preserve TriForce fallback when no direct key is configured.

## v1.2.1 (2026-09-04)

- Fix missing typing import detected by release CI.
- Restore audit redaction import in team debug logging to prevent a runtime NameError while sanitizing string diagnostics.
- Add regression coverage for inline secret redaction.

## v1.2.0 (2026-09-04)

- Add transactional RAM workspace backend and staged multi-agent team runtime.
- Add team orchestration, blind merge handoffs, candidate recovery, and fresh-test evidence gates.
- Add runtime performance telemetry and stronger diagnostics for long-running agent workflows.
- Harden merger behavior, model/tool compatibility, unlimited scheduling, cleanup, and auto-resume handling.
- Add secure per-provider API credential storage and direct-provider transport groundwork.
- Expand regression coverage for team runtime, workspace isolation, provider credentials, performance, and recovery.

## v1.0.1 (2026-08-24)

### Release infrastructure
- Fix GitHub Actions release metadata validation and version synchronization.

## v1.0.0 (2026-08-23)

### Features
- ✅ Terminal Coding Agent für AILinux/TriForce
- ✅ Multi-Modell-Support (600+ LLMs über 9 Provider)
- ✅ PyQt6 GUI mit System-Tray-Integration
- ✅ Autonomer Agent mit MCP-Tool-Loop
- ✅ Workspace-Snapshot & lokale Dateiverwaltung
- ✅ Swarm-Modus (auto/review/on/off)
- ✅ Cross-platform: Linux, Windows, macOS, Android/Termux

### Platforms & Binaries
- 🐧 Linux Binary (PyInstaller) + .deb Package
- 🪟 Windows .exe + NSIS Installer
- 🏗️ Arch/AUR PKGBUILD
- 🤖 Android/Termux Bundle + Installer Script

### Installation
- **Linux:** `sudo dpkg -i aicoder_1.0.0_amd64.deb` or binary download
- **Windows:** NSIS Installer or standalone exe
- **Arch/AUR:** `yay -S aicoder`
- **Termux:** Dedicated installer script

### Build Pipeline
- Unified CI/CD: Linux, Windows, Android in single workflow
- Version consistency across all components (pyproject.toml, control, PKGBUILD, NSIS)
- Automated SHA256 checksums
- GitHub Release automation

### Stability & Security
- Tool Policy enforcement (coding-only MCP allowlist)
- Audit logging for sensitive operations
- Privilege Broker for elevated tasks
- No breaking changes from 0.9.x

## v0.9.8b1 — Directory Tool Beta (2026-08-20)

- Add a typed `directory_create` local capability for creating project directories and missing parents.
- Make `file_edit` explicitly file-only so agents no longer misuse it for folder creation.
- Apply workspace-boundary approval and mutation classification to directory creation.
- Preserve dynamic "all tools" selection in the GUI so newly added safe capabilities become available automatically.
- Unify package metadata at `0.9.8b1` and make the GitHub release workflow prerelease-aware.

## v0.9.6 — Unified Tool Policy and MCP Hardening (2026-08-13)

- Expose only the canonical MCP `search` tool; remove the obsolete DuckDuckGo
  local search and the synthetic `web_search` alias from model-facing tools.
- Enforce one coding-only tool policy across CLI agent, GUI, direct MCP calls,
  and the low-level MCP client; forbidden admin/ops/shell scopes fail closed.
- Replace model-facing local shell commands with typed, workspace-confined file,
  tree, search, edit, and read-only Git capabilities.
- Normalize JSON-RPC errors, MCP `isError`, multi-block content and
  `structuredContent`; disable transport retries for tool calls and prevent
  mutation retries after ambiguous timeouts.
- Mark tool output as untrusted model input, redact nested audit secrets, use
  private atomic config writes, and protect SQLite chat-history permissions.
- Make fallback reporting deterministic and align `on`/`review` swarm behavior
  with the documented operator/advisor hierarchy.
- Add end-to-end regression coverage for policy bypasses, typed local tools,
  MCP protocol variants, retry safety, fallback, swarm, and redaction.
- Keep client and TriForce on one tested, restrictive `ai-coder` MCP contract;
  alias normalization, Swarm calls, and login role fields now match end to end.
- Migrate the obsolete persisted 40-tool snapshot to the current dynamic
  coding-only catalog so newly supported safe tools are visible after upgrade.

## v0.9.5 — Agent Reliability + Long Task Timeout (2026-08-08)

- Harden tool-call parsing for provider responses that omit only trailing JSON object braces inside a complete `<tool_call>` envelope.
- Keep genuinely truncated tool calls non-executable instead of guessing missing content.
- Guide large `file_edit` writes into smaller sequential chunks to avoid oversized heredoc generations.
- Enforce primary/fallback separation and improve fallback/tool compatibility behavior.
- Raise the default AICoder model request timeout to 300 seconds for long coding and agent tasks.
- Expand the GUI timeout control to 300 seconds and keep release metadata aligned across Debian, AUR, and the Windows installer.

## v0.9.2 — Primary Routing + MCP Code Handler Fix (2026-08-08)

- AI Coder keeps the selected primary model for quick chat; fallback is only used after failure or explicit loop recovery.
- Updated routing regression tests for CLI and GUI semantics.
- TriForce MCP V4 code handlers now use the maintained `mcp_service` implementations instead of stale `tristar_mcp` imports.
- NVIDIA free-model routing remains server-side via the unified provider router.

## v0.9.1 — GUI Approval Broker + Tool Loading Hardening (2026-07-16)

- Preserve complete structured MCP arguments and mutation/destruction metadata through the GUI approval signal.
- Display redacted tool arguments in approval dialogs and default state-changing operations to deny.
- Harden provider tool-call normalization, account-scoped tool caching, and on-demand tool loading behavior.
- Add regression coverage for GUI approval metadata, secret redaction, provider compatibility, and tool selection.

## v0.9.0 — Reliable Agent Runtime + Privilege Broker (2026-07-15)

### Agent Runtime
- Persistent REPL conversation context across follow-up prompts.
- Progress-aware long-running agent loop with checkpoints, stagnation detection,
  automatic fallback switching, and no fixed 30-step interruption.
- Provider-compatible native and text tool-call normalization.
- Correct local `~` path expansion without weakening `shell=False` execution.

### Security and UX
- Explicit local approval broker for writes, deletion, protected paths, and sudo.
- Password handling remains entirely inside the operating system's sudo/Polkit flow.
- Prompt-Toolkit REPL with multiline input, history, safe repaint, and `/new`.
- Improved PyQt6 GUI tool selection, model controls, and agent status feedback.
