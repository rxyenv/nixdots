{
  systems = [ "x86_64-linux" ];

  perSystem = { pkgs, ... }: {
    devShells = {
      rust = pkgs.mkShell {
        nativeBuildInputs = with pkgs; [
          cargo
          clippy
          pkg-config
          rust-analyzer
          rustc
          rustfmt
        ];
        buildInputs = [ pkgs.openssl ];
      };

      backend = pkgs.mkShell {
        packages = with pkgs; [
          curl
          jq
          nodejs
          postgresql
          python3
          uv
        ];
      };
    };
  };
}
