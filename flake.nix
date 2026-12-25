{
  description = "Programs that nixpkgs does not have, straight from their makers and updated by themselves";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      lib = nixpkgs.lib;
      forAll = f: lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (s: f nixpkgs.legacyPackages.${s});
      all = import ./.;
    in {
      packages = forAll all;
      # Building one also runs its own check.
      checks = forAll all;
      overlays.default = final: _: all final;
      # For the update script: what it is started with.
      devShells = forAll (pkgs: { default = pkgs.mkShellNoCC { packages = with pkgs; [ python3 gnupg git ]; }; });
    };
}
