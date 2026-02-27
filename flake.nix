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
          export PATH="$GOPATH/bin:$PATH"
          echo "rclone dev shell — $(go version)"
        '';
      };
    };
}
