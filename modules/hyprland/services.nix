{
  config,
  pkgs,
  ...
}:
{
  services = {
    blueman.enable = true;

    gnome.gnome-keyring.enable = true;
    gnome.sushi.enable = true;
    tumbler.enable = true;

    displayManager.dux-greeter = {
      enable = true;
      compositor.name = "hyprland";
    };

    displayManager.autoLogin = {
      enable = true;
      user = config.values.mainUser;
    };
    displayManager.defaultSession = "hyprland-uwsm";

  };

  security.pam.services.dankshell = {
    fprintAuth = false;
    enableGnomeKeyring = true;
    rules.auth.gnome_keyring.settings.auto_start = true;
  };

  systemd.user.services.xdg-desktop-portal-hyprland = {
    after = [ "pipewire.service" ];
    partOf = [ "pipewire.service" ];
  };

  # Firefox ignores SIGTERM (bugzilla 2086801), so windows must be closed via the compositor before uwsm stops app scopes.
  systemd.user.services.hyprshutdown-on-stop = {
    description = "Close Hyprland windows gracefully before the session stops";
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.coreutils}/bin/true";
      ExecStop = "${pkgs.hyprshutdown}/bin/hyprshutdown --no-exit --no-fork";
      TimeoutStopSec = 60;
    };
  };

  environment.systemPackages = [ pkgs.handy ];

  # Started by the dictation shortcut. Type=dbus makes the start wait until Handy is ready.
  systemd.user.services.handy = {
    description = "Handy speech-to-text";
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    path = [ pkgs.which ];
    environment = {
      WEBKIT_SKIA_ENABLE_CPU_RENDERING = "1";
      LIBGL_ALWAYS_SOFTWARE = "1";
    };
    serviceConfig = {
      Type = "dbus";
      BusName = "com.pais.handy.SingleInstance";
      ExecStart = "${pkgs.handy}/bin/handy --start-hidden";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };

  systemd.user.units."app-.scope" = {
    overrideStrategy = "asDropin";
    text = ''
      [Unit]
      Before=hyprshutdown-on-stop.service
    '';
  };
}
