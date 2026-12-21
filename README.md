# Magic Dock

![Magic Dock](docs/dock.png)

macOS-style dock applet for KDE Plasma 6 with hover magnification.

- Row of launcher icons; the icon under the cursor zooms and neighbours zoom by a
  Gaussian falloff (no overlap with layout reflow), like the macOS dock.
- Click an icon to launch; running apps show a dot and the active window a pill.
- Configure (right-click widget > Configure Magic Dock): launchers JSON, icon size,
  max zoom %, zoom spread (px), spacing.

Launchers are a JSON array of Plasma launcher URLs:
`["applications:org.kde.dolphin.desktop", "applications:firefox.desktop"]`

Backed by `org.kde.taskmanager` TasksModel: running windows replace their
launcher icon (one icon per app), a dot marks running apps and a wider pill
marks the active app; clicking a launcher starts it, clicking the active app
minimises it, clicking a minimised app restores it.

## Install / build

From a fresh clone:

```sh
git clone https://github.com/chethan62/mac-dock.git
cd mac-dock
sh install.sh           # installs the widget, or upgrades if already installed
```

Or drive `kpackagetool6` directly:

```sh
sh install.sh                                                                      # install or upgrade from this checkout
kpackagetool6 -t Plasma/Applet -i releases/io.github.chethan62.MacDock.plasmoid   # install from a package
kpackagetool6 -t Plasma/Applet -u releases/io.github.chethan62.MacDock.plasmoid   # upgrade installed
kpackagetool6 -t Plasma/Applet -r io.github.chethan62.MacDock                     # uninstall
sh build.sh                                                                        # rebuild releases/*.plasmoid
```

Then right-click the panel > Add Widgets > **Magic Dock**. If the panel does not
pick up an install/upgrade: `systemctl --user restart plasma-plasmashell`.

### Uninstall

Remove the widget from the panel first (right-click it > **Remove**), then:

```sh
kpackagetool6 -t Plasma/Applet -r io.github.chethan62.MacDock
systemctl --user restart plasma-plasmashell   # only if a stale entry remains in the panel
```

The source checkout and `releases/*.plasmoid` stay untouched; reinstall anytime with
`sh install.sh` or `kpackagetool6 -t Plasma/Applet -i releases/io.github.chethan62.MacDock.plasmoid`.

Panels need height >= iconSize * (1 + maxZoom/100) to show the full zoom (icon
size defaults to the Plasma standard medium, 32). Defaults (`maxZoom` 35,
`spread` 24, `spacing` 10) are tuned so magnified neighbours never overlap;
all three are adjustable in the widget settings.

- Shift+click opens a new window of the app; middle-click does too.
- Hovering an icon shows a native Plasma tooltip with the app name and its
  live state (`Click to launch` / `Running` / `Active window` / `Minimized`).
  The state refreshes while the pointer rests on the icon when windows are
  activated, minimized or closed; with grouped windows it reads `Active
  window` if any member is active and `Minimized` only when all are.
- Right-click window menus use Plasma's `PlasmaExtras.Menu` (Open New Window,
  Pin/Unpin from Dock, Minimize/Restore, Maximize/Restore, Full Screen, Close).
- Drag icons to reorder (launcher order persists to the `launchers` config).
- Fluent/Win11-style hover states: a rounded hover plate behind the icon under
  the cursor, press-scale feedback, and an active-window indicator pill/dot
  (all instant, no animations). Hover magnification resizes the icon instead
  of scaling it, so icons stay vector-sharp at any zoom level.

License: MIT (see LICENSE).

## Translations

All user-visible strings use `i18n()`/`i18np()`. Regenerate the template with
`sh scripts/extract-i18n.sh` (`po/template.pot`).
