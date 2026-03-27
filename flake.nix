{
  description = "Zellij plugins packaged for Nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    crane.url = "github:ipetkov/crane";

    flake-parts.url = "github:hercules-ci/flake-parts";

    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      crane,
      flake-parts,
      rust-overlay,
      ...
    }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        flake-parts.flakeModules.easyOverlay
      ];

      perSystem =
        {
          config,
          self',
          system,
          ...
        }:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ rust-overlay.overlays.default ];
          };

          # NB: we don't need to overlay our custom toolchain for the *entire*
          # pkgs (which would require rebuidling anything else which uses rust).
          # Instead, we just want to update the scope that crane will use by appending
          # our specific toolchain there.
          craneLib = (crane.mkLib pkgs).overrideToolchain (
            p:
            p.rust-bin.stable.latest.default.override {
              targets = [ "wasm32-wasip1" ];
            }
          );

          plugin = fn: pkgs.callPackage fn { inherit craneLib; };

          zellij-autolock = plugin ./plugins/autolock.nix;
        in
        {
          packages = {
            inherit zellij-autolock;
          };

          overlayAttrs = {
            inherit (config.packages) zellij-autolock;
          };

          devShells.default = craneLib.devShell {
            # Inherit inputs from checks.
            checks = self'.checks.${system};

            # Extra inputs can be added here; cargo and rustc are provided by default
            # from the toolchain that was specified earlier.
            packages = [ ];
          };
        };

      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
    };
}
