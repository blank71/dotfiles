{
  # inputs,
  pkgs,
  hostname,
  username,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix

    # ../../modules/mathematica

    ../../modules/bluetooth.nix
    ../../modules/cockpit/cockpit.nix
    ../../modules/firmware-updater-fix.nix
    ../../modules/fonts.nix
    ../../modules/gnome-desktop.nix
    ../../modules/i18n-en.nix
    ../../modules/podman.nix
    ../../modules/xremap.nix
    ../../modules/tailscale-server.nix
    ../../modules/vscode.nix
    ../../modules/zsh.nix
  ];

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
  };

  # Enable networking
  networking.hostName = "${hostname}";
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Tokyo";

  # nix
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      # x13 から --build-host でビルドを依頼されるため
      trusted-users = [ "bl" ];
    };
  };

  nixpkgs.config.allowUnfree = true;

  # Power management
  services.upower.enable = true;

  # fwupd
  services.fwupd.enable = true;

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
    ];
  };

  # scaleing
  environment.variables = {
    GDK_SCALE = "1";
    GTK_IM_MODULE = "fcitx";
    QT_IM_MODULE = "fcitx";
    QT_QPA_PLATFORM = "wayland;xcb";
    QT_AUTO_SCREEN_SCALE_FACTOR = "0";
    QT_SCALE_FACTOR = "1";
    XMODIFIERS = "@im=fcitx";
  };

  # xserver
  # Enable the X11 windowing system.
  services = {
    desktopManager = {
      gnome = {
        enable = true;
      };
    };
    displayManager = {
      defaultSession = "gnome";
      gdm.enable = true;
    };
  };
  # services.xserver = {
  #   enable = true;
  #   xkb = {
  #     layout = "us";
  #     variant = "";
  #   };
  # };

  # xrdp
  services.gnome.gnome-remote-desktop.enable = true;
  # services.xrdp = {
  #   enable = true;
  #   defaultWindowManager = "${pkgs.gnome-session}/bin/gnome-session";
  #   #defaultWindowManager = "gnome-remote-desktop";
  #   port = 13389;
  # };

  systemd.services."gnome-remote-desktop".wantedBy = [ "graphical.target" ];

  # Workaround: GDM 51.2 restricts CreateRemoteDisplay to gnome-headless-session@*,
  # but gnome-remote-desktop 51.0 (system daemon) has no fix yet (needs >= 51.1).
  # Remove this once nixpkgs ships gnome-remote-desktop >= 51.1.
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.gnome.displaymanager.displayfactory.manage-user-displays" &&
          subject.user == "gnome-remote-desktop" &&
          subject.system_unit == "gnome-remote-desktop.service") {
        return polkit.Result.YES;
      }
    });
  '';

  networking.firewall = {
    enable = true;
    allowedUDPPorts = [ 3389 ];
    allowedTCPPorts = [ 3389 ];
  };

  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  # Configure console keymap
  #console.keyMap = "jp106";
  console.keyMap = "us";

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

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable the OpenSSH daemon.
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      AllowAgentForwarding = true;
    };
  };

  users.users."${username}" = {
    isNormalUser = true;
    # hermes-agent gateway (systemd user service) をログアウト後も動かすため
    linger = true;
    extraGroups = [
      "networkmanager"
      "wheel"
      "libvirtd"
      "audio"
      "video"
    ];
  };

  # google-chrome.enable = true;
  nixpkgs.config.chromium.commandLineArgs = "--enable-features=UseOzonePlatform --ozone-platform=wayland";
  environment.systemPackages = with pkgs; [
    cloudflared
    git
    gnome-remote-desktop
    gnome-session
    trash-cli
    vscode
    wget
    firmware-updater
  ];

  programs = {
    git = {
      enable = true;
      prompt.enable = true;
    };
    neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
    };
  };

  # Don't touch this
  system.stateVersion = "23.05";

  system.autoUpgrade.enable = true;
  system.autoUpgrade.allowReboot = false;
}
