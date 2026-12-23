{
  pkgs,
  flakePkgs,
  ...
}:
{
  systemd.user.services.audiocpp = {
    description = "audio.cpp speech server";
    path = [
      flakePkgs.audiocpp.vulkan
      pkgs.curl
      pkgs.jq
      pkgs.libnotify
    ];
    environment.MODELS = "%D/audiocpp";
    preStart = ''
      audiocpp_model_manager info "$MODEL" --models-root "$MODELS" | jq -e '[.. | .installed?] | any' > /dev/null ||
        notify-send "Downloading voice model" "$MODEL"
      audiocpp_model_manager install "$MODEL" --models-root "$MODELS"
    '';
    postStart = ''
      jq -n '{id: "tts", package_id: env.MODEL, task: "tts", mode: "streaming"}' |
        curl -sS --fail-with-body --retry 60 --retry-delay 1 --retry-connrefused --json @- http://127.0.0.1:8080/v1/models/load
    '';
    postStop = ''
      [ "$SERVICE_RESULT" = success ] || notify-send "audio.cpp failed" "journalctl --user -u audiocpp"
    '';
    serviceConfig = {
      EnvironmentFile = "%E/audiocpp/model.env";
      WorkingDirectory = flakePkgs.audiocpp.vulkan;
      ExecStart = "${flakePkgs.audiocpp.vulkan}/bin/audiocpp_server --ui --ui-management --backend vulkan --models-root %D/audiocpp --max-loaded-models 1 --idle-unload-ms 300000";
      TimeoutStartSec = "infinity";
    };
  };
}
