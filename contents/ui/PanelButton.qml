import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

MouseArea {
    id: compactRoot
    required property var launcher

    readonly property bool standardSize: launcher.widgetConfig.standardTaskbarIcon
    readonly property string emblem: launcher.widgetConfig.taskbarEmblem

    Layout.minimumWidth: Kirigami.Units.iconSizes.medium
    Layout.minimumHeight: Kirigami.Units.iconSizes.medium
    Layout.preferredWidth: Layout.minimumWidth
    Layout.preferredHeight: Layout.minimumHeight

    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    onClicked: {
        launcher.expanded = !launcher.expanded;
    }

    Rectangle {
        anchors.fill: parent
        radius: Kirigami.Units.cornerRadius
        color: compactRoot.containsMouse || launcher.expanded
               ? Kirigami.Theme.highlightColor
               : "transparent"
        opacity: compactRoot.containsPress ? 0.35 : (compactRoot.containsMouse || launcher.expanded ? 0.2 : 0)
        Behavior on opacity {
            NumberAnimation { duration: Kirigami.Units.shortDuration }
        }
    }

    Kirigami.Icon {
        id: panelIcon
        anchors.centerIn: parent
        width: Math.max(0, Math.min(parent.width, parent.height) - (compactRoot.standardSize ? 0 : Kirigami.Units.smallSpacing * 2))
        height: width
        source: launcher.widgetConfig.panelIcon || "view-grid"
    }

    // Overlay an emblem without reserving any space around the icon.
    TaskbarEmblem {
        anchors.right: panelIcon.right
        anchors.bottom: panelIcon.bottom
        width: Math.min(panelIcon.width, Math.max(10, Math.round(panelIcon.width * 0.40)))
        height: width
        emblem: compactRoot.emblem
        visible: emblem !== "none" && panelIcon.width >= 10
    }
}
