import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Rectangle {
    id: cardConfigItem
    required property var editor
    required property int cardCount
    required property var iconDialog
    required property var fileDialog
    required property int index
    required property string title
    required property string icon
    required property string command

    Layout.fillWidth: true
    implicitHeight: cardInnerLayout.implicitHeight + Kirigami.Units.smallSpacing * 4

    radius: 8
    color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.04)
    border.width: 1
    border.color: editor.separatorColor

    ColumnLayout {
        id: cardInnerLayout
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing * 2
        spacing: Kirigami.Units.smallSpacing

        // Card item header (Index + Reorder/Delete buttons)
        RowLayout {
            Layout.fillWidth: true

            Kirigami.Heading {
                level: 4
                text: i18n("Card #%1", cardConfigItem.index + 1)
                Layout.fillWidth: true
            }

            QQC2.Button {
                icon.name: "document-import"
                text: i18n("Import Application…")
                onClicked: editor.importApplication(cardConfigItem.index)
            }

            QQC2.Button {
                icon.name: "go-up"
                display: QQC2.AbstractButton.IconOnly
                enabled: cardConfigItem.index > 0
                QQC2.ToolTip.visible: hovered
                QQC2.ToolTip.text: i18n("Move Up")
                onClicked: editor.moveUp(cardConfigItem.index)
            }

            QQC2.Button {
                icon.name: "go-down"
                display: QQC2.AbstractButton.IconOnly
                enabled: cardConfigItem.index < cardCount - 1
                QQC2.ToolTip.visible: hovered
                QQC2.ToolTip.text: i18n("Move Down")
                onClicked: editor.moveDown(cardConfigItem.index)
            }

            QQC2.Button {
                icon.name: "edit-delete"
                display: QQC2.AbstractButton.IconOnly
                QQC2.ToolTip.visible: hovered
                QQC2.ToolTip.text: i18n("Delete Card")
                onClicked: editor.removeCard(cardConfigItem.index)
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.08)
        }

        // Label input
        RowLayout {
            Layout.fillWidth: true

            QQC2.Label {
                text: i18n("Label:")
                Layout.minimumWidth: Kirigami.Units.gridUnit * 5
            }

            QQC2.TextField {
                text: cardConfigItem.title
                placeholderText: "WIDGET"
                Layout.fillWidth: true
                onTextChanged: {
                    if (cardConfigItem.title !== text) {
                        editor.updateCardField(cardConfigItem.index, "title", text);
                    }
                }
            }
        }

        // Icon selection
        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            QQC2.Label {
                text: i18n("Icon:")
                Layout.minimumWidth: Kirigami.Units.gridUnit * 5
            }

            Rectangle {
                width: 32
                height: 32
                radius: 4
                color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.08)
                border.width: 1
                border.color: editor.separatorColor

                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: 22
                    height: 22
                    source: cardConfigItem.icon || "application-x-executable"
                }
            }

            QQC2.TextField {
                id: cardIconInput
                text: cardConfigItem.icon
                placeholderText: "application-x-executable"
                Layout.fillWidth: true
                onTextChanged: {
                    if (cardConfigItem.icon !== text) {
                        editor.updateCardField(cardConfigItem.index, "icon", text);
                    }
                }
            }

            QQC2.Button {
                icon.name: "preferences-desktop-icons"
                text: i18n("System…")
                onClicked: {
                    iconDialog.onChosen = function(name) {
                        editor.updateCardField(cardConfigItem.index, "icon", name);
                    };
                    iconDialog.open();
                }
            }

            QQC2.Button {
                icon.name: "document-open"
                text: i18n("File…")
                onClicked: {
                    fileDialog.onChosen = function(path) {
                        editor.updateCardField(cardConfigItem.index, "icon", path);
                    };
                    fileDialog.open();
                }
            }
        }

        // Bash Command input
        RowLayout {
            Layout.fillWidth: true

            QQC2.Label {
                text: i18n("Command:")
                Layout.minimumWidth: Kirigami.Units.gridUnit * 5
            }

            QQC2.TextField {
                text: cardConfigItem.command
                placeholderText: i18n("Bash command (e.g. konsole)")
                Layout.fillWidth: true
                onTextChanged: {
                    if (cardConfigItem.command !== text) {
                        editor.updateCardField(cardConfigItem.index, "command", text);
                    }
                }
            }
        }
    }
}
