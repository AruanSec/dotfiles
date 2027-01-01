{
  description = "Nix Hyprland Lua, iMac.";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    hyprland.url = "github:hyprwm/Hyprland/v0.55.0";

home-manager = {
     url = "github:nix-community/home-manager/release-26.11";
     inputs.nixpkgs.follows = "nixpkgs";
    };
  };

outputs = inputs@ { self, nixpkgs, hyprland, home-manager, ... }: {
    nixosConfigurations = {
      nixosimac = nixpkgs.lib.nixosSystem {
      	system = "x86_64-linux";

	specialArgs = { inherit inputs;  };

	modules = [
	    ./configuration.nix
    	    ./hardware-configuration.nix

	    home-manager.nixosModules.home-manager
	    {
		home-manager = {
		    useGlobalPkgs = true;
		    useUserPackages = true;

		    extraSpecialArgs = { inherit inputs;  };

   		    users.oronsw = import ./home.nix;
		};   
	    }
	];
      };
    };
  };
}



