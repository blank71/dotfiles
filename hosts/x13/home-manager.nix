{
  imports = [
    ../../home-manager/gui
    # ../../home-manager/neovim
    ../../home-manager/new-nvim
    ../../home-manager/nix-direnv
    ../../home-manager/tools
    # ../../home-manager/wezterm
    ../../home-manager/zsh
    # ../../home-manager/gnome-desktop
    # ../../home-manager/desktop
  ];
  nixpkgs.config.allowUnfree = true;

  # FreeRDP 3.34.0 client segfaults on GNOME Remote Desktop remote-login
  # redirection (FreeRDP #14531, fixed in 3.34.2). Only affects this host's
  # home-manager pkgs (Remmina); remove once nixpkgs ships >= 3.34.2.
  nixpkgs.overlays = [
    (final: prev: {
      freerdp = prev.freerdp.overrideAttrs (old: {
        version = "3.34.2";
        src = prev.fetchFromGitHub {
          owner = "FreeRDP";
          repo = "FreeRDP";
          tag = "3.34.2";
          hash = "sha256-Jf3oKW0cfC4uV1PV/AYKan0kD3n1w55vqQvHE5gk9jE=";
        };
      });
    })
  ];
}
