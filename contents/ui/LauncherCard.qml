import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Rectangle {
    id: cardDelegate
    required property Item popup
    required property Item grid
    required property var launcher
    required property var modelData
    required property int index

    Layout.fillWidth: true
    Layout.preferredWidth: grid.columns === 2
        ? (grid.width - grid.columnSpacing) / 2
        : grid.width
    Layout.maximumWidth: popup.iconsOnly ? popup.cardHeight : grid.columns === 2
        ? (grid.width - grid.columnSpacing) / 2
        : -1
    readonly property real measuredWidth: popup.iconsOnly ? popup.cardHeight : Math.ceil(labelMeasure.implicitWidth + cardLabel.leftPadding + cardLabel.rightPadding
        + (popup.labelsOnly ? 0 : popup.cardHeight + 1) + 2 * popup.pad + 2 * border.width + 2)
    implicitWidth: measuredWidth
    implicitHeight: popup.cardHeight
    Layout.minimumHeight: popup.cardHeight
    Layout.preferredHeight: popup.cardHeight
    Layout.maximumHeight: popup.cardHeight
    Layout.minimumWidth: 0

    radius: 10
    color: {
        if (cardMouseArea.containsPress) {
            return Qt.rgba(Kirigami.Theme.highlightColor.r, Kirigami.Theme.highlightColor.g, Kirigami.Theme.highlightColor.b, 0.25);
        }
        if (cardMouseArea.containsMouse) {
            return Qt.rgba(Kirigami.Theme.highlightColor.r, Kirigami.Theme.highlightColor.g, Kirigami.Theme.highlightColor.b, 0.12);
        }
        return Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.06);
    }

    border.width: 1
    border.color: cardMouseArea.containsMouse
                  ? Kirigami.Theme.highlightColor
                  : launcher.cardBorderColor

    Behavior on color {
        ColorAnimation { duration: Kirigami.Units.shortDuration }
    }
    Behavior on border.color {
        ColorAnimation { duration: Kirigami.Units.shortDuration }
    }

    MouseArea {
        id: cardMouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: {
            const cmd = cardDelegate.modelData ? cardDelegate.modelData.command : "";
            launcher.expanded = false;
            launcher.runCommandDelayed(cmd);
        }
    }

    QQC2.ToolTip.visible: popup.iconsOnly && cardMouseArea.containsMouse
    QQC2.ToolTip.text: cardLabel.text
    QQC2.ToolTip.delay: 600

    Text {
        id: labelMeasure
        visible: false
        text: cardLabel.text
        font: cardLabel.font
        textFormat: cardLabel.textFormat
        wrapMode: Text.NoWrap
        elide: Text.ElideNone
    }

    // Card content
    RowLayout {
        id: cardContent
        anchors.fill: parent
        anchors.margins: cardDelegate.border.width
        spacing: 0

        // Left: Custom Icon
        Item {
            visible: !popup.labelsOnly
            Layout.preferredWidth: popup.cardHeight - (popup.iconsOnly ? 2 * cardDelegate.border.width : 0)
            Layout.fillWidth: popup.iconsOnly
            Layout.fillHeight: true

            Kirigami.Icon {
                anchors.centerIn: parent
                width: launcher.widgetConfig.standardCardIcons
                    ? Math.max(0, Math.min(parent.height, parent.width) - 4)
                    : Math.min(Kirigami.Units.iconSizes.medium, parent.height - Kirigami.Units.smallSpacing * 2, parent.width - Kirigami.Units.smallSpacing * 2)
                height: width
                source: cardDelegate.modelData.icon || "application-x-executable"
            }
        }

        // Center: Thin Vertical Line
        Rectangle {
            visible: !popup.iconsOnly && !popup.labelsOnly
            Layout.preferredWidth: 1
            Layout.fillHeight: true
            Layout.topMargin: Kirigami.Units.smallSpacing * 1.5
            Layout.bottomMargin: Kirigami.Units.smallSpacing * 1.5
            color: launcher.separatorColor
        }

        // Right: User Label
        RowLayout {
            visible: !popup.iconsOnly
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: Kirigami.Units.smallSpacing * 2
            Layout.rightMargin: Kirigami.Units.smallSpacing * 2

            PlasmaComponents.Label {
                id: cardLabel
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.preferredWidth: implicitWidth
                Layout.alignment: Qt.AlignVCenter
                text: cardDelegate.modelData.title || "WIDGET"
                font.weight: Font.DemiBold
                font.pointSize: Kirigami.Theme.defaultFont.pointSize
                elide: Text.ElideRight
                color: Kirigami.Theme.textColor
            }
        }
    }
}
