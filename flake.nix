{
  description = "data-default development";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    # dpm packaged from Digital Asset's release bundle, pinned by hash.
    nix-dpm.url = "github:0xsend/nix-dpm";
    nix-dpm.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    { nixpkgs, nix-dpm, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
    in
    {
      devShells = nixpkgs.lib.genAttrs systems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ nix-dpm.overlays.default ];
          };
        in
        {
          # dpm installs the SDK of sdk-version in daml.yaml on the first
          # `dpm install`, and the SDK's damlc needs Java.
          default = pkgs.mkShell {
            packages = [
              pkgs.dpm
              pkgs.jdk21_headless
            ];
          };
        }
      );
    };
}
