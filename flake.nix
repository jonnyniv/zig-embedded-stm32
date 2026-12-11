{
  description = "Basic zig flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    zls-flake = {
      url = "github:zigtools/zls?ref=0.17.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zig2nix = {
      url = "github:Cloudef/zig2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      zls-flake,
      zig2nix,
      ...
    }:
    let
      supportedSystems = [ "x86_64-linux" ];
      forAllSystems =
        f:
        let
          perSystem = nixpkgs.lib.genAttrs supportedSystems f;
          firstSystem = perSystem.${builtins.head supportedSystems};
        in
        nixpkgs.lib.mapAttrs (
          name: _: nixpkgs.lib.genAttrs supportedSystems (system: perSystem.${system}.${name})
        ) firstSystem;
    in
    forAllSystems (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        zls = zls-flake.packages.${system}.zls;
        env = zig2nix.zig-env.${system} {
          zig = zig2nix.packages.${system}.zig-0_17_0;
          zls = zls;
        };

      in
      {
        formatter = pkgs.nixfmt-tree;
        devShells.default = env.mkShell {
          nativeBuildInputs = with env.pkgs; [
            picocom
            renode
            gcc-arm-embedded
          ];
        };
      }
    );
}
