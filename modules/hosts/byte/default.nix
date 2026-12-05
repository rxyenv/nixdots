{ config, inputs, lib, ... }:

let
  commonModules = lib.filterAttrs (name: _: !(lib.hasPrefix "profile-" name)) config.flake.modules.nixos;
in

{
  flake.packages.x86_64-linux.default =
    config.flake.nixosConfigurations.byte.config.system.build.toplevel;

  flake.nixosConfigurations.byte = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    specialArgs = { inherit inputs; };

    modules = [
      ./_hardware-configuration.nix
      config.flake.modules.nixos.profile-amd
      config.flake.modules.nixos.profile-gaming
      config.flake.modules.nixos.profile-workstation
      inputs.home-manager.nixosModules.home-manager

      ({ pkgs, ... }: {
        hardware.graphics.extraPackages = with pkgs; [
          libvdpau-va-gl
        ];

        hardware.i2c.enable = true;
        hardware.amdgpu.overdrive.enable = true;

        boot.kernelParams = [
          "acpi_enforce_resources=lax"
          "amdgpu.ppfeaturemask=0xffffffff"
        ];

        environment.systemPackages = with pkgs; [ openrgb ];
      })

      {
        networking.hostName = "byte";
        system.stateVersion = "26.05";

        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "bkp";
          extraSpecialArgs = { inherit inputs; };
          users.aman.imports = builtins.attrValues config.flake.modules.homeManager;
        };
      }
    ]
    ++ builtins.attrValues commonModules;
  };
}
