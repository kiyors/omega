{
  description = "A high-performance terminal session and workspace navigator";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    crucible = {
      url = "github:kiyors/crucible";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Must match `channel` in rust-toolchain.toml.
    rust-manifest = {
      url = "https://static.rust-lang.org/dist/channel-rust-1.99.0.toml";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      crucible,
      rust-manifest,
    }:
    let
      forEachSupportedSystem = crucible.lib.forAllSystems;
    in
    {
      overlays.default = final: prev: {
        rustToolchain = crucible.lib.${prev.stdenv.hostPlatform.system}.rust.fromToolchainFile {
          file = ./rust-toolchain.toml;
          manifest = rust-manifest;
        };
      };

      # Delegates derivation (buildRustPackage with pname = "omega") to ./nix/package.nix
      packages = forEachSupportedSystem (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ self.overlays.default ];
          };
        in
        {
          default = pkgs.callPackage ./nix/package.nix {
            rustPlatform = pkgs.rustToolchain.rustPlatform;
          };
          omega = pkgs.callPackage ./nix/package.nix {
            rustPlatform = pkgs.rustToolchain.rustPlatform;
          };
        }
      );

      # Delegates devShell to ./nix/devshell.nix
      devShells = forEachSupportedSystem (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ self.overlays.default ];
          };
        in
        {
          default = import ./nix/devshell.nix {
            inherit pkgs;
            crucibleLib = crucible.lib.${system};
            rustToolchain = pkgs.rustToolchain;
          };
        }
      );
    };
}
