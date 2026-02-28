{
  description = "rclone development shell";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          pkgs.go          # go 1.25.x — matches go.mod "go 1.25.0"
          pkgs.gotools     # goimports, godoc, etc
          pkgs.golangci-lint
          pkgs.git
          pkgs.pkg-config
          pkgs.fuse
          pkgs.fuse3
          pkgs.makeWrapper
        ];

        # needed so cgo can find fuse headers (for the mount backend)
        CGO_ENABLED = "1";

        shellHook = ''
          export GOPATH="''${GOPATH:-$HOME/go}"
          # Project root first so the locally-built rclone is found immediately
          export PATH="$PWD:$GOPATH/bin:$PATH"

          # Build rclone if missing or sources are newer than the binary
          if [ ! -f "$PWD/rclone" ] || [ "$PWD/rclone" -ot "$PWD/go.mod" ]; then
            echo "Building rclone..."
            go build -o "$PWD/rclone" . && echo "Built rclone ok"
          fi

          echo "rclone dev shell — $(go version)"
          echo "rclone binary: $(which rclone 2>/dev/null || echo 'not found')"
        '';
      };
    };
}
