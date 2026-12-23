// VorcaOS Start (Plasma widget): the Start button, the search box and Task View in the taskbar.
// Clicking Start or the search box, or pressing the Meta/Windows key, opens the Start menu.
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PC3
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.private.kicker as Kicker
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    property string userName: ""
    property string query: ""
    readonly property var appsModel: rootModel.count > 0 ? rootModel.modelForRow(0) : null

    signal opened()

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: compactRepresentation
    toolTipMainText: i18n("Start")
    toolTipSubText: ""

    Kicker.RootModel {
        id: rootModel
        autoPopulate: false
        appletInterface: root
        flat: true
        sorted: true
        showSeparators: false
        showTopLevelItems: false
        showAllApps: true
        showAllAppsCategorized: false
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false
        Component.onCompleted: refresh()
    }

    Kicker.RunnerModel {
        id: runnerModel
        appletInterface: root
        mergeResults: true
        query: root.expanded ? root.query : ""
    }

    P5Support.DataSource {
        id: shell
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            if (source.indexOf("getent passwd") >= 0) root.userName = (data["stdout"] || "").trim()
            disconnectSource(source)
        }
    }
    function run(command) {
        shell.connectSource(command)
    }

    Component.onCompleted: {
        run("sh -c 'n=$(getent passwd \"$USER\" | cut -d: -f5 | cut -d, -f1); echo \"${n:-$USER}\"'")
    }
    onExpandedChanged: if (expanded) opened()

    compactRepresentation: RowLayout {
        id: bar
        spacing: 0
        readonly property int buttonWidth: Math.max(36, Math.round(height * 1.1))
        readonly property int searchWidth: Plasmoid.configuration.showSearch ? Kirigami.Units.gridUnit * 15 : 0
        Layout.minimumWidth: buttonWidth * 2 + searchWidth
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth

        TaskButton {
            Layout.fillHeight: true
            Layout.preferredWidth: bar.buttonWidth
            current: root.expanded
            label: i18n("Start")
            onClicked: root.expanded = !root.expanded
            Kirigami.Icon {
                anchors.centerIn: parent
                width: Math.round(Math.min(parent.height * 0.52, 24))
                height: width
                source: "vorca-start"
            }
        }

        // Looks like a text box; typing happens in the Start menu that it opens.
        MouseArea {
            id: searchBox
            visible: Plasmoid.configuration.showSearch
            Layout.fillHeight: true
            Layout.preferredWidth: bar.searchWidth
            Layout.topMargin: 3
            Layout.bottomMargin: 3
            hoverEnabled: true
            cursorShape: Qt.IBeamCursor
            Accessible.role: Accessible.Button
            Accessible.name: placeholder.text
            onClicked: root.expanded = !root.expanded
            Rectangle {
                anchors.fill: parent
                color: searchBox.containsMouse || root.expanded ? "#2A2A2A" : "#1C1C1C"
                border.width: 1
                border.color: root.expanded ? "#E6E6E6" : "#3A3A3A"
                Behavior on color { ColorAnimation { duration: 140 } }
                Behavior on border.color { ColorAnimation { duration: 140 } }
            }
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 10
                Kirigami.Icon {
                    source: "search-symbolic"
                    color: "#CFCFCF"
                    isMask: true
                    Layout.preferredWidth: 16
                    Layout.preferredHeight: 16
                }
                PC3.Label {
                    id: placeholder
                    Layout.fillWidth: true
                    text: i18n("Type here to search")
                    color: "#B4B4B4"
                    elide: Text.ElideRight
                }
            }
        }

        TaskButton {
            Layout.fillHeight: true
            Layout.preferredWidth: bar.buttonWidth
            label: i18n("Task View")
            onClicked: root.run("dbus-send --session --type=method_call --dest=org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut string:Overview")
            Item {
                anchors.centerIn: parent
                width: 20
                height: 14
                Rectangle { width: 13; height: 14; color: "transparent"; border.color: "#F5F5F5"; border.width: 1.4 }
                Rectangle { x: 16; width: 4; height: 5; color: "#F5F5F5" }
                Rectangle { x: 16; y: 9; width: 4; height: 5; color: "#F5F5F5" }
            }
        }
    }

    fullRepresentation: StartMenu {
        id: menu
        appsModel: root.appsModel
        resultsModel: runnerModel.count > 0 ? runnerModel.modelForRow(0) : null
        userName: root.userName
        pins: Plasmoid.configuration.pins
        onPinsEdited: list => Plasmoid.configuration.pins = list
        onQueryChanged: root.query = query
        onLaunch: (model, row) => {
            model.trigger(row, "", null)
            root.expanded = false
        }
        onRunCommand: command => {
            root.run(command)
            root.expanded = false
        }
        onCloseRequested: root.expanded = false
        Connections {
            target: root
            function onOpened() { menu.reset() }
        }
        Component.onCompleted: if (root.expanded) reset()
    }
}
