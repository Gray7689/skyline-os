// A flat taskbar button that fades on hover and dips a little when pressed.
import QtQuick

MouseArea {
    id: button

    property bool current: false
    property string label
    default property alias content: holder.data

    hoverEnabled: true
    Accessible.role: Accessible.Button
    Accessible.name: label

    Rectangle {
        anchors.fill: parent
        color: "#FFFFFF"
        opacity: button.pressed ? 0.22 : button.containsMouse || button.current ? 0.13 : 0
        Behavior on opacity { NumberAnimation { duration: 140 } }
    }
    Item {
        id: holder
        anchors.fill: parent
        scale: button.pressed ? 0.86 : 1
        Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
    }
}
