# packages

Programs that nixpkgs does not have, as a flake. Each comes straight from its maker, and only releases signed with
the maker's key are taken (the key is kept next to the package).

| Package | What |
|---|---|
| `mister-download-manager` | [Mister Download Manager](https://misterdownloadmanager.com), the maker's own build |

    nix profile install github:reverie-os/packages#mister-download-manager
    nix profile upgrade --all

In a flake of your own:

    inputs.packages.url = "github:reverie-os/packages";
    # then packages.packages.${system}.mister-download-manager, or packages.overlays.default

This repository is a mirror of a directory of the reverie-os monorepo, which is private; changes are made there. CI here
looks for new releases every two hours, builds and starts them, and proposes them to the monorepo, which hands them
back into `main`.

To add one: a directory in `pkgs/` with `package.nix` and `update.json` (see the one that is there), then
`./update <name>`.

The files here are under the MIT license. The programs have licenses of their own.
