# do-my-mac operating manual

This repository is the desired state for RC's Macs. Its purpose is to let RC clone one repository, point a capable coding agent at it, say “set up this Mac,” and receive a reproducible workstation with visible checkpoints and a human handoff for credentials and personal choices.

This file is the complete agent contract. `CLAUDE.md` directs Claude Code here so Codex, Claude Code, and other repository-aware agents follow the same workflow.

## Outcome

A successful full setup provides:

- A durable core package and application baseline through Homebrew.
- A Summation work profile for cloud, Bazel, Kubernetes, databases, collaboration, and container workflows.
- Exact symlinks from home-directory configuration to this repository.
- Project runtime management through `mise` rather than machine-global language pins.
- iTerm2 as the preferred daily terminal with a tracked profile and explicit global-preference gate.
- Ghostty as the lightweight fallback and safe terminal for iTerm2 preference changes.
- Davit as the preferred native UI for everyday Apple containers.
- Docker Desktop as a compatibility fallback for Docker socket and API consumers.
- 1Password as the owner of secrets and SSH keys.
- A doctor that detects package, link, authentication, and likely secret drift.
- Protected timestamped backups for replaced configuration.
- An offline guided onboarding module with saved local progress.
- Optional coding-friendly macOS preferences behind an explicit human gate.

## Architecture

```text
                       ┌──────────────────┐
                       │     an agent     │
                       └────────┬─────────┘
                                │ plan → apply → doctor → learn
                       ┌────────▼─────────┐
                       │    setup.sh      │
                       └───┬────┬────┬────┘
                           │    │    │
              ┌────────────┘    │    └──────────────┐
              ▼                 ▼                   ▼
       Homebrew state      repo symlinks       human gates
       core + work         tracked config      auth + choices
                                │
                                ▼
                     local extension files
                       never committed
```

Ownership is intentionally narrow:

| Concern | Owner | Contract |
| --- | --- | --- |
| Durable tools and applications | Homebrew | Install missing state; never clean up automatically |
| Project runtimes and tasks | Mise in each project | Pin versions beside project code |
| Shell, Git, terminal, and editor behavior | This repository | Track config and expose drift through exact links |
| Non-secret machine variations | Local extension files | Keep them untracked |
| Secrets and SSH keys | 1Password | Inject temporarily with explicit authorization |
| Account sign-ins and device trust | RC | Keep these as human checkpoints |
| Keyboard, Finder, Dock, and screenshot preferences | `macos/defaults.sh` | Apply only after explicit approval |

## First-time setup workflow

When RC says “set up this Mac”:

1. Read this file completely.
2. Run `./setup.sh plan all` and inspect the existing machine for conflicts.
3. If an unmanaged destination will be replaced, inspect it without printing secret values. Explain that it will be moved into `~/.dotfiles-backups/`.
4. Ask only when a conflict looks intentional, contains configuration that should be merged, or requires a new preference decision.
5. Run `./setup.sh apply all`.
6. Run `./setup.sh doctor all` and resolve safe failures.
7. Run `./setup.sh iterm plan`. Quit iTerm2 and apply the preferences from Ghostty only after RC agrees, then run `./setup.sh iterm check`.
8. Run `./setup.sh learn` to open and complete the guided onboarding.
9. Present the remaining human checkpoints from this file.
10. Offer the macOS preference plan separately with `./macos/defaults.sh plan`. Apply it only after RC agrees.

If Xcode Command Line Tools are absent, setup opens Apple's installer and exits. Wait for RC to finish the system dialog, then rerun apply.

## Command surface

The default command is `plan`. The default profile is `all`.

| Command | Mutation | Purpose |
| --- | --- | --- |
| `./setup.sh plan core` | None | Preview the personal baseline |
| `./setup.sh plan work` | None | Preview core plus work tooling |
| `./setup.sh plan all` | None | Preview the complete workstation |
| `./setup.sh apply core` | Yes | Install and link the personal baseline |
| `./setup.sh apply work` | Yes | Install and link core plus work tooling |
| `./setup.sh apply all` | Yes | Apply the complete workstation; currently equivalent to work |
| `./setup.sh doctor core` | None beyond normal authentication checks | Verify the personal baseline |
| `./setup.sh doctor work` | None beyond normal authentication checks | Verify core plus work tooling, including Davit when supported |
| `./setup.sh doctor all` | None beyond normal authentication checks | Verify the complete workstation |
| `./setup.sh iterm plan` | None | Preview global iTerm2 preferences |
| `./setup.sh iterm apply` | Yes | Make the tracked profile the default and apply curated global preferences while iTerm2 is closed |
| `./setup.sh iterm check` | None | Verify the dynamic profile and global iTerm2 preferences |
| `./macos/defaults.sh plan` | None | Preview coding-friendly Mac preferences |
| `./macos/defaults.sh doctor` | None | Compare current preferences to the optional desired values |
| `./setup.sh macos` | Yes | Apply the optional Mac preferences |
| `./setup.sh learn` | Opens a local file | Launch the offline onboarding module |

