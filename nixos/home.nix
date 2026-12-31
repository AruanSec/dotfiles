{ config, pkgs, username, ... }:

let
  # The repo must live here
  dotfiles = "${config.home.homeDirectory}/dotfiles/config";

  # Link to the real folder, not a read-only copy in the Nix store,
  # so edits apply without a rebuild and LazyVim can write lazy-lock.json
  link = name: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${name}";
in
{
  home.username = username;
  home.homeDirectory = "/home/${username}";

  # Leave this alone after the first switch
  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    alacritty
    waybar
    rofi
    neovim
    vim
    gcc
    gnumake
    unzip
    ripgrep
    fd
    fzf
    ripgrep
    nodejs
    wl-clipboard
    libreoffice-bin
  ];

  xdg.configFile = {
    "nvim".source = link "nvim";
    "alacritty".source = link "alacritty";
    "waybar".source = link "waybar";
    "hypr".source = link "hypr";
    "wofi".source = link "wofi";
  };
  
  programes.gh.enable = true;

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "AruanSec";
        email = "igodomigododevcenter@gmail.com";
      };
      init.defaultBranch = "main";
      core.editor = "nvim";
      pull.rebase = true;
      push.autoSetupRemote = true;
      alias = {
        st = "status -sb";
        lg = "log --oneline --graph --decorate --all";
      };
    };
    ignores = ["result" "result-*" ".direnv/" "*.swp"];
  };

  programs.home-manager.enable = true;
}
