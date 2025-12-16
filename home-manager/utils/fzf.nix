{ ... }:

{
  programs.fzf = {
    enable = true;

    defaultOptions = [
      "--height=70%"
      "--layout=reverse"
      "--border"
      "--info inline"
    ];

    tmux = {
      enableShellIntegration = true;
    };

    fileWidgetOptions = [
      "--preview=\"test -f {} && bat {} || ls -lFaG --color=always {} | cut -d':' -f2 | cut -d' ' -f2\""
    ];

    changeDirWidgetOptions = [
      "--preview=\"test -d {} && ls -lFaG --color=always {} | cut -d':' -f2 | cut -d' ' -f2\" || bat {}"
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
