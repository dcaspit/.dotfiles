# Dotfiles repo

Config for macOS. `home/` mirrors `~`, and `dot link` links each file with GNU Stow (`--no-folding`).
This repo is public.

## Where to look

| Task | Location |
|---|---|
| Shell config | `home/.zshrc`, `home/.zprofile`, `home/.zshenv` |
| Shared git settings | `home/.config/git/config` |
| Editor and terminal config | `home/.config/<tool>/` |
| pi extension | `home/.pi/agent/extensions/` |
| Dependency of a pi extension | `home/.pi/agent/package.json`, then `dot install` |
| pi rules for this machine | `home/.pi/agent/AGENTS.md` |
| Own pi skill | `home/.pi/agent/skills/<name>/` |
| Own script | `home/.local/bin/` |
| Homebrew package, general tool | `Brewfile` |
| Homebrew package, work tool | `~/.dotfiles-private/Brewfile` (a private repo, not this one) |
| pi package | `pi-packages.txt` |
| Install, link, check logic | `dot` |

## Rules

1. Never commit a secret, a token, an employer name, or a private URL. Put them in `~/.zshrc.local`.
   Never add a work tool to `Brewfile`. Add it to the private Brewfile.
2. Never write an absolute home path. Use `$HOME` or `~`.
3. To track a new file, run `dot add PATH`. Do not copy it by hand.
4. After you add, move, or remove a file in `home/`, run `dot link`, then `dot doctor`.
5. Keep `dot` compatible with `/bin/bash` 3.2. Run `bash -n dot` after each change.
6. Identity and credentials stay in `~/.gitconfig`. Do not add `[user]` to `home/.config/git/config`.
7. Examine `git diff` for private data before each commit.
8. The pi extensions in `~` are links, and Node resolves an import from the real file.
   So their `node_modules` directory is in `home/.pi/agent/`. Git and stow ignore it.

## Do not do these things

- Do not add app state, logs, plugin downloads, or `node_modules`.
- Do not add `~/.pi/agent/settings.json`, `auth.json`, or `mcp.json`.
- Do not add skills that a tool manages, such as the `twg` skills.
- Do not replace a link in `~` with a real file.
