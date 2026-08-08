# iTerm2 daily-driver setup

iTerm2 is the primary terminal for this Mac. Ghostty remains installed as a fast fallback and as the safe place to run preference changes while iTerm2 is closed.

```text
Homebrew                 repository                         iTerm2
   │                         │                                 │
   ├─ installs iTerm.app     ├─ links dynamic profile ────────►│ live profile
   ├─ installs tmux          ├─ sets Zsh history               │ shell integration
   └─ installs Nerd Font     ├─ provides mux                   │ Zed file opening
                             └─ gates global preferences ──────►│ default + windows
```

## Apply it

The normal setup installs iTerm2 and links the dynamic profile:

```bash
./setup.sh apply core
```

Global iTerm2 preferences are a separate gate because the app can overwrite its preference database while running:

```bash
./setup.sh iterm plan
```

Quit iTerm2, open Ghostty, then run:

```bash
./setup.sh iterm apply
./setup.sh iterm check
```

Open iTerm2. New windows use the managed `RC` profile. Existing windows keep the profile with which they were created, so close and reopen an old window before diagnosing drift.

## What the profile optimizes

| Area | Choice | Reason |
| --- | --- | --- |
| Palette | Warm charcoal, clay red, muted cyan, and orange | Preserves RC's established iTerm and Ghostty visual identity |
| Typography | JetBrains Mono Nerd Font, 13 pt, modest line spacing | Dense without feeling cramped; full prompt glyph coverage |
| Cursor | Steady vertical bar with a shadow | Visible without constant animation |
| Window | 120 columns by 32 rows, opaque background | Useful initial workspace and predictable contrast |
| Splits | Active pane border plus subtle inactive-text dimming | Focus remains obvious without hiding context |
| History | 200,000 deduplicated Zsh entries plus inline suggestions | Long memory without an unbounded file |
| Completion | fzf-tab with case-insensitive matching and syntax highlighting | Fast discovery without memorizing every flag and path |
| Scrollback | 250,000 lines | Deep incident context without unlimited terminal memory |
| Shell integration | Automatic injection by iTerm2 | Marks, command metadata, directory tracking, and alerts without a downloaded dotfile script |
| Semantic history | Command-click opens files and line numbers in Zed | Terminal output becomes a navigation surface |
| Option keys | Left Option types macOS characters; Right Option sends Meta | Native text entry and shell word movement coexist |
| Close safety | Prompt only when jobs are running, with a ten-second undo window | Protects agents, builds, and servers without nagging on empty shells |
| Security | Bracketed paste on, printing escape sequences off, mouse reporting limited to alternate screens | Keeps interactive tools working while narrowing surprising terminal control |

The profile is intentionally not rewritable. Changes made in iTerm Settings are experiments; durable changes belong in `config/iterm2/rc.json` and should be reviewed as code.

## Daily keyboard vocabulary

These are iTerm2 defaults, so the repository does not carry a brittle custom key map.

| Keys | Action |
| --- | --- |
| Command D | Split vertically |
| Command Shift D | Split horizontally |
| Command Option Arrow | Move between split panes |
| Command Shift Return | Maximize or restore the active pane |
| Command number | Jump directly to a tab |
| Command Shift Up or Down | Move between shell-integration marks |
| Command Up or Down | Move between commands after selecting command output |
| Command-click a file path | Open it in Zed through semantic history |
| Right Option B or F | Move backward or forward one shell word |

Use `Control R` for fuzzy shell history through fzf. Use `mux` for a persistent iTerm-native tmux session:

```bash
mux
mux incident-name
```

`mux` runs tmux control mode. Tabs, windows, and splits remain native iTerm2 UI while tmux keeps the session alive across disconnects and restarts.

## Deliberate non-features

- No transparency or blur. Readability and rendering performance win.
- No unlimited scrollback or automatic session logging. Terminal output can contain credentials and customer data.
- No copied full preference plist. It mixes durable intent with window frames, onboarding state, and machine-specific data.
- No automatic profile switching yet. Add it only after stable host or path rules exist.
- No iTerm global hotkey yet. Ghostty currently owns Control Grave, and two global listeners would conflict.
- No custom status bar. Shell integration, tabs, and the prompt already expose the useful state with less chrome.

## Safe customization loop

1. Experiment in a temporary iTerm profile.
2. Export that profile as JSON to discover the exact preference key.
3. Copy only the intentional field into `config/iterm2/rc.json`.
4. Validate the JSON and run `./setup.sh iterm check`.
5. Update this document when the operating model changes.

References: [Dynamic Profiles](https://iterm2.com/documentation-dynamic-profiles.html), [Shell Integration](https://iterm2.com/documentation-shell-integration.html), [tmux Integration](https://iterm2.com/documentation-tmux-integration.html), and [Semantic History](https://iterm2.com/documentation-preferences-profiles-advanced.html).
