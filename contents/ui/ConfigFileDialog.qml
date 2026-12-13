import QtQuick
import QtQuick.Dialogs as QtDialogs

QtDialogs.FileDialog {
    title: i18n("Choose Icon Image")
    fileMode: QtDialogs.FileDialog.OpenFile
    nameFilters: ["Image files (*.png *.svg *.jpg *.jpeg *.webp)", "All files (*)"]
    property var onChosen: null
    onAccepted: {
        if (selectedFile && onChosen) {
            let path = selectedFile.toString();
            if (path.indexOf("file://") === 0) {
                path = decodeURIComponent(path.substring(7));
            }
            onChosen(path);
        }
    }
}
