{ pkgs, ... }:

{
  # System-level Hyprland: session file, portals, polkit
  programs.hyprland.enable = true;

  fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  environment.systemPackages = [ pkgs.git ];

  services.greetd = {
  enable = true;
  settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd start-hyprland";
      user = "greeter";
    };
  };
}
