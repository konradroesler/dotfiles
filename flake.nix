{
  description = "Konrad's flake";

  inputs = {
    nixpkgs.url = "github:NixOs/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Claude Desktop: Anthropic's official .deb repackaged for NixOS.
    claude-desktop = {
      url = "github:Beammzz/Claude-Nixos";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    home-manager,
    nixpkgs-unstable,
    ...
  } @ inputs: let
    inherit (nixpkgs.lib) nixosSystem;

    createNixosConfiguration = {
      system,
      username,
      hostname,
      modules ? [],
      includeHomeManager ? true,
    }: let
      pkgs-unstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
    in
      nixosSystem {
        inherit system;
        specialArgs = {
          inherit inputs pkgs-unstable system username hostname;
        };
        modules =
          [./hosts/${hostname}/configuration.nix]
          ++ nixpkgs.lib.optionals includeHomeManager [
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useUserPackages = true;
                # Share the system's pkgs (and its allowUnfree) instead of
                # evaluating a second nixpkgs for home-manager.
                useGlobalPkgs = true;
                extraSpecialArgs = {
                  inherit inputs pkgs-unstable username;
                };
                users.${username} = ./hosts/${hostname}/home.nix;
                backupFileExtension = "backup";
              };
            }
          ]
          ++ modules;
      };
  in {
    nixosConfigurations = {
      wayland = createNixosConfiguration {
        system = "x86_64-linux";
        username = "konrad";
        hostname = "wayland";
      };
    };

    formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.alejandra;
  };
}
