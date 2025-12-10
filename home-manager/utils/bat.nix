{ ... }:
{
  programs.bat = {
    enable = true;
    config = {
      theme = "ansi";
      color = "always";
      style = "numbers";
    };
  };
}