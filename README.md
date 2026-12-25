dotfiles
========

Shell, git, and editor configuration for macOS and Linux.

Supports both **bash** and **zsh** with a shared config architecture that sources global, platform-specific, and host-specific settings automatically.

## Setup

Use this personal configuration only in your regular login. It supplies a
personal Git identity and signing defaults. Keep separate company accounts
on their own Git, SSH and shell settings.

```bash
git clone https://github.com/mikinho/dotfiles.git && cd dotfiles
./setupenv --plan
./setupenv          # confirm the listed changes
```

Run from any directory with an absolute path to the script. `-f` skips only
the prompt. Closed input and unknown flags stop without installing. Resolve
directory conflicts manually. To replace conflicting files or links after
review, use `--replace-existing`. Originals move to a private
`~/.dotfiles-backup.XXXXXXXX` directory printed during setup. To restore a
file, remove its managed link and move that original back. If a step fails,
inspect the error and backup before rerunning. Completed links are reusable.

Setup copies the tracked SSH public key only when neither key file exists.
It leaves existing SSH login hooks alone.
Preview and installation both check the proposed Git configuration and
local identity profiles before creating links. When the public key matches
the tracked key, setup also checks the allowed signers destination before
adding identities.
Manage other signing identities and their allowed signers locally.

On macOS, Ghostty and Starship workstation setup are explicit, review-first
components. The generic bootstrap prints their plan commands but does not
install software or migrate configuration automatically. See the focused
[`mac/ghostty/README.md`](mac/ghostty/README.md) and
[`mac/starship/README.md`](mac/starship/README.md) workflows before applying.

## Structure

| Path | Purpose |
|------|---------|
| `setupenv` | Symlinks dotfiles to `$HOME`, installs a missing public key, runs platform setup |
| `mac/` | macOS-specific aliases and setup (Sublime Text CLI, DNS flush, etc.) |
| `mac/ghostty/` | Ghostty, Nerd Font, and conflict-safe config setup for macOS |
| `mac/starship/` | Starship, minimal prompt overrides, and conflict-safe setup for macOS |
| `linux/` | Linux-specific config |
| `.profile` | Silent shared environment setup (PATH, JAVA_HOME, SSH agent socket) |
| `.zshenv` / `.zprofile` | Always-loaded zsh environment and login-only Homebrew setup |
| `.bashrc` / `.zshrc` | Interactive shell config with prompts, aliases, completion, and history |
| `.bash_aliases` | Functions and aliases shared between bash and zsh |
| `.prompt` | Bash-specific PS1 with git branch, dirty, and ahead indicators |
| `.gitconfig` | Git aliases, color settings, and workflow defaults |
| `.vimrc` | Vim defaults (4-space tabs, syntax, line numbers, key mappings) |
| `.editorconfig` | Editor-agnostic formatting rules |

## SSH on macOS

Interactive shells and remote SSH commands keep a working inherited agent,
then try the macOS login agent directly. SSH sessions can find its listener
through the current user's GUI service without a login hook or a shared
forwarding link. If neither agent is available, shells share a
local agent at `~/.ssh/local-agent.sock` in the user's existing SSH directory.
Keys added to this fallback agent expire after eight hours by default.
Startup never loads keys or prompts for passwords. Configure `UseKeychain`
and `AddKeysToAgent` per host in your private SSH config. A locked login
Keychain may still require an interactive unlock.

## Project Scaffolding

Starter configs for new projects. Copy what you need:

```bash
cp -r ~/dotfiles/web/. . && cp ~/dotfiles/git/.gitignore-web .gitignore
```

| Path | Purpose |
|------|---------|
| `web/` | Web app configs (eslint, prettier, stylelint, htmlhint, editorconfig) |
| `node/` | npm library configs (eslint, prettier, npmignore, editorconfig) |
| `git/` | Gitignore templates (`.gitignore-web`, `.gitignore-node`, `.gitignore-python`) |
| `py/` | Python project configs (ruff via pyproject.toml, editorconfig) |

