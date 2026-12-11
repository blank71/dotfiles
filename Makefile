.DEFAULT_GOAL := build

HOST := $(shell hostname)

update:
	nix flake update --flake "/home/bl/dotfiles/"

# hlab 以外では、hlab に SSH できればビルドを任せ、できなければローカルでビルドする。
# SSH は実行ユーザーで行うため、nixos-rebuild は sudo ではなく --elevate で起動する。
BUILDER := bl@hlab
BUILD_HOST_OPT = $(if $(filter hlab,$(HOST)),,$(shell ssh -o ConnectTimeout=3 -o BatchMode=yes $(BUILDER) true >/dev/null 2>&1 && echo --build-host $(BUILDER)))
NIXOS_REBUILD = nixos-rebuild --elevate sudo --show-trace --refresh --use-substitutes --verbose --flake "/home/bl/dotfiles/\#$(HOST)"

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

# KEEP_DAYS より古い世代を、ユーザー側 → システム側の順に捨ててから、最後に GC を 1 回だけ行う。
# 現行世代は常に残る。全て捨てるなら `make clean KEEP_DAYS=0`。
# nix-collect-garbage は root の世代 (system, root の channels) しか消さないため、
# bl の home-manager / nix profile / nix-env の世代はここで個別に消す必要がある。
KEEP_DAYS ?= 30

clean:
	nix run home-manager -- expire-generations "-$(KEEP_DAYS) days"
	nix profile wipe-history --older-than $(KEEP_DAYS)d
	sudo nix-collect-garbage --delete-older-than $(KEEP_DAYS)d
	df -h /

.PHONY: update build build-nixos-switch build-nixos-boot update-build vim clean
