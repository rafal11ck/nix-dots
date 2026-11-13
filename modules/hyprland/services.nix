{
  config,
  pkgs,
  ...
}:
{
  services = {
    blueman.enable = true;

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

  systemd.user.units."app-.scope" = {
    overrideStrategy = "asDropin";
    text = ''
      [Unit]
      Before=hyprshutdown-on-stop.service
    '';
  };
}
