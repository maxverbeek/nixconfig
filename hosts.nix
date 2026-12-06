{ my }:
let
  inherit (my.sources.nixpkgs) lib;
in
builtins.mapAttrs (
  name: hostModule:
  lib.nixosSystem {
    specialArgs = { inherit my; };
    modules = [
      hostModule
      {
        networking.hostName = lib.mkDefault name;
        nixpkgs.config.allowUnfree = true;
        nix.registry = {
          nixpkgs.flake = my.sources.nixpkgs;
          unstable.flake = my.sources.unstable;
        };
      }
    ];
  }
) my.modules.nixos.hosts
