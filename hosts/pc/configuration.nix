{
  flake,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    flake.nixosModules.theme
    flake.nixosModules."chinese-input"
    flake.nixosModules.keyboard
    flake.nixosModules.niri
    flake.nixosModules.dms
    flake.nixosModules.git
    flake.nixosModules.helix
    flake.nixosModules.bash
    flake.nixosModules.bazel
    flake.nixosModules.worktree-pool
    flake.nixosModules."home-manager"
    flake.nixosModules."1password"
    flake.nixosModules.node
    flake.nixosModules.alacritty
    flake.nixosModules.docker
    flake.nixosModules.limine
    flake.nixosModules.tmux
    flake.nixosModules.zellij
    flake.nixosModules.yazi
    flake.nixosModules.firefox
    flake.nixosModules.obsidian
    flake.nixosModules."proton-vpn"
    flake.nixosModules.signal
    flake.nixosModules.wechat
    flake.nixosModules.calibre
    flake.nixosModules.opencode
    flake.nixosModules.claude-code
    flake.nixosModules.matt-pocock-skills
    flake.nixosModules.marketing-skills
    flake.nixosModules.agent-writing
    flake.nixosModules.design-skills
    flake.nixosModules.codex
    flake.nixosModules.chatgpt
    flake.nixosModules.pi
    flake.nixosModules."spotify-player"
    flake.nixosModules.sudo
    flake.nixosModules.nix-maintenance
    flake.nixosModules.fastfetch
    flake.nixosModules.qmd
    flake.nixosModules.dev-tools
  ];

  custom.bash.flakeDir = "~/myNixOS";

  custom.codex.trustedProjectsRelativeToHome = [
    "myNixOS"
    "Projects/bazel-repo"
    "Projects/ai-plugins"
  ];

  home-manager.users.tacascer.programs.niri.settings.outputs = {
    "DP-1".position = {
      x = 0;
      y = 0;
    };
    "DP-2" = {
      mode = {
        width = 2560;
        height = 1440;
        refresh = 164.835;
      };
      position = {
        x = 2560;
        y = 0;
      };
    };
    "HDMI-A-1" = {
      position = {
        x = 5120;
        y = 0;
      };
      mode = {
        width = 3840;
        height = 2160;
        refresh = 60.0;
      };
    };
  };

  custom.sudo.username = "tacascer";

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  custom.limine.extraEntries = ''
    /Windows
        protocol: efi
        path: guid(921ef68f-cc0c-49d8-9c99-3730b768deb4):/EFI/Microsoft/Boot/bootmgfw.efi
  '';

  networking.hostName = "pc";
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  services.automatic-timezoned.enable = true;

  # Select internationalisation properties.
  i18n.defaultLocale = "en_GB.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_GB.UTF-8";
    LC_IDENTIFICATION = "en_GB.UTF-8";
    LC_MEASUREMENT = "en_GB.UTF-8";
    LC_MONETARY = "en_GB.UTF-8";
    LC_NAME = "en_GB.UTF-8";
    LC_NUMERIC = "en_GB.UTF-8";
    LC_PAPER = "en_GB.UTF-8";
    LC_TELEPHONE = "en_GB.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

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
    # jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    # media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.tacascer = {
    isNormalUser = true;
    description = "Tim Tran";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    packages = with pkgs; [
      kdePackages.kate
      # thunderbird
    ];
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    # wget
  ];
  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
}
