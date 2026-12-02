{ inputs, ... }:
{
  flake.modules.nixos.profile-gaming =
    { pkgs, ... }:

    let
      protonGeVersion = "GE-Proton11-16";
      protonGe = pkgs.proton-ge-bin.overrideAttrs {
        version = protonGeVersion;
        src = pkgs.fetchzip {
          url = "https://github.com/GloriousEggroll/proton-ge-custom/releases/download/${protonGeVersion}/${protonGeVersion}-x86_64.tar.gz";
          hash = "sha256-AIv3wdmorDzC0usW8A2slIDKfGvUGHWm1w0TmFEudWo=";
        };
      };
    in
    {
      nixpkgs.overlays = [ inputs.millennium.overlays.default ];

      programs.steam = {
        enable = true;
        package = pkgs.millennium-steam;
        extraCompatPackages = [ protonGe ];
        gamescopeSession.enable = true;
      };

      programs.gamescope.enable = true;

      programs.gamemode.enable = true;

      # GUI control for AMD GPU + CPU (OC, fan curves, power profiles)
      programs.corectrl.enable = true;

      # Steam controllers, Steam Deck dock, etc.
      hardware.steam-hardware.enable = true;

      # Keep CPU at max frequency — no power saving on a gaming rig
      powerManagement.cpuFreqGovernor = "performance";

      # Spread hardware IRQs across all cores
      services.irqbalance.enable = true;

      boot.kernel.sysctl = {
        "vm.swappiness" = 10;
        "kernel.split_lock_mitigate" = 0;
      };
    };
}
