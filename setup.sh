#!/usr/bin/env bash
set -eu

if [[ $# -gt 1 || ( $# -eq 1 && $1 != --with-apm ) ]]; then
  echo "Usage: bash setup.sh [--with-apm]" >&2
  exit 2
fi

repo_dir=$(cd "$(dirname "$0")" && pwd -P)
if [[ ! -e ~/dotfiles && ! -L ~/dotfiles ]]; then
  ln -s "$repo_dir" ~/dotfiles
elif [[ ! ~/dotfiles -ef "$repo_dir" ]]; then
  echo "Expected ~/dotfiles to point to $repo_dir" >&2
  exit 1
fi

mise_local_source="$HOME/dotfiles/local/mise.toml"
mise_local_link="$HOME/.config/mise/config.local.toml"
if [[ -e $mise_local_link || -L $mise_local_link ]] &&
   [[ ! -L $mise_local_link || $(readlink "$mise_local_link") != "$mise_local_source" ]]; then
  echo "Refusing to replace $mise_local_link. Move it aside and merge your settings into $mise_local_source." >&2
  exit 1
fi

macos=$(uname -s)
if [[ $macos == Darwin ]]; then
  if ! command -v brew >/dev/null; then
    brew_bin=/opt/homebrew/bin/brew
    if [[ $(uname -m) == x86_64 ]]; then
      brew_bin=/usr/local/bin/brew
    fi
    if [[ ! -x $brew_bin ]]; then
      installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)
      /bin/bash -c "$installer"
    fi
    eval "$("$brew_bin" shellenv bash)"
  fi
  brew bundle --no-upgrade --file "$repo_dir/homebrew/Brewfile"
fi

# Prezto
zsh_dir="${ZDOTDIR:-$HOME}"
prezto_dir="$zsh_dir/.zprezto"
if [ ! -f "$prezto_dir/init.zsh" ]; then
  git clone --recursive https://github.com/sorin-ionescu/prezto.git "$prezto_dir" || exit 1
elif [ ! -f "$prezto_dir/modules/prompt/functions/prompt_pure_setup" ]; then
  git -C "$prezto_dir" submodule update --init --recursive || exit 1
fi
if [ ! -e "$zsh_dir/.zpreztorc" ] && [ ! -L "$zsh_dir/.zpreztorc" ]; then
  ln -s "$HOME/dotfiles/.zpreztorc" "$zsh_dir/.zpreztorc" || exit 1
fi

# plug.vim
if [[ ! -s ~/.vim/autoload/plug.vim ]]; then
  mkdir -p ~/.vim/autoload
  plug_tmp=$(mktemp "$HOME/.vim/autoload/plug.vim.XXXXXX")
  curl -fsSL -o "$plug_tmp" https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  mv "$plug_tmp" ~/.vim/autoload/plug.vim
fi

# tmux
if [[ ! -f ~/.tmux/plugins/tpm/tpm ]]; then
  git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
fi
touch ~/.tmux/.tmux.local.conf

# symbolic links
mkdir -p ~/.agents/skills ~/.apm ~/.codex ~/.config/git ~/.config/mise ~/.matplotlib/stylelib
mkdir -p ~/dotfiles/local ~/dotfiles/local/apm

if [ ! -f ~/dotfiles/local/zshrc ]; then
  printf '%s\n' \
    '# Machine-specific zsh settings.' \
    '' \
    '# export PROJECT_ROUTES_CONFIG="$HOME/path/to/project-routes.yaml"' \
    '# export GMEET_RECORDINGS_DIR="$HOME/path/to/Meet Recordings"' \
    > ~/dotfiles/local/zshrc
fi

if [ ! -f ~/dotfiles/local/gitconfig ]; then
  printf '%s\n' \
    '# Machine-specific Git settings.' \
    '' \
    '# [user]' \
    '#   email = you@example.com' \
    '#' \
    '# [core]' \
    '#   sshCommand = ssh -i ~/.ssh/id_ed25519' \
    > ~/dotfiles/local/gitconfig
fi

if [ ! -f ~/dotfiles/local/tmux.conf ]; then
  printf '%s\n' \
    '# Machine-specific tmux settings.' \
    '' \
    > ~/dotfiles/local/tmux.conf
fi

if [ ! -f ~/dotfiles/local/vimrc ]; then
  printf '%s\n' \
    '" Machine-specific Vim settings.' \
    '' \
    '" set spell' \
    > ~/dotfiles/local/vimrc
fi

if [ ! -f ~/dotfiles/local/latexmkrc ]; then
  printf '%s\n' \
    '#!/usr/bin/env perl' \
    '' \
    '# Machine-specific latexmk settings.' \
    '' \
    "# \$pdf_previewer = 'open -ga /Applications/Skim.app';" \
    > ~/dotfiles/local/latexmkrc
fi

if [ ! -f "$mise_local_source" ]; then
  printf '%s\n' \
    '# Machine-specific mise settings.' \
    '' \
    '# [env]' \
    '# PROJECT_ROUTES_CONFIG = "{{env.HOME}}/path/to/project-routes.yaml"' \
    '# GMEET_RECORDINGS_DIR = "{{env.HOME}}/path/to/Meet Recordings"' \
    > "$mise_local_source"
fi

backup_dir=
for config in "$zsh_dir/.zshrc" "$HOME/.gitconfig"; do
  if [[ -f $config && ! $config -ef "$repo_dir/${config##*/}" ]]; then
    if [[ -z $backup_dir ]]; then
      backup_dir=$(mktemp -d "$HOME/dotfiles-backup.XXXXXX")
      echo "Saving existing shell and Git configuration in $backup_dir"
    fi
    cp -pL "$config" "$backup_dir/"
  fi
done

ln -sf ~/dotfiles/.zshrc "$zsh_dir/.zshrc"
ln -sf ~/dotfiles/.tmux.conf ~/.tmux.conf
ln -sf ~/dotfiles/.vimrc ~/.vimrc
ln -sf ~/dotfiles/.gitconfig ~/.gitconfig
ln -sf ~/dotfiles/.gitignore_global ~/.config/git/ignore
ln -sf ~/dotfiles/.mmcp.json ~/.mmcp.json
ln -sf ~/dotfiles/mise_config.toml ~/.config/mise/config.toml
if [[ ! -L $mise_local_link ]]; then
  ln -s "$mise_local_source" "$mise_local_link"
fi
# Remove only the link created by earlier versions of setup.sh.
legacy_mise_link="$HOME/.config/mise/conf.d/local.toml"
if [[ -L $legacy_mise_link && $(readlink "$legacy_mise_link") == "$mise_local_source" ]]; then
  unlink "$legacy_mise_link"
fi
ln -sf ~/dotfiles/matplotlib/stylelib/my_setting.mplstyle ~/.matplotlib/stylelib/my_setting.mplstyle
if [[ ! -d ~/.codex/skills || -L ~/.codex/skills ]]; then
  ln -sfn ~/.agents/skills ~/.codex/skills
fi

for file in apm.yml config.json marketplaces.json; do
  if [ -f "$HOME/dotfiles/local/apm/$file" ]; then
    ln -sf "$HOME/dotfiles/local/apm/$file" "$HOME/.apm/$file"
  else
    ln -sf "$HOME/dotfiles/apm/$file" "$HOME/.apm/$file"
  fi
done

if [ -f "$HOME/dotfiles/local/apm/apm.lock.yaml" ]; then
  ln -sf "$HOME/dotfiles/local/apm/apm.lock.yaml" "$HOME/.apm/apm.lock.yaml"
elif [ -f "$HOME/dotfiles/apm/apm.lock.yaml" ]; then
  ln -sf "$HOME/dotfiles/apm/apm.lock.yaml" "$HOME/.apm/apm.lock.yaml"
fi

if [[ $macos == Darwin ]]; then
  (cd "$HOME" && mise install)
fi
if [[ ${1:-} == --with-apm ]]; then
  bash "$repo_dir/scripts/apm_sync.sh"
fi

echo "Setup complete. Run 'exec zsh -l' to load the configuration."
