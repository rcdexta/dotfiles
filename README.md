# do-my-mac

An agent-first, reproducible setup for RC's Macs.

The goal is simple: clone this repository, point a coding agent at it, and say “set up this Mac.” The agent can inspect a non-mutating plan, apply the desired state, verify it, and hand off the few steps that require a human.

## Fresh Mac

Install Apple's Command Line Tools, clone the repo, then open it with your agent:

```bash
xcode-select --install
git clone https://github.com/rcdexta/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

Say:

> Set up this Mac using the repository instructions.

The direct command flow is:

```bash
./setup.sh plan all
./setup.sh apply all
./setup.sh doctor all
./setup.sh learn
```

Existing unmanaged configuration is preserved under `~/.dotfiles-backups/` before links are created.

## Profiles

| Profile | Purpose |
| --- | --- |
| `core` | Shell, Git, agent support, data utilities, core apps, and fonts |
| `work` | Core plus Summation cloud, Bazel, Kubernetes, database, and collaboration tooling |
| `all` | The complete RC workstation, currently equivalent to work |

Package state lives in `Brewfile` and `Brewfile.work`. Project-specific Node, Python, Go, and infrastructure versions should live in each project's `mise.toml` rather than being globally pinned here.

Setup installs missing packages but does not upgrade or remove existing ones. Maintenance stays deliberate.

## Commands

```bash
./setup.sh plan core
./setup.sh apply work
./setup.sh doctor all
./setup.sh iterm plan
./macos/defaults.sh plan
./setup.sh macos
./setup.sh learn
```

The macOS and global iTerm2 preferences are intentionally separate because application preference databases and interaction behavior should remain explicit choices. Quit iTerm2 and run `./setup.sh iterm apply` from Ghostty when ready.

`learn` opens a self-contained guided tour covering the mental model, package profiles, Davit container workflow, secrets, recovery, and the first-week checklist. Progress is saved only in the browser's local storage.

## Managed configuration

| Repository file | Destination |
| --- | --- |
| `.zshenv` | `~/.zshenv` |
| `.zshrc` | `~/.zshrc` |
| `.gitconfig` | `~/.gitconfig` |
| `config/git/ignore` | `~/.config/git/ignore` |
| `config/zed/settings.json` | `~/.config/zed/settings.json` |
| `config/iterm2/rc.json` | `~/Library/Application Support/iTerm2/DynamicProfiles/rc.json` |
| `config/ghostty/config` | `~/.config/ghostty/config` |
| `oh-my-zsh/themes/edvardm.zsh-theme` | `~/.oh-my-zsh/themes/edvardm.zsh-theme` |

Use `~/.config/dotfiles/env.zsh` and `~/.config/dotfiles/shell.local.zsh` for untracked machine-specific configuration.

## Secrets

Secrets do not belong in shell startup files. `config/zsh/secrets.env.example` shows the intended 1Password reference format. Copy it outside the repo, replace the placeholders, and launch a secret-aware shell:

```bash
mkdir -p ~/.config/dotfiles
cp config/zsh/secrets.env.example ~/.config/dotfiles/secrets.env
chmod 600 ~/.config/dotfiles/secrets.env
op run --env-file="$HOME/.config/dotfiles/secrets.env" -- zsh
```

The doctor flags likely plaintext credentials without printing their values.

See `claude.rc/setup.md` for recovery, `claude.rc/iterm2.md` for the terminal operating model, and `claude.rc/roadmap.md` for the next upgrades worth considering.
