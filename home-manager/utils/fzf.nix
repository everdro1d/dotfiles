{ ... }:

{
  programs.fzf = {
    enable = true;
    enableBashIntegration = true;

    defaultOptions = [
      "--height=50%"
      "--border=\"rounded\""
      "--info inline"
    ];

    colors = {
      fg = "#ddd8bb";
      bg = "#1f1f28";
      hl = "#7fb4c9";

      "fg+" = "#e6c284";
      "bg+" = "#2a2a37";
      "hl+" = "#97d6ef";

      info = "#54546d";
      prompt = "#ff9d3c";
      pointer = "#ff9d3c";

      marker = "#8fa7cc";
      spinner = "#ff9d3c";
      header = "#957fb8";
    };
  };
}