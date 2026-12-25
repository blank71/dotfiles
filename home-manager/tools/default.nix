{
  pkgs,
  ...
}:
let
  fontPackages = import ../../modules/font-packages.nix { inherit pkgs; };
  onlyoffice-desktopeditors-with-fonts = pkgs.onlyoffice-desktopeditors.override {
    # OnlyOffice discovers fonts inside its FHS environment at /usr/share/fonts.
    noto-fonts-cjk-sans = pkgs.symlinkJoin {
      name = "onlyoffice-fonts";
      paths = fontPackages;
    };
  };
in
{
  # nixd 2.9.4 は LLVM 22 で cl::ParseCommandLineOptions に VFS 引数が
  # 挿入されたことに未対応で、LLVM 23 (nixpkgs の default) ではビルドに失敗する。
  # LLVM 22 以降でだけ VFS として nullptr を渡すパッチを当てる (LLVM 21 でも動く)。
  # nixd が LLVM 22+ に対応したら削除する。
  nixpkgs.overlays = [
    (final: prev: {
      nixd = prev.nixd.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          ../../patches/nixd-llvm22-parse-command-line-options.patch
        ];
        patchFlags = [ "-p2" ];
      });
    })
  ];

  home.packages = with pkgs; [
    bitwarden-desktop
    codex
    claude-code
    devcontainer
    fuchsia-cursor
    forgejo-cli
    gnumake
    htop
    lazygit
    pstree
    onlyoffice-desktopeditors-with-fonts
    remmina
    thorium-reader
    tmux
    unzip
    vscode
    wget
    zip
    zellij
    basex
    go
    glab
    uv
    nixfmt
    nil
    nixd
    zed-editor
    shfmt

    # rust
    cargo
    rust-analyzer
    rustc
    jq

    gcc
  ];
  home.pointerCursor =
    let
      getFrom = url: hash: name: {
        enable = true;
        gtk.enable = true;
        x11.enable = true;
        name = name;
        size = 48;
        package = pkgs.runCommand "moveUp" { } ''
          mkdir -p $out/share/icons
          ln -s ${
            pkgs.fetchzip {
              url = url;
              hash = hash;
            }
          } $out/share/icons/${name}
        '';
      };
    in
    getFrom "https://github.com/ful1e5/fuchsia-cursor/releases/download/v2.0.1/Fuchsia-Amber.tar.xz"
      "sha256-EtUxqAtMqvfQwrlA90Qcm8ffThD1OAmOSeFECF1uwrE="
      "Fuchsia-Amber";
}
