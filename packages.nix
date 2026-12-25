pkgs:

let
  inherit (pkgs) callPackage lib;

in {
  enroot = pkgs.pkgsMusl.callPackage ./pkgs/enroot {};

  ipdeny-zones = callPackage ./pkgs/ipdeny-zones {};

  nhc = callPackage ./pkgs/nhc {};

  redfishtool = callPackage ./pkgs/redfishtool {};

  slurm-spank-pyxis = callPackage ./pkgs/slurm-spank-pyxis {};

  ifupdown2 = callPackage ./pkgs/ifupdown2/package.nix {};

  # needed for ifupdown2
  bridge-utils = callPackage ./pkgs/bridge-utils/package.nix {};

  formats = pkgs.formats // {
    keyValueCustom = import ./pkgs/formater { inherit pkgs lib; };
  };
}

