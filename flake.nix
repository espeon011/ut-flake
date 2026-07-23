{
  inputs = {
    nixpkgs.url = "nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    flake-utils,
    rust-overlay,
  }:
    flake-utils.lib.eachDefaultSystem (
      system: let
        overlays = [(import rust-overlay)];
        pkgs = import nixpkgs {inherit system overlays;};

        rustPlatform = pkgs.makeRustPlatform {
          cargo = pkgs.rust-bin.stable.latest.minimal;
          rustc = pkgs.rust-bin.stable.latest.minimal;
        };

        ut = rustPlatform.buildRustPackage (finalAttrs: {
          pname = "ut";
          version = "v0.7.0";

          src = pkgs.fetchFromGitHub {
            owner = "ksdme";
            repo = "ut";
            tag = finalAttrs.version;
            hash = "sha256-jWI1IUHxKfx9FeTyxdorKk0nTrhqASHODlp3CbET0zk=";
          };

          cargoHash = "sha256-NsMtTEI5T7eRIFvmOpOpgIWAvmIVD/ojowarLyKiSCM=";

          checkFlags = [
            "--skip=tools::datetime::tests::test_in_and_to_timezone_combined"
            "--skip=tools::datetime::tests::test_in_timezone"
            "--skip=tools::datetime::tests::test_to_timezone_conversion"
          ];

          meta = {
            description = "A Rust based utilty toolbox for developers. Inspired from https://it-tools.tech";
            homepage = "https://github.com/ksdme/ut";
            license = pkgs.lib.licenses.mit;
            mainProgram = "ut";
            platforms = pkgs.lib.platforms.unix;
            maintainers = with pkgs.lib.maintainers; [
              ksdme
            ];
          };
        });
      in {
        packages = {
          inherit ut;
          default = ut;
        };
      }
    );
}
