{
  config,
  inputs,
  flakePkgs,
  pkgs,
  ...
}:
{
  imports = [ inputs.kokoro-tts.nixosModules.default ];

  environment.sessionVariables.RENPY_TTS_COMMAND = "spd-say";

  programs = {
    kokoro-tts = {
      enable = true;
      renpyTts = false;
    };

    obs-studio = {
      enable = true;
      enableVirtualCamera = true;
    };

    nautilus-open-any-terminal = {
      enable = true;
      terminal = "foot";
    };

    ssh = {
      startAgent = !config.services.gnome.gcr-ssh-agent.enable;
    };

    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        glib
        gtk3
        pango
        cairo
        gdk-pixbuf
        atk
        at-spi2-atk
        nss
        nspr
        dbus
        cups
        expat
        fontconfig
        alsa-lib
        libglvnd
        libpulseaudio
        libx11
        libxcomposite
        libxcursor
        libxdamage
        libxext
        libxfixes
        libxi
        libxrandr
        libxrender
        libxtst
        libxscrnsaver
        libxcb
      ];
    };
    nh = {
      enable = true;
      flake = "/home/${config.values.mainUser}/nix-dots";
      clean = {
        enable = true;
        dates = "weekly";
        extraArgs = "--keep-since 30d --keep 2";
      };
    };
    kdeconnect.enable = true;
    gpu-screen-recorder.enable = true;
    openvpn3 = {
      enable = true;
      package = flakePkgs.nixpkgs-stable.openvpn3;
    };
  };
}
