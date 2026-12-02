# Update 6/16/2025

## Opencode Usage

`npx codeburn`

## Opencode Auth Keys

`cat ~/.local/share/opencode/auth.json`

# vimconfig

# Update 11/5/2025

Set this up to hold configurations for commonly used tools, as well as bash scripts to map updates to relevant config locations.

- aerospace -- window tiling
- cursor -- code editor
- ghostty -- terminal
- hunk -- git diff viewer (`hunk diff --watch`, `hunk show`)
- nvim -- LazyVim-based Neovim config
- rex -- terminal multiplexer
- sketchybar -- menu bar replacement

## Rex configuration

Edit `rex/init.lua` in this repo, then install it with:

```sh
./scripts/rex-update-config.sh
```

The script copies `init.lua` and the pane-title helpers to `~/.config/rex/`,
replacing the installed copies. It works from any working directory. Choose
**Reload Config** in Rex to activate init.lua changes, or run `rex config reload`.
It does not restart Rex or stop running terminals.

On macOS, it also installs/restarts the `com.azadhai.rex-pane-titles` LaunchAgent.
The watcher keeps terminal pane labels in the format **session · tab number · tab
name**, including new sessions/tabs, renames, reordering, and terminal title
changes. Explicit server tab labels take precedence; unnamed tabs use their
terminal-reported title. Labels are limited to 128 characters. The watcher
replaces custom terminal pane labels, but does not rename sessions or tabs.
It reconciles events immediately (with a short debounce) and checks all sessions
every ten seconds as a fallback. Logs live in `~/Library/Logs/Rex/pane-titles*.log`.
Use `ctrl+b`, then `t` for a manual refresh and to make pane headers always visible.
The watcher starts again at login; rerun the update script after changing it.
To stop it: `launchctl bootout gui/$(id -u)/com.azadhai.rex-pane-titles`.
Delete `~/Library/LaunchAgents/com.azadhai.rex-pane-titles.plist` to disable it at login.

The config preserves the migrated tmux/kitty shortcuts and the custom
`session_tab_goto` action. Numbered shortcuts explicitly select tabs **within the
session where the shortcut was pressed**, rather than using `client.tab.goto`:

- `cmd+k` (Rex default) or `ctrl+b`, then `s`: session picker.
- `ctrl+b`, then `1`–`4`, or `alt+1`–`alt+4`: select a tab in the current session.
- `ctrl+b`, then `5`, or `alt+enter`: new tab.
- `alt+,` or `shift+cmd+i`: rename tab.
- `ctrl+b`, then `ctrl+b`: send a literal `ctrl+b` to the terminal.

Workspace convention: one session per repo/feature (for example, `gtm / main`),
with four single-terminal tabs: **Terminal**, **Dev server**, **Pi 1**, **Pi 2**.
Sessions, tabs, working directories, running processes, and agent conversations
are Rex server state, not stored or recreated by this config/update script.
No theme, credentials, or machine-specific session IDs are included.

## Pi status line

The global Pi extension in `pi/extensions/session-title-status.ts` lets Pi
automatically create a concise title from the first request in an unnamed session.
Pi's built-in footer renders that title beside the repository and branch. Set or
override it with Pi's built-in command:

```text
/name Fix login redirect
```

or give a title when starting Pi:

```sh
pi --name "Fix login redirect"
```

Pi renders the full title when terminal width permits; its built-in footer adds
an ellipsis when the terminal is too narrow. Apply the repository configuration
after edits with:

```sh
./scripts/pi-update-config.sh
```

Then restart Pi (or use `/reload`) to load the extension.

## Pi completion push notifications

`pi/extensions/completion-notification.ts` posts to
`https://ntfy.sh/azadhai-pi-6689` whenever a response settles, after tool calls,
retries, and queued work finish. It applies globally across sessions, including
non-interactive runs, and skips aborted runs. The existing completion sound is
unchanged.

Control push notifications independently in each thread:

```text
/ntfy off
/ntfy on
/ntfy status
```

`/ntfy` alone also shows the status. New sessions default to on. The preference
is saved in the session and survives reloads, restarts, and tree navigation;
it does not change other sessions or the completion sound. Forked sessions can
inherit the preference if the saved setting is included in their copied history.

