# dotfiles

My config for macOS: zsh, git, Neovim, Rex, Ghostty, tmux, AeroSpace, Zed, and the pi coding agent.
A small script, `dot`, installs the packages and links the files.

## Quick start on a new Mac

```sh
# 1. Install Homebrew from https://brew.sh
# 2. Get the repo and install.
git clone https://github.com/dcaspit/.dotfiles.git ~/.dotfiles
~/.dotfiles/dot install
```

`dot install` does these steps:

1. It installs the packages in `Brewfile`, and in the private Brewfile if you have one.
2. It links each file in `home/` into `~`. A file that exists moves to `~/.dotfiles-backup/`.
3. It makes `~/.zshrc.local` from the example, if you do not have one.
4. It installs the dependencies of the pi extensions, in `home/.pi/agent/node_modules`.
5. It installs the pi packages in `pi-packages.txt`.
6. It runs `dot doctor`.

## Layout

```text
~/.dotfiles/
├── dot                 # the script: install, link, add, doctor
├── Brewfile            # Homebrew packages and apps
├── pi-packages.txt     # pi packages
├── examples/           # examples for the local files that git does not track
└── home/               # mirrors ~. GNU Stow links each file.
    ├── .zshrc  .zprofile  .zshenv
    ├── .config/        # git, nvim, rex, ghostty, tmux, aerospace, zed, gh-dash
    ├── .pi/agent/      # pi extensions, theme, AGENTS.md, own skills
    └── .local/bin/     # own scripts
```

## Commands

| Command | Function |
|---|---|
| `dot install` | All steps for a new Mac. Safe to run again. |
| `dot link` | Link `home/` into `~`. Existing files go to a backup. |
| `dot add PATH` | Move a file from `~` into the repo, then link it. |
| `dot doctor` | Check the links, the packages, and the tools. |

## Daily use

- To change a config, edit the file as usual. The file in `~` is a link into this repo.
- To track a new config file, run `dot add ~/.config/tool/file`.
- After you add or remove a file in `home/` by hand, run `dot link`.
- Commit and push from `~/.dotfiles`.

## Files that stay out of the repo

| File | Content |
|---|---|
| `~/.zshrc.local` | Secrets, project variables, and scripts of one employer. |
| `~/.gitconfig` | Git identity and credential helpers. The shared settings are in `~/.config/git/config`. |
| `~/.pi/agent/settings.json`, `auth.json`, `mcp.json` | pi state, logins, and MCP servers. |

A tool that appends a line to `~/.zshrc` writes into this repo.
Examine `git diff` before each commit, and move a private line to `~/.zshrc.local`.

## Private overlay

`Brewfile` holds general tools only. Tools of one employer go in a second, private repo.

- Clone your private repo to `~/.dotfiles-private` before you run `dot install`.
- `dot install` then also installs `~/.dotfiles-private/Brewfile`, and `dot doctor` checks it.
- To use a different location, set `DOTFILES_PRIVATE`.
- Without the overlay, `dot` works as usual.

## Manual installs

The Brewfile does not install these tools:

- [oh-my-zsh](https://ohmyz.sh)
- [tmux plugin manager](https://github.com/tmux-plugins/tpm). Then press `prefix + I` in tmux.
- pi: `npm install -g @earendil-works/pi-coding-agent`
- Rex, Helium, Herdr, and Claude Code, from their own installers.

Neovim downloads its plugins at the first start.
