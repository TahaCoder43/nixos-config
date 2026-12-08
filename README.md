# My nixos configuration

## Setup

copy this configuration whereever you like (the directory should be owned by you), and then create links in /etc/nixos linking to  ./nixos/configuration.nix, ./nixos/hardware-configuration.nix and ./home.nix with the smae names. Now you should be able to build with `sudo nixos-rebuild switch` or use the `./rebuild-and-push.sh`

## Useful notes

Prefer derivations over modules if
1. if they are slowing you down, as modules are harder to test (you have to rebuild the system each time to test)

nixos-rebuild --offline actually works

You can get a list of paths of all derivations being currently used by nixos using `nix-store -qR /run/current-system`