Subscribe to `azadhai-pi-6689` in the ntfy mobile app (server: `https://ntfy.sh`)
or open the topic in a browser and enable notifications. Notifications contain
only the session title, not prompts, code, or response text. Treat the topic as
public: anyone who knows its name may be able to read or publish messages.

Install with `./scripts/pi-update-config.sh`, then restart Pi or run `/reload`
in each already-open session. To install just this extension without replacing
other Pi settings:

```sh
mkdir -p ~/.pi/agent/extensions
cp pi/extensions/completion-notification.ts ~/.pi/agent/extensions/
```

Delivery times out after five seconds; failures show a warning in interactive
sessions without failing the response. A settled run is not necessarily a
successful task—it can also have stopped after an error.
## Pi activity in Rex

`pi/extensions/rex-activity.ts` reports Pi activity to Rex's eye/activity view
using OSC 7501 (`app=pi`). It only emits status when `REX_BLOCK` is set and
stdout is a TTY:

- Session start: `idle`.
- Agent start: `working`.
- Agent settled: `done`, after generation, tool calls, retries, and queued work finish.
- Session shutdown: `clear`.

Install/update with `./scripts/pi-update-config.sh`. Once each running agent
finishes its current task, run `/reload` in each Pi tab. New Pi instances load
it automatically. No changes to Rex's `init.lua` are needed. This integration
does not report approval/question states.

## Pi PR-to-Slack skill

`pi/skills/vercel-pr-slack/` bundles the PR clipboard script as a Pi skill.
It copies standard Markdown with the PR title linked and diff counts as
inline code using `pbcopy`. Requires local macOS, Bun, and an authenticated
GitHub CLI (`gh`).

Install/update it with the rest of the Pi configuration:

```sh
./scripts/pi-update-config.sh
```

Then restart Pi (or use `/reload`) and run:

```text
/skill:vercel-pr-slack https://github.com/vercel/gtm/pull/5535
```

You can also ask Pi to copy a PR for Slack. Paste into Slack's Markdown composer
with Markdown formatting enabled. The skill only copies; it does not post to Slack.

For direct CLI usage, the script now lives inside the skill:

```sh
bun pi/skills/vercel-pr-slack/scripts/vercel-pr-slack.ts https://github.com/vercel/gtm/pull/5535
```

## Worktrunk Installation

