{ ... }:
{
  imports = [
    ../common.nix
    ./hardware-configuration.nix
    ./nvidia.nix
  ];
}
