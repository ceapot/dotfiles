{
  lib,
  pkgs,
  ...
}:
{
  imports = lib.imports [
    "common/alacritty"
    "common/fastfetch"
    "dev/fresh"
    "common/zen"
    "dev/git"
    "common/home"
    "dev/lazygit"
    "common/luciole"
    "common/noctalia"
    "common/ssh"
    "common/equibop"
    "dev/yazi"
    "common/fish"
    "common/atuin"
    "common/umbriel"
    "common/stylix"
    "common/theme"
    "dev/herdr"
    "dev/opencode"
    "dev/skills"
  ];

  home = {
    packages = with pkgs; [
      spotify
      kubectl
      helmfile
      kubernetes-helm
      fluxcd
      fluxcd-operator
      k9s
      talosctl
      chromium
      cursor-cli
    ];
  };

  home.stateVersion = "26.11";
}
