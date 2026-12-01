# dotfiles

configuration for the tools I use

## install

Install the configuration by running

```sh
./install.sh
```

which will bootstrap [ansible](https://ansible.com) and install everything.

`./link.sh` only creates the symlinks, without installing software, and
`./unlink.sh` removes them again. Installed software is kept. Both take package
names (`./link.sh nvim zsh`) and default to every package. To move the repo,
run `./unlink.sh`, move it, then run `./link.sh` from the new location.

### macOS with nix-darwin

On macOS, [nix-darwin](https://github.com/nix-darwin/nix-darwin) installs the software,
pinned by `flake.lock`:
command-line tools from nixpkgs (`nix/home.nix`),
and GUI apps as Homebrew casks (`nix/darwin.nix`).
Stow still links the dotfiles, so run `./link.sh` afterwards.

The first switch needs nix-darwin from the network:

```sh
sudo mv /etc/zshrc /etc/zshrc.before-nix-darwin
sudo mv /etc/bashrc /etc/bashrc.before-nix-darwin
sudo mv /etc/nix/nix.conf /etc/nix/nix.conf.before-nix-darwin
sudo nix --extra-experimental-features 'nix-command flakes' run nix-darwin/master#darwin-rebuild -- switch --flake .#macbook
```

After that, `sudo darwin-rebuild switch --flake .#macbook` applies changes,
and `nix flake update` moves the pins forward.

Agent skills live in their own repository,
[felixscherz/skills](https://github.com/felixscherz/skills). Install them after
the dotfiles, following that repository's README.


## building neovim from source

Clone the repo at https://github.com/neovim/neovim and install it to a custom prefix.
```sh
rm -r build/  # clear the CMake cache
rm -r .deps # only sometimes required
make CMAKE_EXTRA_FLAGS="-DCMAKE_INSTALL_PREFIX=$HOME/.local" CMAKE_BUILD_TYPE=Release
make install
```

## troubleshooting

### spacebar

Regarding accessiblity features abort: https://github.com/koekeishiya/yabai/issues/867#issuecomment-1070721122

Install rosetta `softwareupdate --install-rosetta` to fix Bad CPU Type error.


### Fonts

Install Font Awesome 6 to make Icons work with spacebar
Install Jetbrains Mono Nerd Font to make alacritty work
