{ nixpkgs ? <nixpkgs>
, system ? builtins.currentSystem
} :

let
  handleTest = t: (import "${nixpkgs}/nixos/tests/make-test-python.nix") (import t);
  pkgs = (import nixpkgs) {
    overlays = [ (import ./default.nix) ];
    config = {
      allowUnfree = true;
    };
  };

  inherit (pkgs) lib;
  #nixosTests = import "${nixpkgs}/nixos/tests/all-tests.nix" {
  #  inherit pkgs system;
  #  callTest = t: pkgs.lib.hydraJob t.test;
  #};

in {
  # Evaluate overlay packages
  inherit (pkgs)
    enroot
    nhc
    target-isns
    ipdeny-zones
    ifupdown2
    bridge-utils
    slurm-spank-x11
    slurm-spank-stunnel
    slurm-spank-pyxis
    redfishtool;

    # beegfs-client = pkgs.linuxPackages.beegfs;

  # Tests
  tests = {
    infiniband = handleTest ./tests/infiniband.nix {};
    nfs-ganesha = handleTest ./tests/nfs-ganesha.nix {};
    banner = handleTest ./tests/banner.nix {};
    iscsi = handleTest ./tests/iscsi.nix {};
    isns = handleTest ./tests/isns.nix {};
    ifupdown2 = handleTest ./tests/ifupdown2.nix {};
    kea = handleTest ./tests/kea.nix {};
    networkmap = handleTest ./tests/networkmap.nix {};
    netinfra = handleTest ./tests/netinfra.nix {};
    machine-info = handleTest ./tests/machine-info.nix {};
    geoblocking = handleTest ./tests/geoblocking.nix {};
    sshCA = handleTest ./tests/sshCA.nix {};
    zfsAttrs = handleTest ./tests/zfs-attr.nix {};
    userInit = handleTest ./tests/userInit.nix {};
    macsec-psk  = handleTest ./tests/macsec-psk.nix {};
    hostapd-radius = handleTest ./tests/hostapd-radius.nix {};
    hostapd-vxlan = handleTest ./tests/hostapd-vxlan.nix {};
    vxlan = handleTest ./tests/vxlan.nix {};
    netboot = import ./tests/netboot.nix { inherit lib pkgs; };
    nfs-tls = handleTest ./tests/nfs-tls.nix { inherit lib pkgs; };
    nfs-ref = handleTest ./tests/nfs-ref.nix { inherit lib pkgs; };
    # slurm = handleTest ./tests/slurm.nix {};
  };

  upstreamTests = {
    inherit (pkgs.nixosTests)
      borgbackup
      influxdb
      moosefs
      redmine
      slurm
      telegraf;
      grafana = pkgs.nixosTests.grafana.basic;
  };

  tested = pkgs.releaseTools.aggregate {
    name = "tests";
    constituents = [
      "tests.nfs-ganesha"
      "tests.banner"
      "tests.sshCA"
      # "tests.networkmap"
      "tests.zfsAttrs"
      # essential upstream tests
      "upstreamTests.borgbackup"
      "upstreamTests.influxdb"
      "upstreamTests.grafana"
      "upstreamTests.moosefs"
      # disable until CVEs are resolved
      # "upstreamTests.redmine.mysql"
      # "upstreamTests.redmine.pgsql"
      "upstreamTests.slurm"
      "upstreamTests.telegraf"
    ];
  };
}
