{
  flake.modules.nixos.profile-workstation = { pkgs, ... }: {
    programs.nix-ld.enable = true;

    virtualisation.podman.enable = true;
    users.users.aman = {
      autoSubUidGidRange = true;
      packages = [ pkgs.podman-compose ];
    };
  };
}
