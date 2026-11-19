{ nixpkgs, nixpkgs-unstable, pkgs, ... }: {
  system.stateVersion = "23.05";
  # Enable using the same nixpkgs commit in the imperative tools
  nix.registry = {
    nixpkgs.flake = nixpkgs;
    nixpkgs-unstable.flake = nixpkgs-unstable;
  };
  # Nix >= 2.35 links its own mimalloc, which clashes with the system-wide
  # graphene-hardened allocator (see ../common/hardening.nix): malloc/free end
  # up split between the two and Nix aborts with
  # "fatal allocator error: invalid free".
  # See https://github.com/NixOS/nix/issues/16492
  # TODO: Go back to pkgs.nixVersions.stable once the two can coexist.
  nix.package =
    (pkgs.nixVersions.nixComponents_2_35.overrideScope (
      _final: prev: {
        nix-cli = prev.nix-cli.override { withMimalloc = false; };
      }
    )).nix-everything;
  nix.extraOptions = "experimental-features = nix-command flakes";
}
