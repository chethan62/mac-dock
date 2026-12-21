import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_launchers: launchers.text
    property alias cfg_iconSize: iconSize.value
    property alias cfg_maxZoom: maxZoom.value
    property alias cfg_spread: spread.value
    property alias cfg_spacing: spacing.value

    Kirigami.FormLayout {
        QQC2.ScrollView {
            Kirigami.FormData.label: i18n("Launchers (JSON):")
            implicitWidth: 420
            implicitHeight: 190
            QQC2.TextArea {
                id: launchers
                wrapMode: TextEdit.WrapAnywhere
                font.family: "monospace"
            }
        }
        QQC2.Label {
            Kirigami.FormData.label: " "
            opacity: 0.7
            font: Kirigami.Theme.smallFont
            wrapMode: Text.Wrap
            text: i18n("[\"applications:org.kde.dolphin.desktop\", \"applications:firefox.desktop\"]")
        }
        QQC2.SpinBox {
            id: iconSize
            Kirigami.FormData.label: i18n("Icon size:")
            from: 20
            to: 64
        }
        QQC2.SpinBox {
            id: maxZoom
            Kirigami.FormData.label: i18n("Max zoom (%):")
            from: 0
            to: 120
            stepSize: 10
        }
        QQC2.SpinBox {
            id: spread
            Kirigami.FormData.label: i18n("Zoom spread (px):")
            from: 20
            to: 300
            stepSize: 10
        }
        QQC2.SpinBox {
            id: spacing
            Kirigami.FormData.label: i18n("Spacing:")
            from: 0
            to: 30
        }
    }
}
