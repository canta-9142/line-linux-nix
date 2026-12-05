# line-linux-nix

Run the Windows LINE desktop app on NixOS (x86-64). Tested with LINE 26.6 on Umbriel using XWayland.

## Quick start

```sh
nix run github:canta-9142/line-linux-nix -- install
nix run github:canta-9142/line-linux-nix -- launch
```

For a permanent install, add `packages.x86_64-linux.default` from this
flake to your NixOS or Home Manager packages. It includes a LINE app menu entry.

The package uses Nixpkgs' stable Wine. Winetricks installs `cjkfonts` and
Microsoft Tahoma in LINE's Wine prefix, and Symbola provides emoji fallback.

For other distributions and details on the launcher, see the
[upstream README](https://github.com/xullul/line-linux).