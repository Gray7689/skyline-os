// The VorcaOS Start menu: a slim rail (you, folders, settings, power), every app from A to Z,
// pinned tiles, and a search box that is ready as soon as the menu opens.
import QtQuick
import QtQuick.Layouts
import QtQml.Models
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.extras as PlasmaExtras

Item {
    id: menu

    // Filled in by main.qml (Plasma's own app and search models).
    property var appsModel: null
    property var resultsModel: null
    property string userName: ""
    property var pins: []
    property bool powerOpen: false
    readonly property string query: search.text.trim()

    signal launch(var model, int row)
    signal runCommand(string command)
    signal pinsEdited(var list)
    signal closeRequested()

    implicitWidth: 660
    implicitHeight: 600
    Layout.preferredWidth: 660
    Layout.preferredHeight: 600
    Layout.minimumWidth: 660
    Layout.minimumHeight: 420

    function reset() {
        search.text = ""
        powerOpen = false
        apps.positionViewAtBeginning()
        tiles.refresh()
        search.forceActiveFocus()
        entrance.restart()
    }
    function pinIndex(id) {
        for (let i = 0; i < pins.length; ++i)
            if (id.length > 0 && id.indexOf(pins[i]) >= 0) return i
        return -1
    }
    function togglePin(id) {
        const list = Array.from(pins)
        const at = pinIndex(id)
        if (at >= 0) list.splice(at, 1)
        else list.push(id.replace(/^applications:/, "").replace(/\.desktop$/, ""))
        pinsEdited(list)
    }
    function openContext(item, id) {
        context.appId = id
        context.visualParent = item
        context.openRelative()
    }

    onPinsChanged: tiles.refresh()
    Component.onCompleted: tiles.refresh()
    Connections {
        target: menu.appsModel
        ignoreUnknownSignals: true
        function onCountChanged() { tiles.refresh() }
        function onModelReset() { tiles.refresh() }
    }

    PlasmaExtras.Menu {
        id: context
        property string appId: ""
        placement: PlasmaExtras.Menu.BottomPosedLeftAlignedPopup
        PlasmaExtras.MenuItem {
            text: menu.pinIndex(context.appId) >= 0 ? i18n("Unpin from Start") : i18n("Pin to Start")
            icon: menu.pinIndex(context.appId) >= 0 ? "window-unpin" : "window-pin"
            onClicked: menu.togglePin(context.appId)
        }
    }

    // Pinned apps, in the order they were pinned.
    ListModel { id: tileModel }
    Instantiator {
        id: scan
        model: menu.appsModel
        delegate: QtObject {
            required property int index
            required property var model
            readonly property string appId: String(model.favoriteId || "")
            readonly property string name: String(model.display || "")
            readonly property var picture: model.decoration
        }
        onObjectAdded: tiles.later()
        onObjectRemoved: tiles.later()
    }

    Rectangle { anchors.fill: parent; color: "#101010" }

    ParallelAnimation {
        id: entrance
        NumberAnimation { target: stage; property: "opacity"; from: 0; to: 1; duration: 200; easing.type: Easing.OutCubic }
        NumberAnimation { target: stage; property: "shift"; from: 46; to: 0; duration: 300; easing.type: Easing.OutQuint }
    }

    Item {
        id: stage
        property real shift: 0
        anchors.fill: parent
        transform: Translate { y: stage.shift }

        // ------------------------------------------------------------ rail
        ColumnLayout {
            id: rail
            anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
            width: 48
            spacing: 0
            Item { Layout.fillHeight: true }
            Repeater {
                model: [
                    { label: menu.userName, icon: "user-identity-symbolic", cmd: "systemsettings kcm_users" },
                    { label: i18n("Documents"), icon: "folder-documents-symbolic", cmd: "sh -c 'xdg-open \"$(xdg-user-dir DOCUMENTS)\"'" },
                    { label: i18n("Pictures"), icon: "folder-pictures-symbolic", cmd: "sh -c 'xdg-open \"$(xdg-user-dir PICTURES)\"'" },
                    { label: i18n("Settings"), icon: "configure-symbolic", cmd: "skyline-settings" },
                    { label: i18n("Power"), icon: "system-shutdown-symbolic", cmd: "" }
                ]
                delegate: TaskButton {
                    id: railButton
                    required property var modelData
                    Layout.preferredWidth: 48
                    Layout.preferredHeight: 48
                    label: modelData.label
                    current: modelData.cmd === "" && menu.powerOpen
                    onClicked: {
                        if (modelData.cmd === "") menu.powerOpen = !menu.powerOpen
                        else menu.runCommand(modelData.cmd)
                    }
                    PC3.ToolTip { text: railButton.label; visible: railButton.containsMouse; delay: 500 }
                    Kirigami.Icon {
                        anchors.centerIn: parent
                        width: 20; height: 20
                        source: railButton.modelData.icon
                        color: "#F5F5F5"
                        isMask: true
                    }
                }
            }
        }

        // ------------------------------------------------------------ apps, or search results
        Item {
            id: left
            anchors { left: rail.right; top: parent.top; bottom: search.top; topMargin: 8; bottomMargin: 8 }
            width: menu.query.length > 0 ? parent.width - rail.width - 12 : 270

            ListView {
                id: apps
                anchors.fill: parent
                visible: menu.query.length === 0
                clip: true
                model: menu.appsModel
                boundsBehavior: Flickable.StopAtBounds
                PC3.ScrollBar.vertical: PC3.ScrollBar {}
                section.property: "display"
                section.criteria: ViewSection.FirstCharacter
                section.delegate: PC3.Label {
                    required property string section
                    width: ListView.view.width
                    height: 32
                    leftPadding: 14
                    verticalAlignment: Text.AlignVCenter
                    text: section.toUpperCase()
                    color: "#8F8F8F"
                    font.weight: Font.DemiBold
                }
                delegate: StartRow {
                    id: appRow
                    required property int index
                    required property var model
                    width: ListView.view.width - 8
                    icon: model.decoration
                    label: model.display || ""
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton) menu.openContext(appRow, String(model.favoriteId || ""))
                        else menu.launch(menu.appsModel, index)
                    }
                }
            }

            ListView {
                id: results
                anchors.fill: parent
                visible: menu.query.length > 0
                clip: true
                model: menu.resultsModel
                boundsBehavior: Flickable.StopAtBounds
                highlightMoveDuration: 0
                delegate: StartRow {
                    required property int index
                    required property var model
                    width: ListView.view.width
                    icon: model.decoration
                    label: model.display || ""
                    detail: model.description || ""
                    current: ListView.isCurrentItem
                    onClicked: menu.launch(menu.resultsModel, index)
                }
                PC3.Label {
                    anchors.centerIn: parent
                    visible: results.count === 0
                    text: i18n("Nothing found")
                    color: "#8F8F8F"
                }
            }
        }

        // ------------------------------------------------------------ tiles
        Flickable {
            id: tiles
            property bool pending: false
            anchors { left: left.right; right: parent.right; top: parent.top; bottom: search.top; margins: 12; topMargin: 8 }
            visible: menu.query.length === 0
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            contentHeight: grid.y + grid.height

            // Many models report their rows one by one: rebuild once, when they are done.
            function later() {
                if (pending) return
                pending = true
                Qt.callLater(refresh)
            }
            function refresh() {
                pending = false
                const found = []
                for (let i = 0; i < scan.count; ++i) {
                    const app = scan.objectAt(i)
                    if (!app) continue
                    const at = menu.pinIndex(app.appId)
                    if (at >= 0) found.push({ order: at, row: app.index })
                }
                found.sort((a, b) => a.order - b.order || a.row - b.row)
                tileModel.clear()
                for (const f of found) tileModel.append({ row: f.row })
            }

            PC3.Label { id: tilesTitle; height: 32; verticalAlignment: Text.AlignVCenter; text: i18n("Pinned"); color: "#8F8F8F"; font.weight: Font.DemiBold }
            Grid {
                id: grid
                y: tilesTitle.height
                columns: 3
                spacing: 4
                Repeater {
                    model: tileModel
                    delegate: MouseArea {
                        id: tile
                        required property int row
                        readonly property var app: scan.objectAt(row)
                        width: Math.floor((tiles.width - 8) / 3)
                        height: width
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        Accessible.role: Accessible.Button
                        Accessible.name: app ? app.name : ""
                        scale: pressed ? 0.95 : 1
                        Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                        onClicked: mouse => {
                            if (mouse.button === Qt.RightButton) menu.openContext(tile, app ? app.appId : "")
                            else menu.launch(menu.appsModel, row)
                        }
                        Rectangle {
                            anchors.fill: parent
                            color: tile.containsMouse ? "#333333" : "#222222"
                            border.width: tile.containsMouse ? 1 : 0
                            border.color: "#6A6A6A"
                            Behavior on color { ColorAnimation { duration: 140 } }
                        }
                        Kirigami.Icon {
                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: -8
                            width: 40; height: 40
                            source: tile.app ? tile.app.picture : ""
                        }
                        PC3.Label {
                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 7 }
                            text: tile.app ? tile.app.name : ""
                            color: "#F5F5F5"
                            elide: Text.ElideRight
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                        }
                    }
                }
            }
        }

        // ------------------------------------------------------------ search
        PC3.TextField {
            id: search
            anchors { left: rail.right; right: parent.right; bottom: parent.bottom; rightMargin: 12; bottomMargin: 10 }
            height: 38
            placeholderText: i18n("Type here to search")
            focus: true
            onTextChanged: { results.currentIndex = 0; menu.powerOpen = false }
            Keys.onReturnPressed: if (results.count > 0) menu.launch(menu.resultsModel, Math.max(0, results.currentIndex))
            Keys.onDownPressed: results.incrementCurrentIndex()
            Keys.onUpPressed: results.decrementCurrentIndex()
            Keys.onEscapePressed: text.length > 0 ? clear() : menu.closeRequested()
        }

        // ------------------------------------------------------------ power
        Rectangle {
            anchors { left: rail.right; bottom: parent.bottom; bottomMargin: 4 }
            width: 210
            height: powerList.height + 12
            color: "#1F1F1F"
            border.color: "#3A3A3A"
            visible: opacity > 0
            opacity: menu.powerOpen ? 1 : 0
            transform: Translate { y: menu.powerOpen ? 0 : 14; Behavior on y { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } } }
            Behavior on opacity { NumberAnimation { duration: 150 } }
            Column {
                id: powerList
                x: 1; y: 6
                width: parent.width - 2
                Repeater {
                    model: [
                        { label: i18n("Lock"), icon: "system-lock-screen", cmd: "loginctl lock-session" },
                        { label: i18n("Sleep"), icon: "system-suspend", cmd: "systemctl suspend" },
                        { label: i18n("Shut down"), icon: "system-shutdown",
                          cmd: "dbus-send --session --type=method_call --dest=org.kde.LogoutPrompt /LogoutPrompt org.kde.LogoutPrompt.promptShutDown" },
                        { label: i18n("Restart"), icon: "system-reboot",
                          cmd: "dbus-send --session --type=method_call --dest=org.kde.LogoutPrompt /LogoutPrompt org.kde.LogoutPrompt.promptReboot" }
                    ]
                    delegate: StartRow {
                        required property var modelData
                        width: powerList.width
                        icon: modelData.icon
                        label: modelData.label
                        onClicked: menu.runCommand(modelData.cmd)
                    }
                }
            }
        }
    }
}
