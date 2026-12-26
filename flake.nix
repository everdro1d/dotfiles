{
  description = "everdro1d's nix flake";
  # --- --- --- ---

  inputs = {

    # --- CORE ---

    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nixos.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-secrets = {
      url = "git+file:///etc/nixos/nix-secrets";
      inputs.nixpkgs.follows = "nixpkgs";
      flake = true;
    };

    # --- APPS ---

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
        nixpkgs.follows = "nixpkgs";
      };
    };

    # tmp: change back gazelle url when merged (subscribed)
    gazelle = {
      url = "github:everdro1d/gazelle-tui?ref=feature/home-manager-theme-options";
      inputs = {
        flake-utils.follows = "flake-utils";
        nixpkgs.follows = "nixpkgs";
      };
    };

    hyprpaper-randomizer = {
      url = "github:everdro1d/hyprpaper-randomizer";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    dro1d-anyrun-plugins = {
      url = "github:everdro1d/anyrun-plugins";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    notify-history-tui = {
      url = "github:everdro1d/notify-history-tui";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    neovim-dotfiles.url = "github:everdro1d/neovim-dotfiles";

    wuthering-grub2-themes = {
      url = "github:everdro1d/wuthering-grub2-themes-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-styles.url = "github:everdro1d/nix-styles";

    browserStartpage.url = "github:everdro1d/startpage";

  };

  # --- --- --- ---
  outputs = inputs: import ./outputs.nix inputs;
}
