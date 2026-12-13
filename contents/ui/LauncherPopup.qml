import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

Item {
    id: fullRoot
    required property var launcher

    readonly property real pad: Kirigami.Units.smallSpacing * 2
    readonly property bool iconsOnly: launcher.widgetConfig.cardDisplay === "icon-only"
    readonly property bool labelsOnly: launcher.widgetConfig.cardDisplay === "label-only"
    readonly property real cardHeight: Math.ceil(Kirigami.Units.gridUnit * 3.2 * (launcher.widgetConfig.compactCards ? 2 / 3 : 1))
    readonly property int columns: launcher.widgetConfig.gridColumns === 2 ? 2 : 1
    readonly property int rows: Math.ceil(launcher.cardsList.length / columns)
    property int cardRevision: 0
    readonly property real automaticCardWidth: {
        const revision = cardRevision;
        let widest = cardHeight;
        for (let i = 0; cardRepeater && i < cardRepeater.count; ++i) {
            const card = cardRepeater.itemAt(i);
            if (card)
                widest = Math.max(widest, card.measuredWidth);
        }
        return Math.ceil(widest);
    }
    readonly property real cardWidth: iconsOnly ? cardHeight : launcher.widgetConfig.cardWidthOverride > 0
        ? launcher.widgetConfig.cardWidthOverride : automaticCardWidth
    readonly property real screenWidth: Screen.desktopAvailableWidth
    readonly property real screenHeight: Screen.desktopAvailableHeight
    readonly property string titlebarMode: launcher.widgetConfig.popupTitlebar
    readonly property bool showTitlebar: titlebarMode !== "hidden"
    readonly property bool showHeaderIcon: titlebarMode === "icon-and-title" || titlebarMode === "icon-only"
    readonly property bool showHeaderTitle: titlebarMode === "icon-and-title" || titlebarMode === "title-only"
    readonly property real headerContentHeight: Math.max(headerIcon.implicitHeight, popupHeading.implicitHeight, titleMetrics.height)
    readonly property real headerHeight: showTitlebar ? headerContentHeight + 1 + pad * 2 : 0
    readonly property real heightLimit: Math.max(cardHeight + headerHeight + pad * 2,
        screenHeight - Kirigami.Units.gridUnit * 4)
    readonly property real gridContentHeight: rows ? Math.max(rows * cardHeight + (rows - 1) * pad, cardsGrid.implicitHeight) : emptyContent.implicitHeight
    readonly property real naturalHeight: Math.ceil(pad * 2 + headerHeight + cardsScroll.topPadding + cardsScroll.bottomPadding + gridContentHeight)
    readonly property bool needsScroll: gridContentHeight > cardsScroll.availableHeight + 0.5
    readonly property real naturalWidth: pad * 2 + cardsScroll.leftPadding + cardsScroll.rightPadding + Math.max(
        (showHeaderIcon ? headerIcon.implicitWidth : 0)
            + (showHeaderIcon && showHeaderTitle ? Kirigami.Units.smallSpacing : 0)
            + (showHeaderTitle ? titleMetrics.advanceWidth(popupHeading.text) : 0),
        rows ? columns * cardWidth + (columns - 1) * pad : emptyContent.implicitWidth)

    Layout.minimumWidth: Math.min(naturalWidth, Math.max(cardHeight, screenWidth - Kirigami.Units.gridUnit * 4))
    Layout.preferredWidth: Layout.minimumWidth
    Layout.maximumWidth: Layout.preferredWidth
    Layout.minimumHeight: Math.min(naturalHeight, heightLimit)
    Layout.preferredHeight: Layout.minimumHeight
    Layout.maximumHeight: Layout.preferredHeight
    implicitWidth: Layout.preferredWidth
    implicitHeight: Layout.preferredHeight

    FontMetrics {
        id: titleMetrics
        font: popupHeading.font
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: fullRoot.pad
        spacing: fullRoot.pad

        // Top Header Bar
        RowLayout {
            id: header
            visible: fullRoot.showTitlebar
            Layout.fillWidth: true
            Layout.minimumHeight: fullRoot.headerContentHeight
            Layout.preferredHeight: fullRoot.headerContentHeight
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Icon {
                id: headerIcon
                visible: fullRoot.showHeaderIcon
                source: launcher.widgetConfig.panelIcon || "view-grid"
                implicitWidth: Kirigami.Units.iconSizes.smallMedium
                implicitHeight: implicitWidth
            }

            Kirigami.Heading {
                id: popupHeading
                visible: fullRoot.showHeaderTitle
                level: 2
                text: launcher.widgetConfig.popupTitle
                elide: Text.ElideRight
                Layout.minimumWidth: 0
                Layout.fillWidth: true
            }
        }

        // Separator
        Rectangle {
            visible: fullRoot.showTitlebar
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            Layout.minimumHeight: 1
            Layout.maximumHeight: 1
            color: launcher.separatorColor
        }

        // Cards Grid View Area
        PlasmaComponents.ScrollView {
            id: cardsScroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth
            contentHeight: Math.max(availableHeight, fullRoot.gridContentHeight)
            QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff
            QQC2.ScrollBar.vertical.policy: QQC2.ScrollBar.AlwaysOff

            Flickable {
                id: cardsFlickable
                contentWidth: cardsScroll.availableWidth
                contentHeight: cardsScroll.contentHeight
                interactive: fullRoot.needsScroll
                boundsBehavior: Flickable.StopAtBounds
                flickableDirection: Flickable.VerticalFlick
                onInteractiveChanged: if (!interactive) contentY = 0

                // Empty state if no cards exist
                Item {
                    width: cardsScroll.availableWidth
                    height: emptyContent.implicitHeight
                    visible: launcher.cardsList.length === 0

                    ColumnLayout {
                        id: emptyContent
                        anchors.centerIn: parent
                        spacing: Kirigami.Units.largeSpacing

                        Kirigami.Icon {
                            Layout.alignment: Qt.AlignHCenter
                            source: "view-grid"
                            implicitWidth: Kirigami.Units.iconSizes.huge
                            implicitHeight: implicitWidth
                            opacity: 0.4
                        }

                        PlasmaComponents.Label {
                            Layout.alignment: Qt.AlignHCenter
                            text: i18n("No cards configured")
                            font.weight: Font.Bold
                            opacity: 0.7
                        }

                        PlasmaComponents.Label {
                            Layout.alignment: Qt.AlignHCenter
                            text: i18n("Right click widget and choose 'Configure QikDrawer…' to add cards.")
                            font.pointSize: Kirigami.Theme.smallFont.pointSize
                            opacity: 0.5
                        }
                    }
                }

                // Cards Grid Area (1 or 2 columns based on configuration)
                GridLayout {
                    id: cardsGrid
                    width: fullRoot.iconsOnly ? Math.min(cardsScroll.availableWidth, fullRoot.columns * fullRoot.cardHeight + (fullRoot.columns - 1) * columnSpacing) : cardsScroll.availableWidth
                    x: Math.max(0, (cardsScroll.availableWidth - width) / 2)
                    columns: (launcher.widgetConfig && launcher.widgetConfig.gridColumns === 2) ? 2 : 1
                    columnSpacing: Kirigami.Units.smallSpacing * 2
                    rowSpacing: Kirigami.Units.smallSpacing * 2
                    visible: launcher.cardsList.length > 0

                    Repeater {
                        id: cardRepeater
                        onItemAdded: (index, item) => fullRoot.cardRevision++
                        onItemRemoved: (index, item) => fullRoot.cardRevision++
                        model: launcher.cardsList

                        delegate: LauncherCard {
                            popup: fullRoot
                            grid: cardsGrid
                            launcher: fullRoot.launcher
                        }
                    }
                }
            }
        }
    }
}
