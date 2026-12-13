import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: menuBadge
    required property string emblem
    implicitWidth: Kirigami.Units.iconSizes.small
    implicitHeight: implicitWidth
    radius: Math.max(2, Math.round(width * 0.24))
    color: "#454545"
    border.color: Kirigami.Theme.backgroundColor
    border.width: 1

    Column {
        anchors.centerIn: parent
        visible: menuBadge.emblem === "crossbars"
        spacing: Math.max(1, Math.floor(menuBadge.width / 9))
        Repeater {
            model: 3
            delegate: Rectangle {
                width: Math.max(3, Math.round(menuBadge.width * 0.50))
                height: Math.max(1, Math.round(menuBadge.width * 0.10))
                radius: height / 2
                color: "#ffffff"
            }
        }
    }
    // Draw the chevron at the same scale as the original crossbars.
    Item {
        anchors.fill: parent
        visible: menuBadge.emblem === "chevron"

        Repeater {
            model: [-1, 1]
            delegate: Rectangle {
                required property int modelData
                width: Math.max(3, Math.round(menuBadge.width * 0.40))
                height: Math.max(1, Math.round(menuBadge.width * 0.10))
                radius: height / 2
                color: "#ffffff"
                x: (menuBadge.width - width) / 2 + modelData * (width - height) / (2 * Math.SQRT2)
                y: (menuBadge.height - height) / 2
                rotation: modelData * 45
                antialiasing: true
            }
        }
    }

    Kirigami.Icon {
        anchors.centerIn: parent
        width: Math.max(1, Math.round(menuBadge.width * 0.78))
        height: width
        source: ({ "view-list": "view-list-icons", "favourite": "emblem-favorite", "arrow": "arrow-up" })[menuBadge.emblem] || ""
        fallback: menuBadge.emblem === "arrow" ? "go-up" : "unknown"
        visible: source !== ""
        roundToIconSize: false
        isMask: true
        color: menuBadge.emblem === "favourite" ? "#ffda65" : "#ffffff"
    }
}
