# dotfiles

Configs managed with [GNU Stow](https://www.gnu.org/software/stow/). Works on
macOS (Homebrew) and Arch/Omarchy (pacman + AUR).

## New machine

```sh
git clone git@github.com:ctotheameron/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

The script detects the OS, installs packages with the appropriate package
manager (`brew bundle` on macOS, `pacman`/`yay` on Arch), backs up any
conflicting files to `~/.dotfiles-backup/`, and symlinks everything in
`home/` into `$HOME`.

## Layout

```
home/              stow package mirroring $HOME (shared across OSes)
macos/             stow package for macOS-only configs (sketchybar, yabai,
                   skhd, borders) — only stowed on macOS
packages/Brewfile  macOS packages (brew bundle dump)
packages/arch.txt  Arch official repo packages
packages/aur.txt   AUR packages
install.sh         bootstrap script
```

## One-time auth on a new machine

Secrets are never tracked, so after `install.sh` run:

- `gh auth login` — GitHub CLI (token lives in `~/.config/gh/hosts.yml`)
- `gt auth` — Graphite (token lives in `~/.config/graphite/user_config`)
- Bitwarden app → log in, then Settings → turn on the SSH agent. SSH auth
  and git commit signing read this agent (keys live in the vault)
- 1Password app → Settings → Developer → "Integrate with 1Password CLI",
  then `op plugin init <tool>` for any shell plugins you want
- `atuin import auto` — seed shell history (optionally `atuin login` for sync)
- `linear-tui auth login` — Linear OAuth (credentials live in
  `~/.linear-tui/credentials.json`)
- `pi` — authenticate on first run (creds land in `~/.pi/agent/auth.json`,
  never tracked); it auto-installs its extension packages from the stowed
  `~/.pi/agent/settings.json`
- Recreate `~/.config/zsh/work.zsh` if it's a work machine
- Ghostty prompts for macOS Accessibility permission on first use of the
  global quick-terminal keybind (⌘+/) — grant it in System Settings →
  Privacy & Security → Accessibility
- Rex (macOS) → Settings → General → turn on Remote Control. sesh needs it
  to switch the app to the session it opens (⌘J picker in
  `~/.config/rex/init.lua`); without it sessions get created but never shown.
  Then, from Rex's command palette (⌘⇧P), run "Import Catppuccin Mocha
  Theme" once and "Apply Dotfiles Appearance" for the Ghostty look (theme,
  font, minimal chrome). install.sh already set the window transparency;
  restart Rex if it isn't see-through yet
- Remote Rex (Omarchy box as the server): on the Arch machine run
  `sudo tailscale up` once (install.sh already installed the Rex server and
  its tailnet listener on port 7297). Then on the Mac add it as a host:
  `rex hosts add pomme http://pomme:7297` (check with `rex hosts check`).
  Its sessions show up in the Rex app and iOS app alongside local ones
- hydra (Slack) on Arch: clone hydra into `~/Projects/hydra`, run
  `bun install` there and `claude plugin install discord@claude-plugins-official`,
  and put the Slack tokens in `~/.claude/channels/slack/.env` (mode 600).
  Then stop hydra on any other machine that uses the same Slack app and run
  `systemctl --user enable --now hydra-watchdog-slack.timer`. Two machines on
  the same tokens both answer every thread
- Tailnet DNS for the dev stack (Arch box running the `*.angellist.dev`
  stack): install.sh starts CoreDNS from `~/.config/tailnet-dns`. Update the
  IP in its `Corefile` if this isn't pomme (`tailscale ip -4`). Then in the
  Tailscale admin console → DNS → Nameservers → Add nameserver → Custom,
  enter that IP and turn on "Restrict to domain" `angellist.dev`. While
  Tailscale is connected, every tailnet device then reaches this machine's
  stack, not its own local one

## BetterTouchTool (macOS)

BTT stores config in versioned SQLite databases, so it can't be stowed.
Instead, presets are exported as JSON into `macos/btt/` (excluded from
stowing via `macos/.stow-local-ignore`):

- After changing BTT config: `scripts/export-btt.sh`, then commit.
- On a new machine (after `brew bundle` installs BTT):
  `open macos/btt/*.bttpreset` and confirm the import prompt.

## Day-to-day

- Add a new config: move it under `home/` (mirroring its path in `$HOME`),
  then run `stow -d ~/dotfiles -t ~ --restow home`.
- Update the Brewfile after installing something:
  `brew bundle dump --file ~/dotfiles/packages/Brewfile --force`
- Never commit `~/.config/gh/hosts.yml` (gitignored — it contains your
  GitHub token).
