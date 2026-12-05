import QtQuick
import QtQuick.Controls
import qs.Commons as Commons
import "Palette.js" as Palette

SoftSurface {
  id: root

  property string iconKind: ""
  property string text: ""
  property string subtitle: ""
  property string tooltipText: ""
  property color ink: Commons.Color.popups.text
  property color accentColor: Commons.Color.accent
  property bool circle: false
  property bool focusable: true
  property bool spinning: false
  property real iconSize: 18
  property real fontSize: Commons.Style.font.body
  property real horizontalPadding: 10
  property real verticalPadding: 8

  signal clicked()

  interactive: true
  hovered: mouse.containsMouse
  pressed: mouse.pressed
  raised: true
  radius: circle ? Math.min(width, height) / 2 : 12
  opacity: enabled ? 1 : 0.45
  activeFocusOnTab: focusable && enabled

  Accessible.role: Accessible.Button
  Accessible.name: root.tooltipText !== "" ? root.tooltipText : root.text
  Accessible.description: root.subtitle

  function activate() {
    if (enabled) clicked()
  }

  Keys.onReturnPressed: activate()
  Keys.onEnterPressed: activate()
  Keys.onSpacePressed: activate()

  MouseArea {
    id: mouse
    anchors.fill: parent
    enabled: root.enabled
    hoverEnabled: true
    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    onPressed: root.forceActiveFocus()
    onClicked: root.activate()
  }

  Rectangle {
    anchors.fill: parent
    anchors.margins: -3
    radius: root.radius + 3
    color: "transparent"
    border.width: 2
    border.color: root.accentColor
    visible: root.activeFocus
  }

  Icon {
    id: centeredIcon
    visible: root.text === "" && root.subtitle === ""
    anchors.centerIn: parent
    width: Math.min(parent.width, root.iconSize)
    height: width
    kind: root.iconKind
    pixelSize: root.iconSize
    color: root.ink
    spinning: root.spinning
  }

  Row {
    id: textRow
    visible: root.text !== "" || root.subtitle !== ""
    anchors.fill: parent
    anchors.leftMargin: root.horizontalPadding
    anchors.rightMargin: root.horizontalPadding
    anchors.topMargin: root.verticalPadding
    anchors.bottomMargin: root.verticalPadding
    spacing: 10

    Icon {
      id: rowIcon
      visible: root.iconKind !== ""
      width: root.iconSize
      height: width
      anchors.verticalCenter: parent.verticalCenter
      kind: root.iconKind
      pixelSize: root.iconSize
      color: root.ink
      spinning: root.spinning
    }

    Column {
      width: Math.max(0, parent.width - (rowIcon.visible ? rowIcon.width + parent.spacing : 0))
      anchors.verticalCenter: parent.verticalCenter
      spacing: 1

      Text {
        width: parent.width
        text: root.text
        color: root.ink
        font.family: Commons.Style.font.family
        font.pixelSize: root.fontSize
        font.bold: true
        elide: Text.ElideRight
        textFormat: Text.PlainText
        visible: root.text !== ""
      }

      Text {
        width: parent.width
        text: root.subtitle
        color: Palette.muted(root.ink, root.surfaceColor)
        font.family: Commons.Style.font.family
        font.pixelSize: Commons.Style.font.bodySmall
        elide: Text.ElideRight
        textFormat: Text.PlainText
        visible: root.subtitle !== ""
      }
    }
  }

  ToolTip.visible: root.tooltipText !== "" && mouse.containsMouse
  ToolTip.text: root.tooltipText
  ToolTip.delay: 450
}
