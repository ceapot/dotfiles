{
  description = "ceapot nixos configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    umbriel = {
      url = "github:noctalia-dev/umbriel";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    skills = {
      url = "github:ceapot/skills";
      flake = false;
    };
  };

  outputs =
    inputs:
    import ./bootstrap inputs {
      x86_64-linux = {
        homes.desktop = ./homes/desktop;
        hosts.desktop = ./hosts/desktop;
        homes.laptop = ./homes/laptop;
        hosts.laptop = ./hosts/laptop;
      };
    };
}
