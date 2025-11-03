{
  hyprland.enable = true;
  git.enable = true;
  neovim.enable = true;
  firefox.enable = true;

  bash.shellAliases = {
    vim = "nvim";
    vi = "nvim";
    ":q" = "exit";
  };

  kitty = {
    enable = true;
    font = {
      name = "JetBrainsMono Nerd Font";
      size = 12;
    };
    themeFile = "SpaceGray_Eighties";

    settings = {
      confirm_os_window_close = 0;
      background_opacity = "0.85";
    };
  };
}
