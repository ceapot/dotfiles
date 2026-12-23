<div align="center">

# dotfiles

Declarative Nix system and user environment configuration managed from a single Git source.

This repository contains reusable and modular configuration for Linux machines, including system setup, shell environment, development tooling, desktop customization, and personal workflows.

</div>

## Usage

Hosts and home configurations: `desktop`, `laptop`.

Enter the development shell for helpers:

```sh
nix develop
os <host>
hm <home>
```

Verify changes:

```sh
nix shell nixpkgs#nixfmt --command \
  find . -name "*.nix" -not -path "./.git/*" -not -name result -exec nixfmt --check {} +
nix flake check --no-build
nix shell nixpkgs#deadnix --command deadnix --exclude result
nix shell nixpkgs#statix --command statix check
nix build .#nixosConfigurations.<host>.config.system.build.toplevel --dry-run
nix build .#homeConfigurations.<home>.activationPackage --dry-run
```
