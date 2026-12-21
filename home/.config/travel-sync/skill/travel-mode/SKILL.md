---
name: travel-mode
description: Use when working in a git worktree that travel-sync keeps in two-way sync between Cameron's Mac (petite-pomme) and pomme, when HANDOFF-travel.md exists in the worktree, or when asked to run docker, tests or services for such a worktree from the Mac. Covers which agent edits what, running commands on pomme with pomme-run, and the handoff file.
---

# Travel mode

Cameron is travelling. One pomme worktree (Linux, where docker, services and the
hydra agents run) is kept in two-way sync with a Mac worktree by Mutagen
(`travel-sync on <worktree>`). He edits on the Mac, and an agent may work on each
machine at once. The link between them is slow (about a second per round trip), so
edits take a few seconds to cross.

Work out which machine you are on (`uname`: Darwin is the Mac, Linux is pomme) and
follow that section, then the shared rules.

## On the Mac

- Edit files here. Saved edits reach pomme within seconds.
- Run anything that needs pomme's state through `pomme-run <command>`: docker,
  process-compose, the dev server, tests, database work. It flushes the sync, runs the
  command in the matching pomme directory in a login shell (pomme's PATH), and returns
  the exit code. Use `-t` only if the command needs a terminal. The command must be a
  program, not a shell builtin (`pomme-run sh -c '...'` for those). Batch commands,
  since each call takes a few seconds. Don't run those things on the Mac itself.
- Not synced: whatever git ignores on pomme (node_modules, .env files, build and
  generated output). If the Mac editor or a local check needs them, install and
  generate on the Mac. The running app and its data live on pomme.
- Git is separate on each machine, and this worktree has its own .git. Stage changes
  but don't commit unless Cameron asks. Never run git write commands (commit,
  checkout, reset, rebase) on pomme through `pomme-run`; reading status or log is fine.

- The pomme agent is a Claude session in a tmux session on pomme. HANDOFF-travel.md
  names it under "Agents". To see what it's doing without interrupting it, read its
  screen: `pomme-run tmux capture-pane -p -S -80 -t =<session>`. Don't type into it
  (`send-keys`) unless Cameron asks; it may be mid-task. To tell it something, write
  it in HANDOFF-travel.md (it reads that before starting each piece of work).

## On pomme

- You own the running stack: docker, services, tests. Record anything long-running
  in HANDOFF-travel.md under "Running on pomme" so the Mac agent knows.
- Don't commit or stage anything. Git isn't synced, and commits on both sides make
  Cameron reconcile them later (`travel-sync off`).
- Don't change the worktree's branch.

## Both machines

- **Read HANDOFF-travel.md at the worktree root before starting.** If it's missing,
  copy `handoff-template.md` (next to this file) there. It says which paths each side
  owns and what's running. Stay out of paths assigned to the other side. Ask Cameron
  before touching a shared one.
- **Re-read a file right before you edit it.** The other side may have changed it, and
  two edits to one file before a sync lands make a Mutagen conflict.
- **When you finish a chunk of work, or start something long, add a line to the Log**
  in HANDOFF-travel.md, newest first: time, `[mac]` or `[pomme]`, what changed, what's
  next, anything blocked.
- If you see a sync conflict (`travel-sync status` on the Mac; two versions of a file),
  stop and tell Cameron. Don't pick a side.
- Don't commit HANDOFF-travel.md.