Use [Worktrunk](https://worktrunk.dev/) for Git worktree management. It replaces
this repo's retired custom `wt` script; the `wt` command now comes from Homebrew.

```sh
brew install worktrunk
wt config shell install zsh
exec zsh
```

The shell integration enables directory switching and tab completion. The repo's
`ohmyzsh/zshrc.sh` includes the equivalent initialization, but the Oh My Zsh update
script does not copy that file to `~/.zshrc`; use the install command above for your
active shell configuration.

Verify with `wt --version` and `type wt` (which should report a shell function).
Existing Git worktrees are preserved; no worktree or branch migration is performed.

### Worktrunk configuration and local environment files

Apply the global configuration stored in `wt/` (uses Bash, no additional runtime needed):

```sh
./scripts/wt-update.sh
```

This installs `config.toml` and `copy-env-local.sh` into
`${XDG_CONFIG_HOME:-$HOME/.config}/worktrunk/`. The update script replaces the
installed config, backing up an existing config first if it differs. Edit the
files in `wt/` and rerun the script for future updates. It does not install or
replace the Homebrew `wt` command or change shell integration.

Whenever Worktrunk creates a worktree (for example, `wt switch --create feature`),
the global `pre-start` hook copies `.env.local` files from the **primary worktree**
(the original clone), preserving relative paths:

```text
.env.local                     → <new-worktree>/.env.local
apps/web/.env.local             → <new-worktree>/apps/web/.env.local
packages/database/.env.local    → <new-worktree>/packages/database/.env.local
```

- Files are copied, not moved or symlinked; originals and file permissions remain intact.
- Existing destination files are never overwritten. Missing parent folders are created.
- Discovery is recursive and does not require files to be tracked or gitignored.
  Keep `.env.local` ignored in your repositories to avoid committing secrets.
- Dependencies, build/cache directories, nested repos/submodules/worktrees, and
  symlinks are skipped (see the helper's `case` block for the directory list).
- Copying completes before project `pre-start` setup hooks run. Switching to an
  already-existing worktree does not automatically refresh its environment files.

To populate missing files in an existing worktree, run from that worktree:

```sh
wt hook pre-start user:copy-env-local
```

Test the helper without touching your real repos or installed config:

```sh
bash wt/test-copy-env-local.sh
```

## Hunk Installation

[Repo](https://github.com/modem-dev/hunk). Hunk reads from `~/.config/hunk/config.toml`. Run our setup script to copy this repo's config into place.

```
./scripts/hunk-update-config.sh
```

Common usage:

```
hunk diff --watch    # live diff viewer
hunk show <ref>      # show a specific commit/ref
```

## Neovim Installation

This repo stores the Neovim config under `nvim/`. It is based on the [LazyVim starter](https://github.com/LazyVim/starter), but unlike the upstream quickstart you should not clone directly into `~/.config/nvim`. Keep changes in this repo, then run the update script to copy them into place.

Prereqs: Neovim `>= 0.11.2`, plus `ripgrep` and `fd`.

```
brew install neovim ripgrep fd
brew upgrade neovim
```

Fresh LazyVim reset from upstream starter:

```
rm -rf nvim
git clone https://github.com/LazyVim/starter nvim
rm -rf nvim/.git
./scripts/nvim-update-config.sh
nvim
```

Normal update after editing this repo's `nvim/` files:

```
./scripts/nvim-update-config.sh
nvim
```

Preserved custom Harpoon mappings (leader is `<space>`):

```
<leader>a        harpoon: add current file
<leader>x        harpoon: open menu
<leader>1..4     harpoon: jump to slot
```

## Troubleshooting

### `tmux`: missing or unsuitable terminal: xterm-ghostty (over SSH)

When SSHing from Ghostty to a host that doesn't have Ghostty's terminfo installed, `tmux attach` (and other TUIs) fail with `missing or unsuitable terminal: xterm-ghostty`. The remote machine doesn't know the `xterm-ghostty` terminal type, so ncurses refuses to start.

The Ghostty config in this repo enables `shell-integration-features = ssh-terminfo,ssh-env`, which auto-installs the terminfo on each `ssh` from Ghostty. If you're on a machine without that config applied yet, install it manually by piping the local terminfo into `tic` on the remote:

```
infocmp -x | ssh <user>@<host> -- /usr/bin/tic -x -
```

This writes `~/.terminfo/78/xterm-ghostty` on the remote — a one-time install that persists for future sessions.

## Sketchybar Installation

Backup of [original](https://felixkratz.github.io/SketchyBar/setup).

```
brew tap FelixKratz/formulae
brew install sketchybar

mkdir -p ~/.config/sketchybar/plugins
cp $(brew --prefix)/share/sketchybar/examples/sketchybarrc ~/.config/sketchybar/sketchybarrc
cp -r $(brew --prefix)/share/sketchybar/examples/plugins/ ~/.config/sketchybar/plugins/
```

Then, run our set up script.

```
./scripts/sketchybar-update-config.sh
```

# Update 7/17/2025

No longer using Neovim, switched to using VSCode/Cursor. Use the profile stored in the root of this directory to quickly set up a vim-like experience, with file pinning from harpoon, periscope for grep searches, and similar key bindings.

# Old Neovim Setup

### Fresh Setup

- Download neovim `brew install neovim`
- Download a Nerd font (ie [FiraCode Nerd](https://www.nerdfonts.com/))
- Make sure terminal has Nerd font set
- Install ripgrep `brew install ripgrep`
- Install the tailwindcss-language-server `npm i -g tailwindcss-language-server`
- Install eslint `npm install -g eslint`
- Install prettier `npm install -g prettier`
- Install cspell `npm install -g cspell` | `<leader>ca` opens code actions for cspell

### Useful Commands

`:LspInfo`
Shows the currently active LSPs attached to the buffer.
