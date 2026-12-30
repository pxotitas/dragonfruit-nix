{
  description = "Dragonfruit desktop environment packaged for NixOS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/a9d6b39dfc2c455f2b4190c5ce618980f83d7c57";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      dragonfruit = pkgs.callPackage ./package.nix { };
    in
    {
      packages.${system} = {
        inherit dragonfruit;
        default = dragonfruit;
      };

      nixosModules.default = { pkgs, ... }:
        let
          package = self.packages.${pkgs.system}.dragonfruit;
        in
        {
          environment.systemPackages = [ package pkgs.xwayland ];
          services.displayManager.sessionPackages = [ package ];
          systemd.user.packages = [ package ];
        };
    };
}