### Plan contract

Plan prints the selected Brewfiles, every managed link, the backup destination, the iTerm2 and macOS preference commands, and the onboarding command. It must remain read-only.

### Apply contract

Apply performs these operations in order:

1. Verify macOS.
2. Verify or initiate Xcode Command Line Tools.
3. Load or install Homebrew for Apple silicon or Intel.
4. Install missing entries from the selected Brewfiles without automatically upgrading or removing existing packages.
5. Install Oh My Zsh without replacing the tracked Zsh configuration.
6. Move unmanaged destination files into a timestamped backup under `~/.dotfiles-backups/` and remove group and other access from the backup.
7. Create exact absolute symlinks to this repository.

Apply is safe to rerun. Correct packages and links are skipped.

### Doctor contract

Doctor reports pass, warning, or failure for:

- macOS and Xcode Command Line Tools.
- Homebrew and every selected Brewfile.
- Every managed symlink.
- 1Password, iTerm2, Ghostty, Zed, and Davit on supported work-profile hosts.
- The `op`, `gh`, and `mise` commands.
- GitHub CLI authentication.
- Likely plaintext credential assignments in shell startup, local extension, and secret-reference files without printing values.
- Gitleaks scans of repository history and current files when Gitleaks is available.

Doctor exits nonzero while failures remain. Warnings do not fail the run.

## Profiles

### Core profile

The core profile is the durable baseline for any RC Mac.

Shell and source control:

- bat
- eza
- fd
- fzf
- fzf-tab
- GitHub CLI
- Git
- Gitleaks
- jq
- lazygit
- mise
- ripgrep
- ShellCheck
- tmux
- watch
- wget
- yq
- zsh-autosuggestions
- zsh-syntax-highlighting

Data and document tooling:

- DuckDB
- Pandoc
- Poppler
- Ruff
- uv

Personal automation:

- signal-cli

Applications and fonts:

- 1Password and 1Password CLI
- iTerm2 as the primary terminal
- Ghostty as the fallback terminal
- Google Chrome
- Rectangle
- Tailscale
- Zed
- JetBrains Mono Nerd Font

### Work profile

The work profile always includes core, then adds the Summation workbench.

Cloud, containers, and infrastructure:

- AWS CLI
- Bazelisk
- Buildozer
- Cloudflared
- Docker Compose
- Davit through `wouterdebie/tap`
- Go
- Graphviz
- grpcurl
- Helm
- K9s
- Kind
- Kubernetes CLI
- Mosh
- tfenv as a compatibility tool while projects migrate to Mise

Databases:

- libpq
- PostgreSQL 16

Applications:

- Docker Desktop
- Google Cloud CLI
- Linear
- Notion
- Slack

Do not turn either Brewfile into a census of everything ever installed. Add only tools RC would deliberately restore on the next Mac.

The Davit tap and cask are conditional in `Brewfile.work`. On Intel Macs or macOS releases older than 15, plan and apply warn that Davit will be skipped, and doctor records a warning instead of a failure.

## Davit container workflow

Davit is the preferred everyday container cockpit on Apple silicon Macs running macOS 15 or later. It talks directly to Apple's container platform and is appropriate for:

- Starting, stopping, restarting, and inspecting OCI containers.
- Live CPU, memory, network, and log inspection.
- Opening a terminal or browsing files inside a running container.
- Pulling from public and private registries.
- Building images from Dockerfiles.
- Importing the supported subset of Docker Compose with an explicit preview and warnings.

Davit is not a Docker daemon. It does not provide Docker socket or Docker API compatibility. Keep Docker Desktop for:

- Testcontainers.
- Kind and other tools that expect a Docker provider.
- Scripts that invoke the Docker CLI.
- Tools that connect to `/var/run/docker.sock`.
- Workflows requiring Docker API compatibility.

