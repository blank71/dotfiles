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
    gawk
    gnugrep
    gnumake
    gnupatch
    gnused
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
