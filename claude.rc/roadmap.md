# What was missing and what comes next

## Closed by this upgrade

- A cross-agent entrypoint. Codex reads `AGENTS.md`; Claude Code is directed to the same source of truth.
- A non-mutating plan, idempotent apply, and a doctor that detects drift.
- Versioned backups instead of a single overwrite-prone `.backup` file.
- Separate core and Summation package intent.
- A safe boundary between tracked shell behavior, local overrides, and secrets.
- Coding-friendly macOS preferences behind an explicit human gate.
- Modern Git defaults: automatic upstream setup, pruning, rerere, histogram diffs, and richer conflict context.
- `mise` as the direction for per-project runtimes, with fallback support for the current NVM and pyenv setup.

## Highest-value next moves

### 1. Finish the 1Password migration

This is the urgent one. Move API credentials and SSH keys out of startup files, rotate anything previously stored in plaintext, enable the 1Password SSH agent, and sign Git commits with the SSH key. The repository already provides the secret-reference boundary, but vault item names and access policy need a human decision.

### 2. Make `mise` the one runtime manager

Use `mise.toml` in active projects for Node, Python, Go, Terraform, and task entrypoints. Once the important repos have project configs, remove the NVM, pyenv, and tfenv compatibility paths. One runtime manager materially reduces shell startup time and “works on the old Mac” drift.

### 3. Add a keyboard-first command palette

Raycast is a strong fit for your agent-heavy workflow, but it overlaps with Rectangle and should not be installed silently. The useful layer is not another launcher by itself; it is versioned Script Commands and Quicklinks for opening Summation tenants, jumping to dashboards, starting agent sessions, and looking up the current clipboard value in internal tools.

### 4. Make Davit the everyday container cockpit

Davit is the preferred native UI for Apple's container platform and now lives conditionally in the work profile on supported Apple silicon Macs. Use it for interactive OCI containers, Dockerfile builds, Compose imports, logs, files, and registry access. Keep Docker Desktop as a compatibility fallback until Bazel, Kind, Testcontainers, and every workflow that expects the Docker socket have been audited.

### 5. Capture app-level workflows selectively

Good next candidates are assigning iTerm2's global hotkey after retiring Ghostty's conflicting shortcut, Zed tasks, Raycast exports, and a small tmux config if native control mode proves insufficient. Avoid wholesale application-state backup tools until a setting has proven worth reproducing. Browser sessions, caches, and generated agent state are mostly liabilities in git.

### 6. Add App Store receipts only where restoration matters

Homebrew Bundle can restore Mac App Store applications through `mas`. Add paid or essential apps after confirming their IDs. Do not turn the Brewfile into a census of everything ever installed.

## Intentionally not added

- Chezmoi or GNU Stow. The current number of managed files does not justify another abstraction. Reconsider when templates, host-specific variants, or a second operating system become real requirements.
- Nix. It offers stronger reproducibility, but the migration cost is disproportionate for a Mac whose application layer is already Homebrew-centric.
- Automatic credential login, SSH restoration, package removal, or Dock rearrangement. Those cross a trust or personal-preference boundary and belong in the human handoff.
