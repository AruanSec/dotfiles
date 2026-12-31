# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, lib, inputs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

# --- Nix / Flakes ---
  nix.settings.experimental-features = ["nix-command" "flakes"];
  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixosimac"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Enable docker
  virtualisation.docker.enable = true;


  # Enable Tialscale Network
  services.tailscale.enable = true;

  # Set your time zone.
  time.timeZone = "America/St_Johns";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_CA.UTF-8";

  # Define Fonts
  fonts.packages = with pkgs; [
     nerd-fonts.jetbrains-mono
  ];

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the Budgie Desktop environment.
  services.xserver.displayManager.lightdm.enable = true;
  services.desktopManager.budgie.enable = true;
  environment.budgie.excludePackages = [
   pkgs.mate-terminal
  ];

  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # Use the WirePlumber session manager
    #wireplumber.enable = true;
  };

 # (pkgs.vscode.override { useVSCodeRipgrep = true; })

 # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Enable TMUX
  programs.tmux = {
    enable = true;
    terminal = "screen-256color";
    clock24 = true;
    historyLimit = 5000;
  };

# Create Hermes-Agent User
  users.users."devsecops" = {
        isNormalUser = true;
	description = "DevOps - SecOps";
	initialHashedPassword = "$6$tvsm5vrQwmvM3gbY$lF7LtEgxOp.IHuebHeeDc9ahO9S7ionNLp1BHj3408Z8efVwo7/xRp3OKTDElTjSapvrINekJb1mVt8a7x8a4.";

	extraGroups = [
	];

	packages = with pkgs; [
	 nodejs
	  ];
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."oronsw" = {
    isNormalUser = true;
    description = "oronsw";
    extraGroups = [ "networkmanager" "wheel" "docker" "podman" "kvm" ];
    packages = with pkgs; [
    ];
  };

  # Configure ZSH shell
  programs.zsh = {
    enable = true;

    # Optional Zsh features
    enableCompletion = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;

    # Oh My Zsh
    ohMyZsh = {
      enable = true;

      theme = "robbyrussell";
      plugins = ["git" "tmux" "eza"];
   };

    # Zsh aliases
    shellAliases = {
      ll = "ls -lah";
      la = "ls -A";
      cat = "bat";
      update = "sudo nixos-rebuild switch";
      upgrade = "sudo nixos-rebuild switch --upgrade";
    };

    histSize = 10000;

  };

  # Make Zsh the default shell for your user
  users.users.oronsw.shell = pkgs.zsh;
  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
   environment.systemPackages = with pkgs; [
     wget
     openssl
     curl
     obsidian
     vscodium libreoffice
     unzip
     git gh
     tailscale
     alacritty kitty
     glow
     bitwarden-cli
     bws
     jq cargo rustc docker-sbx
     zsh
     eza
     bat
     fzf
     quickemu
     neovim emacs
     oniux
     waybar
     mako
     grim slurp wl-clipboard
     hyprpaper hyprlock hypridle hyprshutdown
     gcc
     adwaita-icon-theme
     gnome-themes-extra
     thunar
     rofi
     swaybg
     tree
     lua-language-server
     alejandra
     nil
     nitch
   ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  programs.gnupg.agent = {
     enable = true;
     enableSSHSupport = true;
  };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "25.05"; # Did you read the comment?

}
