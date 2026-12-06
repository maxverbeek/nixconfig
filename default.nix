let
  my = {
    sources = import ./.tack;
    meta = import ./meta.nix { inherit my; };
    secrets = import ./secrets;
    lib = import ./lib.nix { inherit my; };
    modules = import ./modules.nix { inherit my; };
    pkgs = import ./packages.nix { inherit my; };
    hosts = import ./hosts.nix { inherit my; };
  };
in
my
