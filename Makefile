.DEFAULT_GOAL := build

HOST := $(shell hostname)

update:
	sudo nix flake update \
	--extra-experimental-features nix-command \
	--extra-experimental-features flakes \
	--flake "/home/bl/dotfiles/"

# hlab 以外では、hlab に SSH できればビルドを任せ、できなければローカルでビルドする。
# SSH は実行ユーザーで行うため、nixos-rebuild は sudo ではなく --elevate で起動する。
BUILDER := bl@hlab
BUILD_HOST_OPT = $(if $(filter hlab,$(HOST)),,$(shell ssh -o ConnectTimeout=3 -o BatchMode=yes $(BUILDER) true >/dev/null 2>&1 && echo --build-host $(BUILDER)))
NIXOS_REBUILD = nixos-rebuild --elevate sudo --show-trace --refresh --verbose --upgrade --flake "/home/bl/dotfiles/\#$(HOST)"

build-nixos-switch:
	$(NIXOS_REBUILD) $(BUILD_HOST_OPT) switch

build-nixos-boot:
	$(NIXOS_REBUILD) $(BUILD_HOST_OPT) boot

# home-manager は NixOS モジュールとして build-nixos-switch に含まれる
build: build-nixos-switch

update-build: update build

vim:
	nix-channel --update
	home-manager switch -f hosts/vim/home.nix --show-trace

clean:
	sudo nix store gc
	sudo nix-collect-garbage -d
	sudo nix-env --delete-generations old
	sudo nix-store --gc
	sudo nix-collect-garbage -d
