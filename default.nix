# Every directory in pkgs/ is a package.
pkgs:
builtins.mapAttrs (name: _: pkgs.callPackage (./pkgs + "/${name}/package.nix") { }) (builtins.readDir ./pkgs)
