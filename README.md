# dragonfruit-nix

nix packaging for [dragonfruit](https://github.com/binbuf/dragonfruit).

the package is built on github actions for `x86_64-linux` and can be
published to the `dragonfruit` cachix cache. the source revision and nixpkgs
revision are pinned so the build does not follow upstream changes silently.

## nixos

add the flake input:

```nix
{
  inputs.dragonfruit-nix.url = "github:pxotitas/dragonfruit-nix";
}
```

then add the module to the host configuration:

```nix
{
  outputs = { self, nixpkgs, dragonfruit-nix, ... }: {
    nixosConfigurations.hostname = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        dragonfruit-nix.nixosModules.default
        ./configuration.nix
      ];
    };
  };
}
```

the module installs the package, registers the wayland session, and makes
its systemd user units available. it does not select the session or change
the display manager. keep an existing session available as a fallback.

## cachix

create a public cachix cache named `dragonfruit`, then add its auth token to
the repository as the `CACHIX_AUTH_TOKEN` actions secret. the workflow builds
on every push to `main` and publishes successful derivations when that
secret is configured.

add the cache's public substituter and signing key to the nixos
configuration after creating the cache:

```nix
{
  nix.settings.substituters = [
    "https://cache.nixos.org"
    "https://dragonfruit.cachix.org"
  ];

  nix.settings.trusted-public-keys = [
    # add the public key shown by cachix here
  ];
}
```

without the cachix substituter, nix may try to build the package locally.

## scope

- x86_64-linux only for now
- dragonfruit source is pinned in `package.nix`
- nixpkgs is pinned in `flake.nix`
- upstream's native-session installer is not used
- the package does not enable dragonfruit automatically or replace another desktop
