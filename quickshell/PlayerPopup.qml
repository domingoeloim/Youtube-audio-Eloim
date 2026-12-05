import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.Commons as Commons

// A transparent xdg-popup that leaves room for the panel's own neumorphic
// shadow. It mirrors the anchoring and dismissal behaviour of Ui.PopupCard,
// but owns its surface so the rounded, shadowed panel is not clipped by the
// shell's theme card.
PopupWindow {
  id: root

  required property Item anchorItem
  required property QtObject bar
  property var owner: null
  property bool open: false
  property int margin: Commons.Style.gapsOut
  property int shadowPadding: Commons.Style.space(18)
  property int contentWidth: Commons.Style.space(420)
  property int contentHeight: Commons.Style.space(312)

  default property alias contentItem: holder.children

  readonly property var coordinatorKey: owner || root
  readonly property var anchorWindow: anchorItem ? anchorItem.QsWindow.window : null
  readonly property string barPosition: bar ? bar.position : "top"
  readonly property real availableWidth: anchorWindow && anchorWindow.screen
    ? Math.max(120, anchorWindow.screen.width - margin * 2)
    : contentWidth
  readonly property real availableHeight: anchorWindow && anchorWindow.screen
    ? Math.max(120, anchorWindow.screen.height - margin * 2)
    : contentHeight
  readonly property real cardWidth: Math.min(contentWidth, availableWidth)
  readonly property real cardHeight: Math.min(contentHeight, availableHeight)

  implicitWidth: cardWidth + shadowPadding * 2
  implicitHeight: cardHeight + shadowPadding * 2
  visible: open || holder.opacity > 0
  color: "transparent"
  mask: Region { item: root.open ? holder : null }

  function close() {
    if (owner && "close" in owner) owner.close()
    else open = false
  }

  onOpenChanged: {
    if (!bar) return
    if (open) {
      if (typeof bar.requestPopout === "function") bar.requestPopout(coordinatorKey)
    } else if (bar.activePopout === coordinatorKey && typeof bar.releasePopout === "function") {
      bar.releasePopout(coordinatorKey)
    }
  }

  HyprlandFocusGrab {
    active: root.open
    windows: root.anchorWindow ? [root, root.anchorWindow] : [root]
    onCleared: root.close()
  }

  anchor {
    id: popupAnchor
    window: root.anchorWindow
    adjustment: PopupAdjustment.Slide
    edges: Edges.Top | Edges.Left
    gravity: Edges.Bottom | Edges.Right
    rect.width: 1
    rect.height: 1

    onAnchoring: {
      if (!root.anchorItem || !root.bar) return
      var target = root.anchorItem
      var window = target.QsWindow.window
      if (!window) return

      var w = root.implicitWidth
      var h = root.implicitHeight
      var localX = target.width / 2 - w / 2
      var localY = target.height + root.margin

      if (root.barPosition === "bottom") {
        localY = -h - root.margin
      } else if (root.barPosition === "left") {
        localX = target.width + root.margin
        localY = target.height / 2 - h / 2
      } else if (root.barPosition === "right") {
        localX = -w - root.margin
        localY = target.height / 2 - h / 2
      }

      var point = window.contentItem.mapFromItem(target, localX, localY)
      point.x = Math.max(0, Math.min(point.x, window.width - w))
      point.y = Math.max(0, Math.min(point.y, window.height - h))
      popupAnchor.rect.x = Math.round(point.x)
      popupAnchor.rect.y = Math.round(point.y)
    }
  }

  Item {
    id: holder
    x: root.shadowPadding
    y: root.shadowPadding
    width: root.cardWidth
    height: root.cardHeight
    opacity: root.open ? 1 : 0
    scale: root.open ? 1 : 0.985
    transformOrigin: root.barPosition === "bottom" ? Item.Bottom
      : root.barPosition === "left" ? Item.Left
      : root.barPosition === "right" ? Item.Right
      : Item.Top

    Behavior on opacity {
      NumberAnimation {
        duration: Commons.Style.duration(root.open ? 160 : 110)
        easing.type: Easing.OutCubic
      }
    }

    Behavior on scale {
      NumberAnimation {
        duration: Commons.Style.duration(root.open ? 160 : 110)
        easing.type: Easing.OutCubic
      }
    }

    Keys.onEscapePressed: function(event) {
      root.close()
      event.accepted = true
    }
  }
}
