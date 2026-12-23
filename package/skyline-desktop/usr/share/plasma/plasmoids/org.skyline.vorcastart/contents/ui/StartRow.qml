// One line in the Start menu: icon, name and (for search results) what it is.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

MouseArea {
    id: row

    property var icon
    property string label
    property string detail: ""
    property bool current: false

    height: 40
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    Accessible.role: Accessible.Button
    Accessible.name: label

    Rectangle {
        anchors.fill: parent
        color: "#FFFFFF"
        opacity: row.pressed ? 0.2 : row.containsMouse || row.current ? 0.11 : 0
        Behavior on opacity { NumberAnimation { duration: 110 } }
    }
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 12
        Kirigami.Icon { source: row.icon; Layout.preferredWidth: 26; Layout.preferredHeight: 26 }
        PC3.Label { text: row.label; color: "#F5F5F5"; elide: Text.ElideRight; Layout.fillWidth: true }
        PC3.Label {
            visible: text.length > 0
            text: row.detail
            color: "#8F8F8F"
            elide: Text.ElideRight
            Layout.maximumWidth: 220
        }
    }
}
