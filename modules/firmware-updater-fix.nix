{
  # firmware-updater (Flutter) の handy_window プラグインは -Werror 付きでビルドされ、
  # clang 23 の -Wunused-but-set-global で失敗する (nixpkgs 6303457 時点)。
  # nixpkgs 側が直るまで警告をエラー扱いしない。
  nixpkgs.overlays = [
    (final: prev: {
      firmware-updater = prev.firmware-updater.overrideAttrs (old: {
        env = (old.env or { }) // {
          NIX_CFLAGS_COMPILE = "${old.env.NIX_CFLAGS_COMPILE or ""} -Wno-error";
        };
      });
    })
  ];
}
