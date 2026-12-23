{ ... }:
{
  imports = [
    ../common.nix
    ./hardware-configuration.nix
  ];

  services.twingate.enable = true;
}
