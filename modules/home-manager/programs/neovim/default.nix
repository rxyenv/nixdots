{
  flake.modules.homeManager.neovim =
    { config, pkgs, lib, ... }:
    let
      lockfile = ./config/lazy-lock.json;
      vendoredFiles = lib.remove lockfile (lib.filesystem.listFilesRecursive ./config);
      relPath = file: lib.removePrefix (toString ./config + "/") (toString file);
      configFileEntries = lib.listToAttrs (
        map (file: {
          name = "nvim/${relPath file}";
          value.source = file;
        }) vendoredFiles
      );
    in
    {
      home.packages = with pkgs; [
        neovim
        lazygit
        unzip
        gcc
      ];

      xdg.configFile = configFileEntries // {
        # Lazy writes plugin pins here when installing or updating plugins.
        "nvim/lazy-lock.json".source = config.lib.file.mkOutOfStoreSymlink
          "${config.home.homeDirectory}/nixdots/modules/home-manager/programs/neovim/config/lazy-lock.json";
      };
    }
;
}
