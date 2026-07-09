{
  description = "everdro1d's nix flake";
  # --- --- --- ---

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nixos.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprdynamicmonitors = {
      url = "github:fiffeek/hyprdynamicmonitors";
      inputs = {
        flake-utils.follows = "flake-utils";
        nixpkgs.follows = "nixpkgs";
      };
    };

    hyprmon-templates = {
      url = "github:everdro1d/tiny-projects?ref=hyprmon-templates";
      inputs = {
        flake-utils.follows = "flake-utils";
        nixpkgs.follows = "nixpkgs";
      };
    };

    gazelle = {
      url = "github:Zeus-Deus/gazelle-tui";
      inputs = {
        flake-utils.follows = "flake-utils";
        nixpkgs.follows = "nixpkgs";
      };
    };

    hyprpaper-randomizer = {
      url = "github:everdro1d/hyprpaper-randomizer";
      inputs = {
        flake-utils.follows = "flake-utils";
        nixpkgs.follows = "nixpkgs";
      };
    };

    dro1d-anyrun-plugins = {
      url = "github:everdro1d/anyrun-plugins";
      inputs = {
        flake-utils.follows = "flake-utils";
        nixpkgs.follows = "nixpkgs";
      };
    };

    notify-history-tui = {
      url = "github:everdro1d/notify-history-tui";
      inputs = {
        flake-utils.follows = "flake-utils";
        nixpkgs.follows = "nixpkgs";
      };
    };

    neovim-dotfiles.url = "github:everdro1d/neovim-dotfiles";

    wuthering-grub2-themes = {
      url = "github:everdro1d/wuthering-grub2-themes-nix";
      inputs = {
        flake-utils.follows = "flake-utils";
        nixpkgs.follows = "nixpkgs";
      };
    };

    nix-styles.url = "github:everdro1d/nix-styles";

  };

  # --- --- --- ---
  outputs = inputs: import ./flake-outputs.nix inputs;
}
