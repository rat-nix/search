{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    search = {
      url = "github:NuschtOS/search";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };
    srsran.url = "github:rat-nix/srsran.nix";
    open5gs.url = "github:rat-nix/open5gs.nix";
    #free5gc.url = "github:rat-nix/free5gc.nix";
    ueransim.url = "github:rat-nix/ueransim.nix";
  };

  outputs =
    {
      self,
      nixpkgs,
      search,
      srsran,
      open5gs,
      #free5gc,
      ueransim,
      ...
    }@inputs:
    let
      inherit (nixpkgs) lib;
      defaultSystems = [
        "x86_64-linux"
        "x86_64-darwin"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      eachDefaultSystem = lib.genAttrs defaultSystems;
    in
    {
      packages = eachDefaultSystem (
        system:
        let
          pkgs = (import nixpkgs) { inherit system; };
        in
        {
          default = search.packages.${system}.mkMultiSearch {
            title = "rat.nix Modules Search";
            baseHref = "/search/";
            scopes = [
              {
                modules = [
                  srsran.nixosModules.default
                  {
                    _module.args = {
                      inherit pkgs;
                    };
                  }
                ];
                name = "srsRAN.nix";
                urlPrefix = "https://github.com/rat-nix/ueransim.nix/blob/main/";
              }
              {
                modules = [
                  open5gs.nixosModules.default
                  {
                    _module.args = {
                      inherit pkgs;
                    };
                  }
                ];
                name = "Open5GS.nix";
                urlPrefix = "https://github.com/rat-nix/open5gs.nix/blob/main/";
              }
              #{
              #  modules = [
              #    free5gc.nixosModules.default
              #    {
              #      _module.args = {
              #        inherit pkgs;
              #      };
              #    }
              #  ];
              #  name = "free5GC.nix";
              #  urlPrefix = "https://github.com/rat-nix/free5gc.nix/blob/main/";
              #}
              {
                modules = [
                  ueransim.nixosModules.default
                  {
                    _module.args = {
                      inherit pkgs;
                    };
                  }
                ];
                name = "ueransim.nix";
                urlPrefix = "https://github.com/rat-nix/ueransim.nix/blob/main/";
              }
            ];
          };
        }
      );

      formatter = eachDefaultSystem (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
