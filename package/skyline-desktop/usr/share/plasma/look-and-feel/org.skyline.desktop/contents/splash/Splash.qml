// VorcaOS login splash: the white logo on black, with five dots running in a circle.
import QtQuick

Rectangle {
    id: root
    color: "black"

    // Set by Plasma while the desktop loads (1 to 6).
    property int stage

    Image {
        id: logo
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -50
        source: "images/logo.svg"
        sourceSize.width: 150
        sourceSize.height: 150
        opacity: 0
        scale: 0.94
        NumberAnimation on opacity { to: 1; duration: 500; easing.type: Easing.OutCubic }
        NumberAnimation on scale { to: 1; duration: 700; easing.type: Easing.OutCubic }
    }

    Item {
        width: 44
        height: 44
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: logo.bottom
        anchors.topMargin: 70
        Repeater {
            model: 5
            Item {
                id: arm
                required property int index
                anchors.fill: parent
                Rectangle { x: 20; width: 5; height: 5; radius: 2.5; color: "white" }
                SequentialAnimation on rotation {
                    loops: Animation.Infinite
                    PauseAnimation { duration: arm.index * 110 }
                    NumberAnimation { from: 0; to: 360; duration: 1300; easing.type: Easing.InOutCubic }
                    PauseAnimation { duration: (5 - arm.index) * 110 }
                }
            }
        }
    }
}
