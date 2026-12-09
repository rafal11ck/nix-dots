{
  lib,
  inputs,
  flakePkgs,
  ...
}:
{
  nixpkgs = {
    config = {
      allowUnfree = true;

    };

    overlays = [
      inputs.nix-alien.overlays.default
      (self: super: {

        mpv-unwrapped = (super.mpv-unwrapped.override { vapoursynthSupport = true; }).overrideAttrs (old: {
          postFixup = (old.postFixup or "") + ''
            patchelf --add-rpath ${lib.getLib super.vapoursynth}/lib $out/bin/mpv
          '';
        });

        # TODO: drop once https://github.com/NixOS/nixpkgs/pull/555921 reaches nixos-unstable
        t3code =
          let
            inherit (flakePkgs.nixpkgs-t3code) t3code;
          in
          t3code.override {
            t3code-unwrapped = t3code.unwrapped.overrideAttrs (old: {
              postPatch = (old.postPatch or "") + ''
                cp .env.example .env
              '';
            });
          };

        nix-output-monitor =
          let
            icons = {
              "↑" = "f062";
              "↓" = "f063";
              "⏱" = "f520";
              "⏵" = "f04b";
              "✔" = "f00c";
              "⏸" = "f04c";
              "⚠" = "f071";
              "∅" = "f1da";
              "∑" = "f04a0";
            };
          in
          super.nix-output-monitor.overrideAttrs {
            postPatch = ''
              substituteInPlace lib/NOM/Print.hs \
                ${lib.concatLines (lib.mapAttrsToList (old: new: "--replace-fail '${old}' '\\x${new}' \\") icons)}
            '';
          };
      })
    ];

  };
}