Do not remove Docker Desktop until every relevant Summation workflow has been audited. OCI image compatibility does not imply Docker API compatibility.

## iTerm2 terminal model

iTerm2 is the preferred daily terminal. `config/iterm2/rc.json` is a non-rewritable Dynamic Profile, so iTerm2 live-loads tracked changes but Settings UI edits do not silently rewrite the repository. It owns:

- RC's warm charcoal palette, JetBrains Mono Nerd Font, cursor, spacing, and active-pane focus cue.
- Bounded scrollback, close protection for live jobs, and a short undo window.
- Automatic shell integration for marks, command metadata, working-directory tracking, and alerts.
- Zed semantic history, so command-clicking a file path opens the file and line.
- A native left Option key and a shell Meta right Option key.
- Narrow terminal security defaults without disabling interactive application behavior.

Global iTerm2 preferences live in `config/iterm2/defaults.sh`. They are not part of normal apply because iTerm2 may overwrite its preference domain while running. Preview them with `./setup.sh iterm plan`, quit iTerm2, apply from Ghostty, then run the check. Do not add a full exported iTerm plist; it contains window frames and machine state.

Ghostty mirrors the palette and remains the fallback. Do not enable iTerm2's global hotkey while Ghostty owns Control Grave.

See `claude.rc/iterm2.md` for the daily keyboard vocabulary, tmux workflow, safety choices, and customization loop.

## Runtime and shell model

Homebrew owns durable machine tools. Mise owns project runtime versions and project tasks. Prefer a `mise.toml` in active repositories for Node, Python, Go, Terraform, and repeatable commands.

The tracked `.zshrc`:

- Loads the custom `edvardm` Oh My Zsh theme.
- Activates Mise when present.
- Falls back to the existing NVM and pyenv setup during migration.
- Initializes fzf.
- Keeps 200,000 deduplicated history entries shared across sessions.
- Uses Emacs shell editing with case-insensitive selectable completion.
- Adds fuzzy completion, inline history and completion suggestions, and command syntax highlighting when their Homebrew packages are present.
- Provides `mux [name]` for persistent native iTerm2 windows and panes through tmux control mode.
- Loads generated completion files before Oh My Zsh initializes completion.
- Provides guarded DeepSeek and Anthropic provider switching. The DeepSeek Pro selector intentionally uses the official Claude Code `[1m]` suffix for its 1M context window.
- Preserves RC's agent aliases and Summation Kubernetes shortcuts.
- Adds optional Snowflake CLI and Omnara paths when installed.
- Sources the untracked local shell extension last.

The tracked `.zshenv`:

- Loads Apple silicon or Intel Homebrew.
- Adds common user tool locations to `PATH` without duplicating entries.
- Exposes the keg-only PostgreSQL 16 client commands when the work profile is installed.
- Defines the compatibility NVM directory.
- Sources only the untracked non-secret environment extension.

Local, non-secret variation belongs in:

- `~/.config/dotfiles/env.zsh` for environment and path differences.
- `~/.config/dotfiles/shell.local.zsh` for aliases and experiments.

Never store secrets in either extension file.

## Git model

The tracked Git configuration provides:

- RC's GitHub identity and `main` as the default initial branch.
- A global ignore file under `~/.config/git/ignore`.
- Automatic fetch pruning.
- Automatic upstream setup on first push.
- Histogram diffs and `zdiff3` merge conflicts.
- Git rerere with automatic reuse of recorded resolutions.
- Branch and tag sorting that favors recent branches and semantic versions.
- Concise aliases for add, branch, commit, checkout, diff, fetch, log, push, status, and switch.

Do not add a pull strategy, signing key, or credential helper without RC choosing the policy. The intended next identity upgrade is SSH-backed Git signing through 1Password.

## Managed files

Setup owns these exact mappings:

| Repository file | Destination | Purpose |
| --- | --- | --- |
| `.zshenv` | `~/.zshenv` | Shared environment and local-extension boundary |
| `.zshrc` | `~/.zshrc` | Interactive shell behavior |
| `.gitconfig` | `~/.gitconfig` | Git defaults and aliases |
| `config/git/ignore` | `~/.config/git/ignore` | Global ignores for local agent and environment files |
| `config/zed/settings.json` | `~/.config/zed/settings.json` | Zed appearance and editor defaults |
| `config/iterm2/rc.json` | `~/Library/Application Support/iTerm2/DynamicProfiles/rc.json` | Primary terminal appearance, behavior, integration, and safety |
| `config/ghostty/config` | `~/.config/ghostty/config` | Ghostty appearance, behavior, quick terminal, splits, and security |
| `oh-my-zsh/themes/edvardm.zsh-theme` | `~/.oh-my-zsh/themes/edvardm.zsh-theme` | Custom prompt theme |

