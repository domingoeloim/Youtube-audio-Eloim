import QtQuick

Item {
  id: root

  property string kind: "headphones"
  property color color: "white"
  property real pixelSize: 20
  property bool spinning: false

  readonly property string glyph: {
    if (kind === "headphones") return "\uf025"
    if (kind === "rewind") return "\uf0e2"
    if (kind === "forward") return "\uf01e"
    if (kind === "play") return "\uf04b"
    if (kind === "pause") return "\uf04c"
    if (kind === "clipboard") return "\uf0c5"
    if (kind === "pip") return "\uf2d2"
    if (kind === "link") return "\uf0c1"
    if (kind === "download") return "\uf019"
    if (kind === "film") return "\uf008"
    if (kind === "music") return "\uf001"
    if (kind === "spinner") return "\uf110"
    return ""
  }

  Text {
    id: glyphText
    anchors.centerIn: parent
    text: root.glyph
    color: root.color
    font.family: "Font Awesome 7 Free"
    font.weight: Font.Black
    font.pixelSize: root.pixelSize
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
  }

  RotationAnimator {
    target: glyphText
    from: 0
    to: 360
    duration: 900
    loops: Animation.Infinite
    running: root.spinning && root.kind === "spinner"
  }

  Text {
    visible: root.kind === "headphones"
    anchors.centerIn: parent
    anchors.verticalCenterOffset: -root.pixelSize * 0.02
    text: "\uf001"
    color: root.color
    font.family: "Font Awesome 7 Free"
    font.weight: Font.Black
    font.pixelSize: root.pixelSize * 0.48
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
  }

  Text {
    visible: root.kind === "rewind" || root.kind === "forward"
    anchors.centerIn: parent
    anchors.verticalCenterOffset: root.pixelSize * 0.03
    text: "30"
    color: root.color
    font.family: "Font Awesome 7 Free"
    font.weight: Font.Black
    font.pixelSize: root.pixelSize * 0.44
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
  }
}
