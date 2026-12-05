# NixOS configuration scope

- Apply NixOS configuration changes to all hosts by default. Put common settings in the appropriate module under `modules/shared` unless the user explicitly limits the change to a host.
- Use host-specific configuration for settings that depend on the host, such as hardware, filesystems, or hostname.

# NixOS services

- When adding or changing a rarely used service, prefer systemd socket activation if the service and its NixOS module support it. Use the module's existing socket configuration when available. Starting the service on the first connection is an acceptable trade-off.
- For services that can safely stop while idle, use a supported idle timeout or per-connection instances where appropriate. Socket activation alone starts the service on demand and does not stop it afterward. Keep the listening socket active so the next connection can start the service again.
- For a rarely used stream service with a substantial idle resource footprint and no native socket activation, evaluate `systemd-socket-proxyd`. Start the backend as a dependency of the proxy, configure the proxy with `--exit-idle-time=`, and set `StopWhenUnneeded=true` on the backend. Keep the socket in `sockets.target` and leave the backend out of boot targets so it can stop after the last connection and start again on the next one.
- When configuring on-demand operation, verify that the first connection starts the service, active work completes, the backend stops when idle, and the next connection starts it again.
- Keep services running when they need to do background work or maintain connections independently of incoming requests.

# Upstream fixes

- Before patching a package locally, check nixpkgs for an open PR that fixes it. If one exists, add a flake input pinned to that PR (`github:nixos/nixpkgs?ref=refs/pull/<number>/head`) and take the package from it through `flakePkgs.<input>`. Do not copy parts of the PR into an overlay. Remove the input once the PR reaches the channel.
- Look for the newest open PR for the package, not only the first one that fixes the problem. When the version bump and the fix are in different PRs, pin the input to the newest-version PR and apply the fix PR's change as a small overlay on top of it. Mark the input and the overlay each with a TODO linking its PR.

# Investigating problems

- Read the official documentation for the installed version first (for example the Hyprland wiki for the version from `hyprctl version`, or the tool's `man` page). Use source code, forums, and issue trackers only for what the documentation does not answer.
- Do not infer or assume. Verify every claim on the running system (actual state from tools such as `hyprctl`, `drm_info`, or logs) before stating it as fact.
- If a claim cannot be verified, say so explicitly, label it as unverified, and say what would verify it. Never present a guess as a finding.
- Fix only the confirmed cause, in the way the user asked. Do not add changes based on your own judgment of the hardware or preferences, and do not hardcode a specific device unless the user asked for it.