Do not manage caches, browser sessions, generated agent state, cloud credential stores, or application databases through this repository.

## Secrets and identity

Secrets never belong in this repository or plaintext shell startup files.

`config/zsh/secrets.env.example` contains 1Password reference examples only. The intended local workflow is:

```bash
mkdir -p ~/.config/dotfiles
cp config/zsh/secrets.env.example ~/.config/dotfiles/secrets.env
chmod 600 ~/.config/dotfiles/secrets.env
op run --env-file="$HOME/.config/dotfiles/secrets.env" -- zsh
```

For tools supported by 1Password shell plugins, prefer biometric, command-scoped authentication. For arbitrary agent and observability tokens, use `op run` so values exist only in the child process environment.

Any credential that has lived as plaintext must be rotated, not merely moved. Current migration targets include DeepSeek, Datadog, Gemini, Linear, Sentry, PostHog, and Spice credentials.

Human identity checkpoints:

- Sign into 1Password and enable CLI integration.
- Import or generate SSH keys in 1Password and enable its SSH agent.
- Authenticate GitHub CLI and verify repository access.
- Authenticate AWS through SSO rather than long-lived static keys where supported.
- Authenticate Google Cloud through its normal browser flow.
- Sign into Tailscale, Slack, Notion, Linear, browser profiles, and licensed applications.

Never print, copy, commit, or back up secret values into this repository. Never edit files under `~/.ssh`, `~/.aws`, `~/.kube`, `~/.config/gcloud`, or other credential stores automatically.

## Guided onboarding

`claude.rc/onboarding.html` is a self-contained, offline education module launched by `./setup.sh learn`.

It contains six lessons:

1. The ownership mental model.
2. The plan, apply, and doctor loop.
3. Core and work profile exploration.
4. An interactive Davit container cockpit and Docker compatibility boundary.
5. Secret references, 1Password, and identity checkpoints.
6. First-week commands and observation checklist.

The module provides:

- Dark and light themes based on the shared iTerm2 and Ghostty palette.
- Responsive desktop and mobile layouts.
- Keyboard navigation.
- Browser-local lesson and checklist progress.
- Interactive command previews.
- Interactive container start, stop, CPU, and log behavior.
- Copyable commands with a fallback for local-file browser restrictions.
- Reduced-motion support.
- No CDN, analytics, external assets, live machine reads, or secret access.

When setup behavior, profiles, security boundaries, or Davit guidance changes, update the module in the same change. Browser-test desktop, mobile, dark, light, interaction, persistence, and offline behavior.

## Optional macOS preferences

`macos/defaults.sh` can configure:

- Fast key repeat and disabled press-and-hold accents.
- Disabled automatic capitalization, smart quotes, and smart dashes.
- Expanded save and print dialogs.
- Finder extensions, path bar, status bar, list view, and current-folder search.
- An auto-hidden 32-point Dock without recent applications.
- Screenshots under `~/Pictures/Screenshots`.

These values are intentionally excluded from normal apply. Always show the plan and receive explicit approval before running `./setup.sh macos`. Applying preferences restarts Finder and the Dock.

## Recovery

Every replaced file is moved rather than deleted. To recover one:

1. Find the newest timestamp under `~/.dotfiles-backups/`.
2. Identify the backup matching the original home-directory path.
3. Remove only the corresponding incorrect symlink.
4. Move the backup to its original path.
5. Run the doctor.
6. Decide whether the repository or recovered local file should become desired state.

Do not run destructive package cleanup or delete backup directories automatically. Removal is a separate human decision after the new machine has been used successfully.

## Maintenance patterns

### Add a durable tool or application

1. Decide whether it belongs on every Mac or only the work profile.
2. Add it to `Brewfile` or `Brewfile.work`.
3. Validate the exact Homebrew token.
4. Update the relevant profile inventory in this file and onboarding module.
5. Run plan and the appropriate doctor profile.

### Add a managed configuration file

1. Add the tracked file under the closest existing configuration namespace.
2. Add the exact source and destination to `links()` in `setup.sh`.
3. Add a doctor expectation through the shared link list.
4. Document the mapping and ownership here.
5. Verify backup behavior for an unmanaged destination and idempotence for the correct link.

