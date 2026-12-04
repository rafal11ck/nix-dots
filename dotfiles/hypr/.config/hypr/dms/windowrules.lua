-- DMS Window Rules — managed by Dux Modular Shell
-- Do not edit manually; changes may be overwritten

-- DMS-RULE: id=dms-floating-windows, name=DMS Floating Windows
hl.window_rule({ match = { class = "^(dev\\.duxlabs\\.shell|com\\.danklinux\\.dms)$" }, float = true })

-- DMS-RULE: id=wr_1792843699043759242, name=com.github.iwalton3.jellyfin-mpv-shim
hl.window_rule({ match = { class = "^com.github.iwalton3.jellyfin-mpv-shim$" }, workspace = "9" })

-- DMS-RULE: id=wr_1796316812674896865, name=joib
hl.window_rule({ match = { class = "^joib$" }, workspace = "8", no_initial_focus = true, focus_on_activate = false })

-- DMS-RULE: id=dms-window-opaque, name=DMS Window Opaque
hl.window_rule({ match = { class = "^(dev\\.duxlabs\\.shell|com\\.danklinux\\.dms)$" }, opaque = true })
