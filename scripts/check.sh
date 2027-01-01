#!/usr/bin/env bash
set -u

cd "$(dirname "$0")/.."

status=0
run() {
  "$@" || status=1
}

run nix develop --command find . -name "*.nix" -not -path "./.git/*" -not -name result -exec nixfmt --check {} +
run nix flake check --no-build
for attr in \
  homeConfigurations.desktop.activationPackage \
  homeConfigurations.laptop.activationPackage \
  nixosConfigurations.desktop.config.system.build.toplevel \
  nixosConfigurations.laptop.config.system.build.toplevel; do
  run nix eval --raw ".#$attr.drvPath"
done
run nix develop --command deadnix --exclude result
run nix develop --command statix check

exit "$status"
