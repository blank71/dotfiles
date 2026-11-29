{
  config,
  inputs,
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
    # settings.model.default = "anthropic/claude-sonnet-4";
    # API キー (例: ANTHROPIC_API_KEY=... / OPENROUTER_API_KEY=...) を書いたファイル。
    # Nix store に入らないよう文字列パスで指定する。activation 時に ~/.hermes/.env へマージされる。
    environmentFiles = [ "${config.home.homeDirectory}/.config/hermes/env" ];
    # メッセージング gateway (Mattermost 等) を systemd user service として常駐させる。
    # MATTERMOST_URL / MATTERMOST_TOKEN / MATTERMOST_ALLOWED_USERS は environmentFiles に書く。
    gateway.enable = true;
  };
}