Both JavaScript starters select Node 26. Use an ES module project
(`"type": "module"`) and install the shared development dependencies in
the new project. Keep its lockfile with the project.

```sh
npm install -D eslint@10 @eslint/js@10 @eslint/json@2 @eslint/markdown@9 \
    eslint-config-prettier@10 eslint-plugin-prettier@5 \
    eslint-plugin-simple-import-sort@14 globals@17 prettier@3
# Web projects also need
npm install -D htmlhint@1 stylelint@18 stylelint-config-standard-scss@18 \
    stylelint-config-prettier-scss@1 @stylistic/stylelint-plugin@6
```

In web projects, browser JavaScript belongs under a `js/` directory at
any depth. Other JavaScript uses Node globals. Pass `--config .htmlhintrc.json`
to HTMLHint. The web ignore template deliberately excludes root Markdown
except README.md and CONTRIBUTING.md to keep local AI instructions out of
unrelated repositories.

The library template excludes environment files from Git and npm. Keep
`.env.example` free of real values. Prefer a package.json `files` allowlist
for the library's entry points and inspect `npm pack --dry-run` before release.
Python projects use Python 3.12 or later with Ruff and pytest.

## Validation

Run `./validate` from the checkout. It requires Bash, sh, zsh, Git, ShellCheck,
Vim with persistent undo, Node with npm and Python 3.11+ for TOML parsing.
It checks shell and template files, runs both workstation source checks
and executes every suite in `tests/` using temporary homes. On macOS the
startup test starts and stops a disposable SSH agent with no keys loaded.
The Git workflow test uses only a temporary local remote. The package test
uses offline dry-run mode. No software is installed by the validator.

Run individual suites directly for focused checks. Template dependency
checks with ESLint, HTMLHint and Stylelint require a scaffolded project
with the dependencies above and are separate from offline validation.

## Shell and editor behavior

Bash and zsh retain up to 50,000 history entries. A leading space skips
persistent history for that command. Existing EDITOR and VISUAL choices take
precedence over the Vim default. On macOS, `updateall` updates Homebrew and
global npm packages. Use `updateall macos` separately for system updates.

Vim stores swap and persistent undo data under private `~/.vim/swap` and
`~/.vim/undo` directories. These can contain earlier file contents.
Use `vim -u NONE -n -i NONE` for a session without those recovery writes.
Vim highlights trailing spaces and leaves them intact on save. Use your
project formatter or EditorConfig rules to handle whitespace.

## Customization

Machine-specific config that shouldn't be tracked by git goes in:

- `~/.bashrc.local` (bash)
- `~/.zshrc.local` (zsh)

These are sourced automatically if they exist. You can also create `~/.<hostname>` for host-specific config that applies to both shells.

## Git Aliases

Some highlights from `.gitconfig`:

| Alias | Command |
|-------|---------|
| `git lg` | Pretty graph log with author and signature status |
| `git staged` / `git unstage` | Inspect staged changes or unstage selected paths |
| `git undo` / `git uncommit` | Soft reset last commit |
| `git amend` | Amend with previous commit message |
| `git alias` / `git aliases` | List all git aliases |

## Git Identity

The global `.gitconfig` intentionally sets `user.name` but does not set
`user.email`. With `user.useConfigOnly = true`, Git refuses to create a commit
unless an email is supplied explicitly. Configure each repository after cloning:

```bash
git config --local user.email "you@example.com"
git config --show-origin --get user.email
```

For groups of repositories that share an identity, keep the existing
`~/.gitconfig.local` include and add a conditional include there. A trailing
slash on the `gitdir` pattern applies the identity to repositories beneath that
directory:

```gitconfig
[includeIf "gitdir:~/dev/work/"]
    path = ~/.gitconfig-work
```

Then define the identity in the referenced file:

```gitconfig
[user]
    email = "you@work.example"
```

Run `tests/git-identity` to validate the policy safely. It uses an isolated
temporary home and two temporary repositories: an unconfigured commit must
fail, while a repository with a local email must commit successfully. It does
not read or modify the real global Git configuration. Environment variables or
command-level Git configuration can still supply an identity explicitly.
