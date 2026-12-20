import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.extras as PlasmaExtras
import org.kde.taskmanager as TaskManager

PlasmoidItem {
    id: root

    readonly property var cfg: Plasmoid.configuration
    // Launcher URLs, e.g. ["applications:org.kde.dolphin.desktop", ...]
    readonly property var launcherList: {
        try {
            const a = JSON.parse(cfg.launchers || "[]");
            return Array.isArray(a) ? a.filter(x => typeof x === "string") : [];
        } catch (e) { return []; }
    }
    readonly property real base: cfg.iconSize || 32
    readonly property real zoom: 1 + Math.max(0, cfg.maxZoom || 0) / 100
    readonly property real spread: Math.max(10, cfg.spread || 90)

    property real cursorX: -9999
    property bool hovering: false
    property string hoveredName: ""
    property string hoveredSub: ""
    // drag reordering state
    property int pressRow: -1
    property int dragRow: -1
    property bool pressing: false
    property real pressX: 0
    property bool dragMoved: false
    // right-click menu target
    property var ctx: ({})

    // Launchers + running windows in one model (what the Icons-only Task Manager
    // builds on): one icon per app, launchInPlace swaps launcher -> task.
    TaskManager.TasksModel {
        id: tasksModel
        filterByCurrentVirtualDesktop: true
        filterByScreen: false
        sortMode: TaskManager.TasksModel.SortMode.SortManual
        groupMode: TaskManager.TasksModel.GroupMode.GroupApplications
        launchInPlace: true
        Component.onCompleted: launcherList = root.launcherList

        // Persist launcher reordering (drag / pin / unpin) back to config.
        onLauncherListChanged: {
            const s = JSON.stringify(launcherList);
            if (s !== String(root.cfg.launchers || "[]")) root.cfg.launchers = s;
        }
    }
    Connections {
        target: root.cfg
        function onLaunchersChanged() {
            const s = JSON.stringify(root.launcherList);
            if (JSON.stringify(tasksModel.launcherList) !== s) tasksModel.launcherList = root.launcherList;
        }
    }

    function scaleFor(index, mouseXInRow) {
        if (!hovering) return 1;
        // base-grid centre of slot `index`, independent of the animated widths
        const cx = index * (base + (cfg.spacing || 6)) + base / 2;
        const d = cx - mouseXInRow;
        return 1 + (zoom - 1) * Math.exp(-(d * d) / (2 * spread * spread));
    }

    function moveDockItem(from, to) {
        if (from === to || from < 0 || to < 0) return;
        // launcher rows are ordered by the config list, not by TasksModel::move
        if (from < tasksModel.launcherCount && to < tasksModel.launcherCount) {
            const l = tasksModel.launcherList.slice();
            const item = l.splice(from, 1)[0];
            l.splice(to, 0, item);
            root.cfg.launchers = JSON.stringify(l);
        } else {
            tasksModel.move(from, to);
        }
    }

    function clickTask(row, isLauncher, isActive, newWindow) {
        const idx = tasksModel.makeModelIndex(row);
        // Shift+click (Windows) asks for a new window of the app.
        if (newWindow || isLauncher) tasksModel.requestNewInstance(idx);
        else if (isActive) tasksModel.requestToggleMinimized(idx);
        else tasksModel.requestActivate(idx);
    }

    function openContextMenu(cell) {
        const idx = tasksModel.makeModelIndex(cell.taskIndex);
        const menu = ctxMenuComp.createObject(cell, { target: cell, idx: idx, visualParent: cell });
        if (menu) menu.openRelative();
    }

    // Plasma-native context menu (same widget Plasma's own Task Manager uses).
    Component {
        id: ctxMenuComp
        PlasmaExtras.Menu {
            id: menu
            property var target: null
            property var idx: null
            placement: PlasmaExtras.Menu.TopPosedLeftAlignedPopup
            onStatusChanged: if (status === PlasmaExtras.Menu.Closed) menu.destroy()

            PlasmaExtras.MenuItem {
                visible: menu.target ? menu.target.canLaunchNew === true : false
                text: i18n("Open New Window")
                icon: "window-new"
                onClicked: tasksModel.requestNewInstance(menu.idx)
            }
            PlasmaExtras.MenuItem {
                visible: menu.target ? (!menu.target.isLauncher && !menu.target.hasLauncher && String(menu.target.launcherUrl || "") !== "") : false
                text: i18n("Pin to Dock")
                icon: "pin"
                onClicked: tasksModel.requestAddLauncher(menu.target.launcherUrl)
            }
            PlasmaExtras.MenuItem {
                visible: menu.target ? menu.target.isLauncher === true : false
                text: i18n("Unpin from Dock")
                icon: "window-pin"
                onClicked: tasksModel.requestRemoveLauncher(menu.target.launcherUrlNoIcon)
            }
            PlasmaExtras.MenuItem {
                separator: true
                visible: menu.target ? (!menu.target.isLauncher && (menu.target.isMinimizable === true || menu.target.isMinimized === true)) : false
            }
            PlasmaExtras.MenuItem {
                visible: menu.target ? (!menu.target.isLauncher && (menu.target.isMinimizable === true || menu.target.isMinimized === true)) : false
                text: menu.target && menu.target.isMinimized ? i18n("Restore") : i18n("Minimize")
                icon: menu.target && menu.target.isMinimized ? "window-restore" : "window-minimize"
                onClicked: tasksModel.requestToggleMinimized(menu.idx)
            }
            PlasmaExtras.MenuItem {
                visible: menu.target ? (!menu.target.isLauncher && (menu.target.isMaximizable === true || menu.target.isMaximized === true)) : false
                text: menu.target && menu.target.isMaximized ? i18n("Restore") : i18n("Maximize")
                icon: menu.target && menu.target.isMaximized ? "window-restore" : "window-maximize"
                onClicked: tasksModel.requestToggleMaximized(menu.idx)
            }
            PlasmaExtras.MenuItem {
                visible: menu.target ? (!menu.target.isLauncher && menu.target.isFullScreenable === true) : false
                text: i18n("Full Screen")
                icon: "view-fullscreen"
                onClicked: tasksModel.requestToggleFullScreen(menu.idx)
            }
            PlasmaExtras.MenuItem {
                separator: true
                visible: menu.target ? (!menu.target.isLauncher && menu.target.isClosable === true) : false
            }
            PlasmaExtras.MenuItem {
                visible: menu.target ? (!menu.target.isLauncher && menu.target.isClosable === true) : false
                text: menu.target && menu.target.isGroupParent ? i18n("Close All") : i18n("Close")
                icon: "window-close"
                onClicked: tasksModel.requestClose(menu.idx)
            }
        }
    }

    // ---------------------------------------------------------- representation
    preferredRepresentation: compactRepresentation
    fullRepresentation: compactRepresentation
    compactRepresentation: Item {
        id: dock
        implicitWidth: row.implicitWidth + Kirigami.Units.smallSpacing * 2
        implicitHeight: Math.ceil(base * zoom) + Kirigami.Units.smallSpacing

        // Plasma sizes a panel applet from these hints; without them the dock
        // gets the default ~48 px slot and the row is invisible.
        Layout.minimumWidth: implicitWidth
        Layout.preferredWidth: implicitWidth
        Layout.maximumWidth: implicitWidth
        Layout.minimumHeight: implicitHeight
        Layout.preferredHeight: implicitHeight

        RowLayout {
            id: row
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Kirigami.Units.smallSpacing / 2
            spacing: cfg.spacing

            Repeater {
                id: cells
                model: tasksModel
                delegate: Item {
                    id: cell
                    readonly property int taskIndex: index
                    readonly property bool isLauncher: model.IsLauncher
                    readonly property bool isActive: model.IsActive
                    readonly property bool isMinimized: model.IsMinimized
                    readonly property bool isMaximized: model.IsMaximized
                    readonly property bool isMaximizable: model.IsMaximizable
                    readonly property bool isMinimizable: model.IsMinimizable
                    readonly property bool isClosable: model.IsClosable
                    readonly property bool isFullScreenable: model.IsFullScreenable
                    readonly property bool canLaunchNew: model.CanLaunchNewInstance
                    readonly property bool hasLauncher: model.HasLauncher
                    readonly property bool isGroupParent: model.IsGroupParent
                    readonly property string appName: String(model.AppName ?? model.display ?? "")
                    readonly property var launcherUrl: model.LauncherUrl
                    readonly property var launcherUrlNoIcon: model.LauncherUrlWithoutIcon
                    readonly property bool running: !model.IsLauncher
                    readonly property real sc: root.scaleFor(index, ma.mouseX - row.x)
                    readonly property bool hovered: root.hovering && root.dragRow !== cell.taskIndex
                        && root.cursorX >= row.x + cell.x && root.cursorX <= row.x + cell.x + cell.width
                    readonly property bool held: root.pressing && root.pressRow === cell.taskIndex && !root.dragMoved

                    Layout.preferredWidth: root.base * cell.sc
                    Layout.preferredHeight: root.base * cell.sc
                    Layout.alignment: Qt.AlignBottom
                    scale: cell.held ? 0.92 : 1

                    Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }
                    Behavior on Layout.preferredWidth { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }
                    Behavior on Layout.preferredHeight { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }

                    // Fluent hover plate behind the hovered icon
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 2
                        radius: 8
                        color: Kirigami.Theme.textColor
                        opacity: cell.hovered && !cell.held ? 0.10 : 0
                        Behavior on opacity { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                    }
                    Kirigami.Icon {
                        anchors.fill: parent
                        anchors.bottomMargin: 6
                        source: model.decoration || "application-x-executable"
                        opacity: cell.isMinimized ? 0.55 : (root.dragRow === cell.taskIndex ? 0.7 : 1)
                        Behavior on opacity { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                    }
                    // Running-window indicator (dot) / active window (pill)
                    Rectangle {
                        visible: cell.running
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 1
                        width: cell.isActive ? 14 : 5
                        height: 3
                        radius: 1.5
                        color: Kirigami.Theme.highlightColor
                        opacity: cell.isActive ? 1 : (cell.hovered ? 0.85 : 0.65)
                        Behavior on width { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                        Behavior on opacity { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                    }
                }
            }
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            function cellAt(x, y) {
                for (let i = 0; i < cells.count; i++) {
                    const c = cells.itemAt(i);
                    if (!c) continue;
                    const p = c.mapToItem(dock, 0, 0);
                    if (x >= p.x && x <= p.x + c.width && y >= p.y) return c;
                }
                return null;
            }
            function updateHover(x, y) {
                const c = cellAt(x, y);
                root.hoveredName = c ? c.appName : "";
                root.hoveredSub = !c ? "" : c.isLauncher ? i18n("Click to launch")
                    : c.isMinimized ? i18n("Minimized")
                    : c.isActive ? i18n("Active window")
                    : i18n("Running");
            }
            onEntered: {
                root.hovering = true;
                root.cursorX = mouseX;
                updateHover(mouseX, mouseY);
            }
            onExited: {
                root.hovering = false;
                root.hoveredName = "";
                root.hoveredSub = "";
            }
            onPressed: function(mouse) {
                root.pressing = true;
                root.pressX = mouse.x;
                root.pressRow = -1;
                root.dragRow = -1;
                root.dragMoved = false;
                const c = cellAt(mouse.x, mouse.y);
                if (c) root.pressRow = c.taskIndex;
            }
            onPositionChanged: function(mouse) {
                root.cursorX = mouse.x;
                if (!pressed) {
                    updateHover(mouse.x, mouse.y);
                }
                if (!pressed || root.pressRow < 0) return;
                if (!root.dragMoved && Math.abs(mouse.x - root.pressX) > 12) {
                    root.dragMoved = true;
                    root.dragRow = root.pressRow;
                }
                if (root.dragMoved) {
                    const c = cellAt(mouse.x, mouse.y);
                    if (c && c.taskIndex !== root.dragRow) {
                        root.moveDockItem(root.dragRow, c.taskIndex);
                        root.dragRow = c.taskIndex;
                    }
                }
            }
            onReleased: { root.pressing = false; root.dragRow = -1; root.pressRow = -1; }
            onCanceled: { root.pressing = false; root.dragRow = -1; root.pressRow = -1; }
            onClicked: function(mouse) {
                if (root.dragMoved) { root.dragMoved = false; return; }
                const c = cellAt(mouse.x, mouse.y);
                if (!c) return;
                if (mouse.button === Qt.RightButton) {
                    root.openContextMenu(c);
                } else if (mouse.button === Qt.MiddleButton) {
                    tasksModel.requestNewInstance(tasksModel.makeModelIndex(c.taskIndex));
                } else {
                    root.clickTask(c.taskIndex, c.isLauncher, c.isActive, (mouse.modifiers & Qt.ShiftModifier) !== 0);
                }
            }
        }
    }

    Plasmoid.icon: "preferences-desktop-icons"
    Plasmoid.status: PlasmaCore.Types.ActiveStatus
    // Native Plasma tooltip: app name + state for the icon under the cursor.
    toolTipMainText: root.hoveredName !== "" ? root.hoveredName : i18n("Magic Dock")
    toolTipSubText: root.hoveredSub
}
