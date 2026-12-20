# Magic Dock

![Magic Dock](docs/dock.png)

macOS-style dock applet for KDE Plasma 6 with hover magnification.

- Row of launcher icons; the icon under the cursor zooms and neighbours zoom by a
  Gaussian falloff (no overlap with layout reflow), like the macOS dock.
- Click an icon to launch (`setsid` + shell command).
- Configure (right-click widget > Configure Magic Dock): launchers JSON, icon size,
  max zoom %, zoom spread (px), spacing.

Launchers are a JSON array of Plasma launcher URLs:
`["applications:org.kde.dolphin.desktop", "applications:firefox.desktop"]`

Backed by `org.kde.taskmanager` TasksModel: running windows replace their
launcher icon (one icon per app), a dot marks running apps and a wider pill
marks the active app; clicking a launcher starts it, clicking the active app
minimises it, clicking a minimised app restores it.

## Install / build

```sh
sh install.sh          # or: kpackagetool6 -t Plasma/Applet -i .
sh build.sh            # releases/io.github.chethan62.MacDock.plasmoid
```

Panels need height >= iconSize * (1 + maxZoom/100) to show the full zoom.
Right-click a dock icon for window actions (Open New Window, Pin/Unpin, Minimize/Restore, Maximize, Full Screen, Close). Drag icons to reorder (persisted for launchers), middle-click opens a new window.
Icon size defaults to the Plasma standard medium (32); panel height should be >= iconSize * (1 + maxZoom/100).

- Shift+click opens a new window of the app; middle-click does too.
- Hovering an icon shows its app name as a tooltip.
- Right-click window menus use Plasma's `PlasmaExtras.Menu` (Open New Window,
  Pin/Unpin from Dock, Minimize/Restore, Maximize/Restore, Full Screen, Close).
- Drag icons to reorder (launcher order persists to the `launchers` config).
- Icon size defaults to 32 (Plasma medium).

License: MIT (see LICENSE).
