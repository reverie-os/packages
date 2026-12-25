# packages

Programs that nixpkgs does not have, as a flake. Each comes straight from its maker, and only releases signed with
the maker's key are taken (the key is kept next to the package).

| Package | What |
|---|---|
| `mister-download-manager` | [Mister Download Manager](https://misterdownloadmanager.com), the maker's own build |

    nix profile install git+ssh://git@github.com/reverie-os/packages#mister-download-manager
    nix profile upgrade --all

This repository is a mirror of the directory `packages/` of the reverie-os monorepo; changes are made there. CI here
looks for new releases every two hours, builds and starts them, and proposes them to the monorepo, which hands them
back into `main`.

To add one: a directory in `pkgs/` with `package.nix` and `update.json` (see the one that is there), then
`./update <name>`.
