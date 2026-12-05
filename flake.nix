{
  description = "My NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-26.05";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    import-tree.url = "github:vic/import-tree";
    home-manager = {
      url = "github:nix-community/home-manager?ref=release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia.url = "github:noctalia-dev/noctalia/cachix";

    millennium = {
      url = "github:SteamClientHomebrew/Millennium/v3.6.3?dir=packages/nix";
      inputs.nixpkgs.follows = "nixpkgs";
      # The upstream source pin predates the 64-bit client build targets.
      inputs.millennium-src.follows = "millennium-src";
    };
    millennium-src = {
      url = "github:SteamClientHomebrew/Millennium/v3.6.3";
      flake = false;
    };

    abyssal-gtk-theme = {
      url = "github:rxyenv/abyssal-gtk-theme";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    iloader = {
      url = "github:nab138/iloader";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.home-manager.follows = "home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
