{ config, lib, pkgs, ...  }:

{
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

    extraConfig = ''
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

      # Kanagawa theme colors
      thm_bg="#272a36"
      thm_fg="#ddd8bb"
      thm_black="#16161d"
      thm_dark_gray="#2a2a37"
      thm_gray="#363644"
      thm_blue="#7c91c6"
      thm_purple="#9d7dbd"
      thm_red="#c84053"
      thm_green="#89a861"
      thm_orange="#ff9e3b"
      thm_brown="#ad9363"

      # Status bar settings
      set -g status "on"
      set -g status-bg "''${thm_bg}"
      set -g status-justify "left"
      set -g status-left-length "100"
      set -g status-right-length "100"

      # Messages
      set -g message-style "fg=''${thm_blue},bg=''${thm_gray},align=centre"
      set -g message-command-style "fg=''${thm_blue},bg=''${thm_gray},align=centre"

      # Panes
      set -g pane-border-style "fg=''${thm_gray}"
      set -g pane-active-border-style "fg=''${thm_blue}"

      # Windows
      set -g window-status-activity-style "fg=''${thm_fg},bg=''${thm_bg},none"
      set -g window-status-separator ""
      set -g window-status-style "fg=''${thm_fg},bg=''${thm_bg},none"

      # Statusline - current window
      set -g window-status-current-format "#[fg=''${thm_blue},bg=''${thm_bg}] #I: #[fg=''${thm_purple},bg=''${thm_bg}](✓) #[fg=''${thm_blue},bg=''${thm_bg}]#(echo '#{pane_current_path}' | rev | cut -d'/' -f-2 | rev) #[fg=''${thm_purple},bg=''${thm_bg}]"

      # Statusline - other windows
      set -g window-status-format "#[fg=''${thm_blue},bg=''${thm_bg}] #I: #[fg=''${thm_fg},bg=''${thm_bg}]#W"

      # Statusline - right side
      set -g status-right "#[fg=''${thm_blue},bg=''${thm_bg},nobold,nounderscore,noitalics]#[fg=''${thm_bg},bg=''${thm_blue},nobold,nounderscore,noitalics] #[fg=''${thm_fg},bg=''${thm_gray}] #W #{?client_prefix,#[fg=''${thm_purple}],#[fg=''${thm_blue}]}#[bg=''${thm_gray}]#{?client_prefix,#[bg=''${thm_purple}],#[bg=''${thm_blue}]}#[fg=''${thm_bg}] #[fg=''${thm_fg},bg=''${thm_gray}] #S "

      # Statusline - left side (empty)
      set -g status-left ""

      # Modes
      set -g clock-mode-colour "''${thm_blue}"
      set -g mode-style "fg=''${thm_blue} bg=''${thm_dark_gray} bold"

      # Plugin Config
      set -g @resurrect-strategy-nvim 'session'
      set -g @continuum-restore 'on'
      set -g @continuum-save-interval '10' # minutes
    '';
  };
}
