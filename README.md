# x13

```
sudo nix flake update --flake "/home/bl/dotfiles/"; \ 
sudo nixos-rebuild switch --show-trace --refresh --verbose --upgrade --flake "/home/bl/dotfiles/#x13"
```

# hlab

```
sudo nix flake update --flake "/home/bl/dotfiles/"; \
sudo nixos-rebuild switch --show-trace --refresh --verbose --upgrade --flake "/home/bl/dotfiles/#hlab"
```

# hvm

```
sudo nix flake update --flake "/home/bl/dotfiles/"; \ 
sudo nixos-rebuild switch --show-trace --refresh --verbose --upgrade --flake "/home/bl/dotfiles/#hvm"
```

# vim

home-manager

```
nix-channel --update; \
# home-manager build -f hosts/vim/home.nix --show-trace \
home-manager switch -f hosts/vim/home.nix --show-trace
```

## clean up

```
sudo nix store gc
sudo nix-collect-garbage -d
sudo nix-env --delete-generations old
sudo nix-store --gc
sudo nix-collect-garbage -d
```
