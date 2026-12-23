{
  pkgs,
  ...
}:

{

  services = {
    logind.settings.Login = {
      HandleLidSwitchExternalPower = "ignore";
      HandlePowerKey = "suspend";
    };
    power-profiles-daemon.enable = true;

    plantuml-server = {
      enable = true;
      listenPort = 9123;
    };

    sunshine = {
      enable = true;
      autoStart = false;
      openFirewall = true;
      settings = {
        capture = "wlr";
        output_name = "TABLET";
        origin_web_ui_allowed = "pc";
        stream_audio = "disabled";
      };
    };

    udisks2.enable = true;
    dictd.enable = true;
    davfs2.enable = true;
    gvfs.enable = true;

    resolved.enable = true;
    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };
    printing = {
      enable = true;
      drivers = with pkgs; [
        gutenprint
        gutenprintBin
        brlaser
      ];
    };

  };

  imports = [
    ./audiocpp.nix
    ./libvirtd.nix
    ./networking.nix
    ./pipewire.nix
  ];
}
