{
  flake.modules.homeManager.packages =
    { pkgs, ... }:
    let
      bdcli = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
        pname = "bdcli";
        version = "1.0.0";

        src = pkgs.fetchurl {
          url = "https://github.com/BetterDiscord/cli/releases/download/v${finalAttrs.version}/bdcli_${finalAttrs.version}_linux_amd64.tar.gz";
          hash = "sha256-3wqX9kvkKr7Tu1NMd3AgfKePeeX4Lq62An8svUbg30Q=";
        };
        sourceRoot = ".";

        installPhase = ''
          runHook preInstall
          install -Dm755 bdcli "$out/bin/bdcli"
          runHook postInstall
        '';

        meta = {
          mainProgram = "bdcli";
          platforms = [ "x86_64-linux" ];
        };
      });

      betterDiscordAsar = pkgs.fetchurl {
        url = "https://github.com/BetterDiscord/BetterDiscord/releases/download/v1.14.5/betterdiscord.asar";
        hash = "sha256-JXbysdyzv1/ceaXvE3oHdUOqmqD/zYM36MJ7gmD8SfM=";
      };

      discordWithBetterDiscord = pkgs.discord.overrideAttrs (previousAttrs: {
        postInstall = (previousAttrs.postInstall or "") + ''

          # Use the BetterDiscord CLI's app.asar injection layout at build time.
          resources="$out/opt/Discord/resources"
          mv "$resources/app.asar" "$resources/betterdiscord.app.asar"
          mkdir "$resources/app"
          cat > "$resources/app/package.json" <<'EOF'
          {"main":"index.js"}
          EOF
          cat > "$resources/app/index.js" <<'EOF'
          try {
            require("${betterDiscordAsar}");
          } catch (error) {
            console.error("Failed to load BetterDiscord:", error);
          }
          module.exports = require("../betterdiscord.app.asar");
          EOF
        '';
      });

      writer = pkgs.stdenv.mkDerivation {
        pname = "writer";
        version = "0.1.0-unstable-2026-08-16";

        src = pkgs.fetchFromGitHub {
          owner = "rxyenv";
          repo = "writer";
          rev = "ecc4568";
          hash = "sha256-4L/uWobT7ZTJWqJR/RgbMOz8/L36I5J8cEya2GrqPPY=";
        };

        nativeBuildInputs = with pkgs.qt6Packages; [
          qmake
          wrapQtAppsHook
        ];

        buildInputs = with pkgs.qt6Packages; [
          qtbase
          qtdeclarative
        ];

        installPhase = ''
          install -Dm755 writer "$out/bin/writer"
          install -Dm644 "$src/LICENSE" "$out/share/licenses/writer/LICENSE"
          install -Dm644 "$src/fonts/OFL.txt" "$out/share/licenses/writer/OFL.txt"
          install -d "$out/share/fonts/truetype/iA-Writer-Mono"
          install -m644 fonts/*.ttf "$out/share/fonts/truetype/iA-Writer-Mono/"
          install -Dm644 pkgbuild/writer.svg \
            "$out/share/icons/hicolor/scalable/apps/writer.svg"
          install -Dm644 pkgbuild/writer.desktop \
            "$out/share/applications/writer.desktop"
        '';

        meta = {
          description = "Dead-simple Markdown writing app built with Qt Quick";
          homepage = "https://github.com/rxyenv/writer";
          license = pkgs.lib.licenses.mit;
          mainProgram = "writer";
          platforms = pkgs.lib.platforms.linux;
        };
      };

      kdenlive = pkgs.symlinkJoin {
        name = "kdenlive-${pkgs.kdePackages.kdenlive.version}";
        paths = [ pkgs.kdePackages.kdenlive ];
        nativeBuildInputs = [ pkgs.makeWrapper ];

        postBuild = ''
          wrapProgram "$out/bin/kdenlive" \
            --unset QT_QPA_PLATFORMTHEME
        '';
      };
    in
    {
      home.packages = [
        writer
        kdenlive
      ]
      ++ (with pkgs; [
        # CLI utilities
        bat
        btop
        fd
        grc
        jq
        localsend
        nil
        nixd
        nixfmt
        ripgrep
        nodejs
        github-cli
        heroic
        mangohud
        mangojuice
        vkbasalt
        mpv
        mpvpaper
        gpu-screen-recorder
        dust
        duf
        tealdeer
        just
        p7zip
        rsync
        socat
        psmisc
        wl-clipboard
        yazi

        # Python
        uv

        # Rust
        rustup
        cargo-nextest
        cargo-watch
        cargo-audit
        cargo-deny

        # Flutter
        flutter
        android-tools

        # AI
        opencode

        # Security
        proton-pass-cli
        tor-browser

        # Files
        udiskie
        nautilus
        ffmpegthumbnailer
        poppler-utils

        # Theming
        qgnomeplatform-qt6
        nwg-look

        # Editors
        vscode

        # Desktop
        ghidra
        glib
        loupe
        discordWithBetterDiscord
        bdcli
        telegram-desktop
        spotiflac
        anydesk
        qbittorrent
        (
          (wrapOBS.override {
            obs-studio = obs-studio.override { cudaSupport = true; };
          })
          {
            plugins = with obs-studio-plugins; [
              wlrobs
              obs-vkcapture
              obs-pipewire-audio-capture
              obs-gstreamer
              obs-backgroundremoval
            ];
          }
        )

      ]);
    };
}