### Add a macOS preference

1. Confirm it reflects RC's intended interaction behavior.
2. Add the desired write and matching doctor assertion to `macos/defaults.sh`.
3. Add it to the preference plan.
4. Keep it outside normal apply.

### Change onboarding content

1. Preserve the single-file, offline artifact.
2. Keep the answer and mental model at the top.
3. Prefer live interaction over screenshots when explaining UI behavior.
4. Keep optional rationale in collapsed appendices.
5. Recheck JavaScript syntax and browser behavior at desktop and mobile widths.

### Change iTerm2 behavior

1. Experiment in a disposable iTerm profile and export it to discover legal preference keys.
2. Copy only intentional profile fields into `config/iterm2/rc.json`.
3. Keep global application choices in `config/iterm2/defaults.sh` and preserve the closed-app gate.
4. Update `claude.rc/iterm2.md` when the operating model changes.
5. Validate the JSON profile, shell syntax, plan, and check paths without applying preferences to RC's live domain.

## Verification before handoff

Run the checks relevant to the changed scope:

```bash
bash -n setup.sh
bash -n macos/defaults.sh
bash -n config/iterm2/defaults.sh
zsh -n .zshenv
zsh -n .zshrc
plutil -convert xml1 -o /dev/null config/iterm2/rc.json
sed -n '/<script>/,/<\/script>/p' claude.rc/onboarding.html | sed '1d;$d' | node --check
HOMEBREW_NO_AUTO_UPDATE=1 brew bundle list --file=Brewfile
HOMEBREW_NO_AUTO_UPDATE=1 brew bundle list --file=Brewfile.work
git diff --check
./setup.sh plan all
```

Use the agent-browser skill for onboarding browser checks. Never invoke Playwright browser tools directly.

Do not run `apply` merely to test repository changes on RC's live home directory. A real setup request authorizes apply; ordinary code verification does not.

## Repository safety rules

- State assumptions before implementing when more than one interpretation exists.
- Make surgical changes and preserve unrelated user work.
- Prefer the smallest coherent design. Do not add Chezmoi, Stow, Nix, or another abstraction until real host templating or cross-platform requirements justify it.
- Do not add automatic credentials, SSH restoration, package removal, Dock rearrangement, or account login.
- Do not commit generated screenshots or browser state.
- Do not expose values discovered in live shell or credential files.
- Do not commit, push, or open a pull request unless RC explicitly asks.

## Commit and pull request workflow

When RC explicitly asks to publish changes:

- Review the exact intended diff and exclude unrelated changes.
- Run the autoreview skill before opening or posting the pull request.
- Address concrete findings or document why a finding is rejected.
- Keep the commit message short and crisp.
- Use a specific, outcome-focused pull request title.
- Write a detailed pull request description covering the change, motivation, impact, important boundaries, and verification.
- Do not include AI-tool attribution or generated-by notes.
- Push only when RC has explicitly authorized it.
- Open a draft pull request unless RC asks for ready-for-review.
- After every push, follow the doppel-review-loop skill completely.
- React and reply to every inline doppel finding.
- Fix all P0 and P1 findings before handoff.
- Re-trigger doppel review after fixes and repeat until unblocked or the skill's round cap is reached.

For repositories where DoppelWerk has no ownership routing, wait for the initial review window, record that no review appeared, and proceed to human handoff rather than blocking indefinitely.

## Intentional exclusions and future direction

The following choices are deliberate:

- Chezmoi and GNU Stow are unnecessary at the current managed-file count. Reconsider only for real templates, host variants, or another operating system.
- Nix would add migration and ownership complexity to a Homebrew-centric application layer.
- Browser sessions, caches, generated agent state, and application databases should not be restored from git.
- Raycast remains a future keyboard-first command surface because it overlaps with Rectangle and needs an explicit product choice.
- Mac App Store restoration through `mas` should include only paid or essential applications with confirmed identifiers.
- Docker Desktop remains installed until Docker API dependencies are proven absent.
- Ghostty remains installed until iTerm2 has proven reliable across daily and recovery workflows.
- NVM, pyenv, and tfenv compatibility remains during the Mise migration and should be removed only after active projects carry their own runtime contracts.

The next highest-value work is completing the 1Password migration, adding `mise.toml` to active projects, capturing proven app-level workflows selectively, and auditing which Summation container workflows can move fully to Davit.
