import QtQuick
import qs

Text {
    color: Theme.silver
    font.family: Theme.fontUi
    font.pixelSize: Style.body
    font.features: { "tnum": 1, "cv11": 1 }
    renderType: Text.NativeRendering
    elide: Text.ElideRight
}
