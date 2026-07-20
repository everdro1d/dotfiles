{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # basic util programs ---
    jq

    # advanced utils & tools ---
    libsecret

    # gui tools ---
    jetbrains.idea

    # tui tools ---
    clipse #clipboard manager
    bluetui #bluetooth
    xplr #file explorer

    # background tools ---
    libnotify
    acpi

    # code libs ---
    # prefer dev shells
  ];
}
