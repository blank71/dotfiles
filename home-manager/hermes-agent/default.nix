{
  config,
  inputs,
  pkgs,
  ...
}:
{
  imports = [ inputs.hermes-agent.homeManagerModules.default ];
  programs.hermes-agent = {
    enable = true;
  };
  services.hermes-agent = {
    enable = true;
    settings.model = {
      provider = "anthropic";
      default = "claude-sonnet-5-5"; # `hermes model`
    };
    # Never prompt for shell command approval (same as --yolo). "smart" is the
    # default; it still asks the user when the aux model is unsure.
    settings.approvals.mode = "off";
    environmentFiles = [ "${config.home.homeDirectory}/.config/hermes/env" ];
    gateway.enable = true;
  };
  services.hermes-agent.extraPackages = with pkgs; [
    curl
    diffutils
    direnv
    fd
    file
    findutils
    forgejo-cli
    gawk
    gnugrep
    gnumake
    gnupatch
    gnused
    glab
    go
    htop
    jq
    less
    nil
    nix
    nixd
    nixfmt
    procps
    pstree
    ripgrep
    shfmt
    systemd
    tree
    unzip
    uv
    wget
    which
    yq
    zip
  ];
}
