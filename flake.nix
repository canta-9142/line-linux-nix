{
  description = "Run LINE for Windows on Linux with Wine";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfreePredicate = pkg: nixpkgs.lib.getName pkg == "symbola";
      };
      inherit (pkgs) lib;
      wine = pkgs.wineWow64Packages.stable;
      # Force XWayland for Wine while leaving the Linux helpers on Wayland.
      xwaylandWine = pkgs.writeShellScriptBin "wine" ''
        unset WAYLAND_SOCKET
        export WAYLAND_DISPLAY=/dev/null
        exec ${wine}/bin/wine "$@"
      '';
      python = pkgs.python3.withPackages (ps: [
        ps.pygobject3
        ps.pycairo
      ]);

      lineLinux = pkgs.stdenvNoCC.mkDerivation {
        pname = "line-linux";
        version = "unstable";
        src = lib.fileset.toSource {
          root = ./.;
          fileset = lib.fileset.unions [
            ./bin
            ./config
            ./lib
            ./LICENSE
          ];
        };

        nativeBuildInputs = with pkgs; [
          copyDesktopItems
          gobject-introspection
          wrapGAppsHook4
        ];
        buildInputs = with pkgs; [
          glib
          gtk4
        ];
        dontWrapGApps = true;

        desktopItems = [
          (pkgs.makeDesktopItem {
            name = "line-messenger";
            desktopName = "LINE";
            exec = "line-linux launch";
            icon = "line-messenger";
            categories = [
              "Network"
              "InstantMessaging"
            ];
            startupWMClass = "line.exe";
          })
        ];

        installPhase = ''
          runHook preInstall
          mkdir -p "$out/share/licenses/line-linux"
          cp -r bin config lib "$out/"
          cp LICENSE "$out/share/licenses/line-linux/"
          runHook postInstall
        '';

        postFixup = ''
          wrapGApp "$out/bin/line-linux" \
            --set LINE_SYMBOLA_FONT_DIR ${pkgs.symbola}/share/fonts \
            --set LINE_WINETRICKS ${lib.getExe pkgs.winetricks} \
            --prefix PATH : ${
              lib.makeBinPath (
                with pkgs;
                [
                  coreutils
                  curl
                  findutils
                  fontconfig
                  gawk
                  glib
                  gnugrep
                  gnused
                  libnotify
                  openssl
                  osslsigncode
                  procps
                  python
                  util-linux
                  xwaylandWine
                  wine
                  xclip
                  xdg-user-dirs
                ]
              )
            } \
            --prefix LD_LIBRARY_PATH : ${
              lib.makeLibraryPath (
                with pkgs;
                [
                  libx11
                  libxext
                  libxkbcommon
                ]
              )
            }
        '';

        meta = {
          description = "Run the Windows LINE desktop app on Linux with Wine";
          license = lib.licenses.mit;
          mainProgram = "line-linux";
          platforms = [ system ];
        };
      };
    in
    {
      packages.${system} = {
        default = lineLinux;
        line-linux = lineLinux;
      };

      formatter.${system} = pkgs.nixfmt;
    };
}
