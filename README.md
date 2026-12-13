# dotfiles

## Set up a Mac

From the cloned repository on an Apple Silicon Mac, run:

```sh
bash setup.sh
exec zsh -l
```

Setup links the checkout at `~/dotfiles`, installs Homebrew if needed, and applies
the full `homebrew/Brewfile`, including desktop apps. It installs Prezto with the
Pure prompt on a fresh account, links the shared configuration, and runs
`mise install` for the configured tools. Homebrew or app installers may prompt
for administrator access. GitHub SSH keys and app sign-ins are configured per account.

Setup backs up existing `.zshrc` and `.gitconfig` files before replacing them.
Keep machine-specific settings in `local/zshrc` and `local/gitconfig`.
Use `bash setup.sh --with-apm` to deploy APM skills too.

## Scripts and tasks

Keep script addition cheap.

- Register tasks in `mise_config.toml` so they appear in the Ctrl+T mise task picker.
- When adding or updating a reusable script, update `mise_config.toml` in the same change or state why no task is needed.
- Keep short commands inline in `mise_config.toml`.
- Move longer implementations into `scripts/` and call them from `mise_config.toml`.
- Preserve implementation-oriented extensions such as `.py` and `.sh` in `scripts/`.
- Avoid separate `bin/` or `mise-tasks/` wrappers unless there is a specific need.

Examples:

```text
mise_config.toml                  # task catalog shown by mise
scripts/log_level_stats.py        # longer implementation called by a task
scripts/import_json_to_1password.sh
scripts/osrm/Makefile             # support file used by OSRM tasks
```

## Shared assets

Marp themes live under `marp/themes/`:

```text
marp/themes/marp-metropolis.css
marp/themes/marp-multi-column.css
marp/examples/minimal.md
```

Use them from Marp by passing the theme file path, or by registering these
paths in editor-specific Marp settings.

Minimal render example:

```sh
marp --theme marp/themes/marp-metropolis.css marp/examples/minimal.md
```

Matplotlib styles live under `matplotlib/stylelib/`:

```text
matplotlib/stylelib/my_setting.mplstyle
matplotlib/examples/minimal_style.py
```

`setup.sh` links this file to `~/.matplotlib/stylelib/my_setting.mplstyle` on
macOS. Use it in Python as:

```python
plt.style.use("my_setting")
```

The sample script can also be run directly from this repository:

```sh
python matplotlib/examples/minimal_style.py
```

Homebrew is managed as an environment snapshot in `homebrew/Brewfile`:

```text
homebrew/Brewfile
```

The file is generated from the current machine with `brew bundle dump --formula
--cask`, so it includes Homebrew formulae and casks only. Manage Mac App Store
apps, VS Code extensions, Cargo packages, and npm packages outside this
Brewfile.

Apply or update the snapshot through mise:

```sh
mise run brew-apply
mise run brew-check
mise run brew-unlisted
mise run brew-dump
mise run brew-cleanup
```

`brew-unlisted` lists explicitly installed formulae and all installed casks
absent from the shared Brewfile, including packages on the exclusion lists.

`brew-apply` and `brew-check` use `--no-upgrade`, so outdated packages do not
make the snapshot fail. Use normal Homebrew upgrade commands when you want to
update installed packages. `mise run brew-cleanup` uses Homebrew's normal
confirmation prompt in an interactive terminal. To skip confirmation, run
`mise run brew-cleanup -- --force`.
List machine-specific formulae in `homebrew/excluded-formulae.txt` and casks
in `homebrew/excluded-casks.txt`, one name per line as written in the Brewfile. `brew-dump` omits them and `brew-cleanup` keeps installed copies. On a Mac
that needs ESET, run `brew install --cask eset-cyber-security` once.

## Local files

Machine-specific overrides live under `local/`, which is ignored by git.

Supported files:

```text
local/zshrc
local/gitconfig
local/tmux.conf
local/vimrc
local/latexmkrc
local/mise.toml
```

`setup.sh` links `local/mise.toml` to `~/.config/mise/config.local.toml` so
machine-specific settings take precedence over the shared `mise_config.toml`.
It also removes the old `~/.config/mise/conf.d/local.toml` symlink if it points
to `~/dotfiles/local/mise.toml`. Prefer `local/zshrc` for machine-specific
environment variables consumed by tasks.

## APM

Global APM configuration is managed from `apm/`:

```text
apm/apm.yml
apm/config.json
apm/marketplaces.json
```

`setup.sh` links these files into `~/.apm/`. If a machine needs a local APM
override, put a file with the same name under `local/apm/`; setup will link the
local file instead. Keep organization-specific dependencies and lockfiles in
`local/apm/apm.yml` and `local/apm/apm.lock.yaml`.

Install APM dependencies through mise so the right manifest is selected:

```sh
mise run apm-install-local -- <package>
mise run apm-install-shared -- <package>
mise run apm-uninstall-local -- <package>
mise run apm-uninstall-shared -- <package>
mise run apm-update-local
mise run apm-update-shared
```

Update tasks fetch the latest upstream APM dependency graph, write the lockfile,
and deploy agent skills in one step. Unpinned dependencies can move to newer
upstream commits, so an upstream package with a broken transitive dependency can
break the update. Pin a dependency with `#<sha>` or `#<tag>` when reproducibility
matters.

Put machine-local skills under `local/apm/.apm/skills/<name>/`, with a
`SKILL.md` in each skill directory. Apply changes with:

```sh
mise run apm-sync
```

`apm-sync` mirrors this source directory into `~/.apm/skills/`, then deploys skills
with `apm install --global --frozen` and regenerates context with
`apm compile --global`. It reuses the active lockfile without updating upstream
refs. Removed source files are also removed from the mirror; `__pycache__`
directories are excluded. If the local source directory is absent, it skips the
mirror step. The mirror carries a `.dotfiles-managed` marker. An existing
unmarked directory or symlink at `~/.apm/skills` causes the task to stop instead
of replacing it.

Global compilation requires a regular `apm.yml`. When setup has linked
`~/.apm/apm.yml` to dotfiles, the task temporarily replaces that link with a
copy for compilation, then restores the original link on success or failure.
