# dotfiles

configuration for the tools I use

## install

Everything is a Nix flake, pinned by `flake.lock`.
[home-manager](https://github.com/nix-community/home-manager) installs the command-line tools
and links the dotfiles from `packages/<name>/config/`.
On macOS, [nix-darwin](https://github.com/nix-darwin/nix-darwin) runs home-manager
and also owns the system settings and the Homebrew casks for GUI apps.
Both need [Nix](https://nixos.org/download/) installed first,
and SSH access to the private repo, which is a flake input.

### macOS

The first switch needs nix-darwin from the network,
and the `/etc` files it takes over moved aside:

```sh
sudo mv /etc/zshrc /etc/zshrc.before-nix-darwin
sudo mv /etc/bashrc /etc/bashrc.before-nix-darwin
sudo mv /etc/nix/nix.conf /etc/nix/nix.conf.before-nix-darwin
sudo nix --extra-experimental-features 'nix-command flakes' run nix-darwin/master#darwin-rebuild -- switch --flake .#macbook
```

After that, `sudo darwin-rebuild switch --flake .#macbook` applies changes.

### Linux

```sh
nix --extra-experimental-features 'nix-command flakes' run home-manager -- switch --flake .#linux
```

### Updating

`nix flake update` moves every pin forward;
apply afterwards.
The repo is expected at `~/workspaces/personal/.dotfiles`,
because live-edited configs link into that checkout.

### Not installed by the flake

- [opencode](https://opencode.ai), which updates itself:
  `curl -fsSL https://opencode.ai/install | bash`
- [kitty](https://sw.kovidgoyal.net/kitty/) on macOS:
  `curl -L https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin launch=n`
- A default Python: `uv python install --default 3.13`
- Rust toolchains: `rustup default stable`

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
