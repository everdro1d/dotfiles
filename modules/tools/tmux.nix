{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mapAttrs mkEnableOption;
  inherit (config.nix-styles) colors;

  cfg = config.dro1dSystems.tools.tmux;
  users = config.dro1dSystems.system.users.users;
in
{
  options.dro1dSystems.tools.tmux.enable = mkEnableOption "Enable tmux and tmuxinator.";

  config = mkIf cfg.enable {
    environment = {
      systemPackages = with pkgs; [
        tmux
        tmuxinator
      ];

      shellAliases = {
        "t" = "tmux";
        "ta" = "tmux attach -t";
        "tk" = "tmux kill-session -t";
        "tls" = "tmux list-sessions";
        "mux" = "tmuxinator";
      };
    };

    home-manager.users = mapAttrs (_username: _u: {
      programs.tmux = {
        enable = true;
        clock24 = true;
        baseIndex = 1;

        terminal = "tmux-256color";
        historyLimit = 10000;
        escapeTime = 0;

        aggressiveResize = true;
        disableConfirmationPrompt = true;
        focusEvents = true;

        keyMode = "vi";
        mouse = true;

        prefix = "C-a";

        plugins = with pkgs.tmuxPlugins; [
          resurrect
          continuum
        ];

        extraConfig =
          let
            active-fg =
              if config.nix-styles.isDark then colors.hex.active-tab-foreground else colors.hex.color4;
          in
          ''
            # Allow all colors for terminal
            set -ga terminal-overrides ",*:RGB"

            # Enable clipboard mgmt
            set -g set-clipboard on

            # Sensible options
            set -g display-time 4000
            set -g status-interval 5

            # Better split commands
            bind | split-window -h -c "#{pane_current_path}"
            bind - split-window -v -c "#{pane_current_path}"

            # Vim-style pane navigation (enabled by home-manager "vi" keyMode)

            # Alt+Arrow Keys to switch panes without prefix
            bind -n M-Left select-pane -L
            bind -n M-Down select-pane -D
            bind -n M-Up select-pane -U
            bind -n M-Right select-pane -R

            # Alt+number to select window
            bind -n M-1 select-window -t 1
            bind -n M-2 select-window -t 2
            bind -n M-3 select-window -t 3
            bind -n M-4 select-window -t 4
            bind -n M-5 select-window -t 5
            bind -n M-6 select-window -t 6
            bind -n M-7 select-window -t 7
            bind -n M-8 select-window -t 8
            bind -n M-9 select-window -t 9

            # Easier and faster switching between next/prev window
            bind C-p previous-window
            bind C-n next-window

            # Vim-like copy/paste
            bind-key v copy-mode
            bind-key -T copy-mode-vi Escape send-keys -X cancel
            bind-key -T copy-mode-vi v send-keys -X begin-selection
            bind-key -T copy-mode-vi C-v send-keys -X begin-selection \; send-keys -X rectangle-toggle
            bind-key -T copy-mode-vi V send-keys -X select-line
            bind-key -T copy-mode-vi y send-keys -X copy-selection-and-cancel
            unbind -T copy-mode-vi MouseDragEnd1Pane

            unbind r
            bind r source-file $HOME/.config/tmux/tmux.conf \; display-message "Config Reloaded"

            unbind Q
            bind Q confirm-before -p "exit session #S? (y/n)" "run-shell \"tmuxinator stop\""

            # Status bar settings
            set -g status "on"
            set -g status-bg "${colors.hex.background}"
            set -g status-justify "left"
            set -g status-left-length "100"
            set -g status-right-length "100"

            # Messages
            set -g message-style "fg=${colors.hex.color4},bg=${colors.hex.background},align=centre"
            set -g message-command-style "fg=${colors.hex.color4},bg=${colors.hex.background},align=centre"

            # Panes
            set -g pane-border-style "fg=${colors.hex.inactive-tab-background}"
            set -g pane-active-border-style "fg=${colors.hex.active-tab-background}"

            # Windows
            set -g window-status-activity-style "fg=${colors.hex.foreground},bg=${colors.hex.background},none"
            set -g window-status-separator ""
            set -g window-status-style "fg=${colors.hex.foreground},bg=${colors.hex.background},none"
            # define default tab colors (overwritten by format below), and disable the default underscore option tmux +3.8
            set -g window-status-current-style "fg=${colors.hex.foreground},bg=${colors.hex.active-tab-background},nounderscore"

            # Statusline - current window
            set -g window-status-current-format "#[fg=${colors.hex.color4},bg=${colors.hex.active-tab-background}]#I: #[fg=${colors.hex.color1},bg=${colors.hex.active-tab-background}](✓) #[fg=${active-fg},bg=${colors.hex.active-tab-background}]#(echo '#{pane_current_path}' | rev | cut -d'/' -f-2 | rev) "

            # Statusline - other windows
            set -g window-status-format "#[fg=${colors.hex.color4},bg=${colors.hex.inactive-tab-background}]#I: #[fg=${colors.hex.inactive-tab-foreground},bg=${colors.hex.inactive-tab-background}]#W "

            # Statusline - right side
            # --- BLOCKS ---     # prefix active space (color block one)     # active window text block                                                                                         # space (color block 2)                                                               # active session text block
            set -g status-right "#{?client_prefix,#[bg=${colors.hex.color4}],#[bg=${colors.hex.selection-background}]} #[fg=${colors.hex.foreground},bg=${colors.hex.active-tab-background}] #W #{?client_prefix,#[bg=${colors.hex.color4}],#[bg=${colors.hex.selection-background}]} #[fg=${colors.hex.foreground},bg=${colors.hex.active-tab-background}] #S "

            # Statusline - left side (empty)
            set -g status-left ""

            # Modes
            set -g clock-mode-colour "${colors.hex.color4}"
            set -g mode-style "fg=${colors.hex.selection-foreground} bg=${colors.hex.selection-background} bold"

            # Plugin Config
            set -g @resurrect-strategy-nvim 'session'
            set -g @continuum-restore 'on'
            set -g @continuum-save-interval '10' # minutes
          '';
      };
    }) users;
  };
}
