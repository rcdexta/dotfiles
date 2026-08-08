# Setup and recovery model

The repository now has one command surface and four ownership boundaries:

```text
                       ┌──────────────────┐
                       │     an agent     │
                       └────────┬─────────┘
                                │ plan → apply → doctor
                       ┌────────▼─────────┐
                       │    setup.sh      │
                       └───┬────┬────┬────┘
                           │    │    │
              ┌────────────┘    │    └──────────────┐
              ▼                 ▼                   ▼
       Homebrew state      repo symlinks       human gates
       core + work         tracked config      auth + choices
                                │                   │
                                ▼                   ▼
                     local extension files    iTerm + macOS prefs
                       never committed          explicit apply
```

## Agent flow

1. Run `./setup.sh plan all`. This is read-only.
2. Inspect unmanaged destination files before replacing them. The apply step moves them into a timestamped folder under `~/.dotfiles-backups/`.
3. Run `./setup.sh apply all`. It is safe to rerun and skips already-correct links and packages.
4. Run `./setup.sh doctor all`. A setup is not complete while it reports failures.
5. Run `./setup.sh iterm plan`. Quit iTerm2 and apply it from Ghostty when RC approves, then run the iTerm check.
6. Run `./setup.sh learn` and complete the guided onboarding.
7. Offer the macOS preferences separately with `./macos/defaults.sh plan`.

## Human checkpoints

These should not be automated because they require credentials, device trust, or personal judgment:

- Finish the Xcode Command Line Tools dialog if macOS opens it.
- Sign into 1Password and enable its CLI integration.
- Move SSH keys into the 1Password SSH agent, then verify GitHub access.
- Authenticate `gh`, AWS SSO, Google Cloud, Tailscale, Slack, Notion, and Linear as needed.
- Restore browser profiles and application licenses.
- Apply the global iTerm2 preferences from Ghostty while iTerm2 is closed.
- Decide whether to apply the coding-friendly macOS preferences.

## Secrets migration

Rotate any credential that has lived as plaintext in a shell file. Store the replacements in 1Password, copy `config/zsh/secrets.env.example` to `~/.config/dotfiles/secrets.env`, and replace its placeholders with real 1Password references. The checked-in file must contain references only.

For tools supported by 1Password shell plugins, prefer biometric, command-scoped authentication. For the remaining agent and observability tokens, use `op run` so secrets exist only in the child shell environment.

## Recovery

Every replaced file is moved, not deleted. To recover one:

1. Find the newest timestamp under `~/.dotfiles-backups/`.
2. Remove only the corresponding symlink in your home directory.
3. Move the backup back to its original path.
4. Run the doctor and decide whether the repo or the local file is the desired source of truth.

No package upgrade or cleanup is automatic. Updating or removing tools should always be a deliberate follow-up after the new machine has been used for a while.
