import QtQuick
import QtQuick.Effects
import qs.Commons as Commons
import "Palette.js" as Palette

// A restrained neumorphic surface: one mid-tone face, a dark shadow on the
// bottom-right and a light highlight on the top-left. `inset` swaps the raised
// pair for a shallow gradient so fields still read as recessed controls.
Item {
  id: root

  default property alias contentData: content.data

  readonly property bool darkSurface: Palette.isDark(Commons.Color.popups.background)
  property color surfaceColor: Palette.surface(Commons.Color.popups.background)
  property color shadowColor: Palette.shadow(surfaceColor, darkSurface)
  property color highlightColor: Palette.highlight(surfaceColor, darkSurface)
  property color insetColor: Palette.insetSurface(surfaceColor, darkSurface)
  property real radius: 18
  property real padding: 0
  property bool raised: true
  property bool inset: false
  property bool interactive: false
  property bool hovered: false
  property bool pressed: false
  property color borderColor: "transparent"
  property int borderWidth: 0
  property real shadowOffsetX: 7
  property real shadowOffsetY: 9
  property real shadowBlur: 0.8
  property real highlightOffset: 5

  readonly property Gradient insetGradient: Gradient {
    GradientStop {
      position: 0.0
      color: Palette.mix(root.insetColor, "#000000", root.darkSurface ? 0.1 : 0.08)
    }
    GradientStop {
      position: 1.0
      color: Palette.mix(root.insetColor, "#ffffff", root.darkSurface ? 0.035 : 0.1)
    }
  }

  readonly property color faceColor: {
    if (inset) return insetColor
    if (pressed) return Palette.mix(surfaceColor, shadowColor, 0.22)
    if (interactive && hovered) {
      return Palette.mix(surfaceColor, "#ffffff", darkSurface ? 0.07 : 0.025)
    }
    return surfaceColor
  }

  MultiEffect {
    id: darkShadow
    anchors.fill: parent
    source: face
    visible: root.raised && !root.inset
    shadowEnabled: true
    shadowColor: root.shadowColor
    shadowOpacity: root.pressed ? 0.38 : 0.68
    shadowBlur: root.pressed ? 0.45 : root.shadowBlur
    shadowHorizontalOffset: root.pressed ? 2 : root.shadowOffsetX
    shadowVerticalOffset: root.pressed ? 2 : root.shadowOffsetY
    autoPaddingEnabled: true
  }

  MultiEffect {
    id: lightShadow
    anchors.fill: parent
    source: face
    visible: root.raised && !root.inset
    shadowEnabled: true
    shadowColor: root.highlightColor
    shadowOpacity: root.pressed ? 0.16 : 0.38
    shadowBlur: root.pressed ? 0.35 : 0.7
    shadowHorizontalOffset: root.pressed ? -1 : -root.highlightOffset
    shadowVerticalOffset: root.pressed ? -1 : -root.highlightOffset
    autoPaddingEnabled: true
  }

  Rectangle {
    id: face
    anchors.fill: parent
    radius: root.radius
    color: root.faceColor
    border.width: root.borderWidth
    border.color: root.borderColor
    gradient: root.inset ? root.insetGradient : null

    Behavior on color {
      enabled: !root.inset
      ColorAnimation { duration: 110 }
    }
  }

  Item {
    id: content
    anchors.fill: parent
    anchors.margins: root.padding
  }
}
