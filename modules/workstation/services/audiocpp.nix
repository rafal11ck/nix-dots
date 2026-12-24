{
  pkgs,
  inputs,
  flakePkgs,
  ...
}:
{
  imports = [ inputs.sd-audiocpp.nixosModules.default ];

  services.sd-audiocpp = {
    enable = true;
    audiocppServer = {
      enable = true;
      package = flakePkgs.audiocpp.vulkan;
      extraArgs = [
        "--backend"
        "vulkan"
      ];
    };
  };

  systemd.user.services.audiocpp = {
    path = [ pkgs.libnotify ];
    postStop = ''
      [ "$SERVICE_RESULT" = success ] || notify-send "audio.cpp failed" "journalctl --user -u audiocpp"
    '';
  };
}
