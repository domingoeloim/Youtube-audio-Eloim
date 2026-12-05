import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import Quickshell
import qs.Commons as Commons
import qs.Ui as Ui
import "Palette.js" as Palette

SoftSurface {
  id: panel

  property string currentTitle: ""
  property string currentUrl: ""
  property string thumbnailUrl: ""
  property bool hasPlayback: false
  property bool playing: false
  property real progress: 0
  property string positionLabel: "0:00"
  property string durationLabel: "0:00"
  property string message: ""
  property string messageTone: "info"
  property bool downloading: false
  property string downloadFormat: ""
  property bool busy: false

  property string localError: ""
  property bool downloadMenuOpen: false

  readonly property color canvas: Commons.Color.popups.background
  readonly property color ink: Commons.Color.popups.text
  readonly property color accentColor: Commons.Color.accent
  readonly property color accentInkColor: Palette.accentInk(accentColor)
  readonly property color mutedColor: Palette.muted(ink, surfaceColor)
  readonly property color raisedColor: darkSurface
    ? Palette.mix(surfaceColor, "#ffffff", 0.05)
    : Palette.mix(surfaceColor, "#ffffff", 0.42)
  readonly property color fieldColor: insetColor
  readonly property bool artReady: thumbnailUrl !== "" && artImage.status === Image.Ready
  readonly property string downloadTarget: {
    var typed = searchField.text.trim()
    if (isYoutubeUrl(typed)) return typed
    return isYoutubeUrl(currentUrl) ? currentUrl : ""
  }
  readonly property string downloadSourceLabel: {
    if (downloadTarget === "" || downloadTarget !== currentUrl) return "Lien collé"
    return currentTitle !== "" ? "Depuis : " + currentTitle : "Lecture en cours"
  }
  readonly property string displayMessage: localError !== "" ? localError : message
  readonly property color messageColor: localError !== "" || messageTone === "error"
    ? Commons.Color.urgent
    : (messageTone === "success" ? accentColor : ink)

  signal playRequested(string url)
  signal controlRequested(string action)
  signal downloadRequested(string url, string format)
  signal closeRequested()

  radius: 24
  padding: 18
  shadowOffsetX: 10
  shadowOffsetY: 14
  shadowBlur: 0.92
  highlightOffset: 6

  function plain(value) {
    return String(value || "").replace(/</g, "‹").replace(/>/g, "›")
  }

  function isYoutubeUrl(value) {
    return /^https?:\/\/(?:www\.|m\.|music\.)?youtube\.com(?:[/:?#]|$)|^https?:\/\/youtu\.be(?:[/:?#]|$)/i.test(String(value || ""))
  }

  function focusSearch() {
    Qt.callLater(function() { searchField.forceActiveFocus() })
  }

  function closeMenus() {
    downloadMenuOpen = false
  }

  function pasteClipboard() {
    var clipboard = String(Quickshell.clipboardText || "").trim()
    if (!clipboard) {
      localError = "Le presse-papiers est vide."
      return
    }
    searchField.text = clipboard
    localError = ""
    searchField.forceActiveFocus()
  }

  function requestPlay() {
    var value = searchField.text.trim()
    if (!isYoutubeUrl(value)) {
      localError = "Saisis une URL YouTube valide."
      return
    }
    localError = ""
    downloadMenuOpen = false
    playRequested(value)
  }

  function toggleDownloadMenu() {
    if (downloading) return
    if (downloadMenuOpen) {
      downloadMenuOpen = false
      searchField.forceActiveFocus()
      return
    }
    if (downloadTarget === "") {
      localError = "Colle une URL YouTube ou lance une lecture."
      return
    }
    localError = ""
    downloadMenuOpen = true
    Qt.callLater(function() { mp4Button.forceActiveFocus() })
  }

  function startDownload(format) {
    if (downloadTarget === "") {
      localError = "Colle une URL YouTube ou lance une lecture."
      return
    }
    localError = ""
    downloadMenuOpen = false
    Qt.callLater(function() { searchField.forceActiveFocus() })
    downloadRequested(downloadTarget, format)
  }

  Keys.onEscapePressed: function(event) {
    if (downloadMenuOpen) {
      downloadMenuOpen = false
      searchField.forceActiveFocus()
    } else {
      closeRequested()
    }
    event.accepted = true
  }

  Item {
    id: header
    width: parent.width
    height: 38

    SoftSurface {
      id: logo
      width: 38
      height: 38
      radius: 12
      surfaceColor: panel.raisedColor
      shadowColor: panel.shadowColor
      highlightColor: panel.highlightColor

      Icon {
        anchors.centerIn: parent
        width: 21
        height: width
        kind: "headphones"
        pixelSize: 20
        color: panel.ink
      }
    }

    Text {
      id: title
      anchors.left: logo.right
      anchors.leftMargin: 12
      anchors.top: parent.top
      anchors.topMargin: 1
      text: "YouTube Audio"
      color: panel.ink
      font.family: Commons.Style.font.family
      font.pixelSize: Commons.Style.font.title
      font.bold: true
    }

    Text {
      anchors.left: title.left
      anchors.top: title.bottom
      anchors.topMargin: 1
      text: "Audio · Téléchargement"
      color: panel.mutedColor
      font.family: Commons.Style.font.family
      font.pixelSize: Commons.Style.font.caption
    }

    Text {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      text: "Maeder Eloim"
      color: panel.mutedColor
      font.family: Commons.Style.font.family
      font.pixelSize: Commons.Style.font.caption
    }
  }

  SoftSurface {
    id: searchBox
    y: header.height + 14
    width: parent.width
    height: 48
    radius: 16
    inset: true
    raised: false
    surfaceColor: panel.fieldColor
    borderWidth: 1
    borderColor: panel.localError !== ""
      ? Commons.Color.urgent
      : (searchField.activeFocus
        ? panel.accentColor
        : Palette.mix(panel.fieldColor, panel.highlightColor, 0.45))

    Icon {
      id: linkIcon
      anchors.left: parent.left
      anchors.leftMargin: 14
      anchors.verticalCenter: parent.verticalCenter
      width: 18
      height: width
      kind: "link"
      pixelSize: 17
      color: panel.mutedColor
    }

    Ui.TextField {
      id: searchField
      anchors.left: linkIcon.right
      anchors.leftMargin: 10
      anchors.right: actions.left
      anchors.rightMargin: 8
      anchors.verticalCenter: parent.verticalCenter
      height: parent.height
      background: null
      foreground: panel.ink
      accent: panel.accentColor
      horizontalPadding: 0
      verticalPadding: 0
      font.pixelSize: Commons.Style.font.subtitle
      placeholderText: "Colle une URL YouTube…"
      selectByMouse: true
      onAccepted: panel.requestPlay()
      onTextEdited: panel.localError = ""
      Keys.onPressed: function(event) {
        if (event.key === Qt.Key_V && (event.modifiers & Qt.ControlModifier)) {
          panel.pasteClipboard()
          event.accepted = true
        }
      }
    }

    Row {
      id: actions
      anchors.right: parent.right
      anchors.rightMargin: 6
      anchors.verticalCenter: parent.verticalCenter
      spacing: 6

      SoftButton {
        width: 34
        height: 34
        surfaceColor: panel.raisedColor
        shadowColor: panel.shadowColor
        highlightColor: panel.highlightColor
        accentColor: panel.accentColor
        ink: panel.ink
        iconKind: "clipboard"
        iconSize: 15
        tooltipText: "Coller depuis le presse-papiers"
        onClicked: panel.pasteClipboard()
      }

      SoftButton {
        width: 34
        height: 34
        surfaceColor: panel.raisedColor
        shadowColor: panel.shadowColor
        highlightColor: panel.highlightColor
        accentColor: panel.accentColor
        ink: panel.ink
        iconKind: panel.downloading ? "spinner" : "download"
        spinning: panel.downloading
        iconSize: 15
        enabled: panel.downloadTarget !== "" && !panel.downloading && !panel.busy
        tooltipText: panel.downloading
          ? "Téléchargement " + panel.downloadFormat.toUpperCase() + "…"
          : "Télécharger le lien (MP4 ou MP3)"
        onClicked: panel.toggleDownloadMenu()
      }

      SoftButton {
        width: 36
        height: 36
        circle: true
        surfaceColor: enabled ? panel.accentColor : panel.raisedColor
        shadowColor: enabled
          ? Palette.shadow(panel.accentColor, panel.darkSurface)
          : panel.shadowColor
        highlightColor: enabled
          ? Palette.highlight(panel.accentColor, panel.darkSurface)
          : panel.highlightColor
        accentColor: panel.accentColor
        ink: enabled ? panel.accentInkColor : panel.mutedColor
        iconKind: "play"
        iconSize: 15
        enabled: searchField.text.trim() !== "" && !panel.busy
        tooltipText: "Lancer la lecture audio"
        onClicked: panel.requestPlay()
      }
    }
  }

  Item {
    id: nowPlaying
    y: searchBox.y + searchBox.height + 14
    width: parent.width
    height: 68

    Item {
      id: artwork
      width: 68
      height: 68

      Rectangle {
        id: artMask
        anchors.fill: parent
        radius: 16
        color: "black"
        visible: false
        layer.enabled: true
      }

      Image {
        id: artImage
        anchors.fill: parent
        source: panel.thumbnailUrl
        visible: false
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize.width: 136
        sourceSize.height: 136
        cache: false
      }

      MultiEffect {
        anchors.fill: parent
        source: artImage
        maskEnabled: true
        maskSource: artMask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
        visible: panel.artReady
      }

      SoftSurface {
        anchors.fill: parent
        visible: !panel.artReady
        radius: 16
        inset: true
        raised: false
        surfaceColor: panel.fieldColor

        Icon {
          anchors.centerIn: parent
          width: 24
          height: width
          kind: "music"
          pixelSize: 22
          color: panel.mutedColor
        }
      }
    }

    Item {
      anchors.left: artwork.right
      anchors.leftMargin: 14
      anchors.right: parent.right
      anchors.top: parent.top
      height: parent.height

      Text {
        id: titleText
        width: parent.width
        height: 22
        text: panel.currentTitle || "Aucune lecture en cours"
        color: panel.ink
        font.family: Commons.Style.font.family
        font.pixelSize: Commons.Style.font.subtitle
        font.bold: true
        elide: Text.ElideRight
        textFormat: Text.PlainText
        verticalAlignment: Text.AlignVCenter
      }

      MouseArea {
        id: titleHover
        anchors.fill: titleText
        hoverEnabled: true

        ToolTip.visible: containsMouse && titleText.truncated
        ToolTip.text: panel.plain(panel.currentTitle)
        ToolTip.delay: 400
      }

      SoftSurface {
        id: progressTrack
        y: 31
        width: parent.width
        height: 6
        radius: 3
        inset: true
        raised: false
        surfaceColor: panel.fieldColor

        Rectangle {
          width: progressTrack.width * Math.max(0, Math.min(1, panel.progress))
          height: parent.height
          radius: 3
          color: panel.accentColor
          visible: width > 0
        }
      }

      Text {
        anchors.left: parent.left
        anchors.top: progressTrack.bottom
        anchors.topMargin: 4
        text: panel.hasPlayback ? (panel.playing ? "Lecture" : "En pause") : "Prêt à lire"
        color: panel.mutedColor
        font.family: Commons.Style.font.family
        font.pixelSize: Commons.Style.font.bodySmall
      }

      Text {
        anchors.right: parent.right
        anchors.top: progressTrack.bottom
        anchors.topMargin: 4
        visible: panel.hasPlayback
        text: panel.positionLabel + " / " + panel.durationLabel
        color: panel.mutedColor
        font.family: Commons.Style.font.family
        font.pixelSize: Commons.Style.font.bodySmall
      }

      MouseArea {
        id: progressHover
        anchors.fill: progressTrack
        hoverEnabled: true

        ToolTip.visible: containsMouse && panel.hasPlayback
        ToolTip.text: panel.positionLabel + " / " + panel.durationLabel
        ToolTip.delay: 400
      }
    }
  }

  Text {
    id: statusLine
    y: nowPlaying.y + nowPlaying.height + 8
    width: parent.width
    height: 18
    text: panel.displayMessage
    color: panel.messageColor
    font.family: Commons.Style.font.family
    font.pixelSize: Commons.Style.font.bodySmall
    elide: Text.ElideRight
    textFormat: Text.PlainText
    verticalAlignment: Text.AlignVCenter
    visible: text !== ""
  }

  MouseArea {
    id: statusHover
    anchors.fill: statusLine
    visible: statusLine.visible
    hoverEnabled: true

    ToolTip.visible: containsMouse && statusLine.truncated
    ToolTip.text: panel.plain(panel.displayMessage)
    ToolTip.delay: 400
  }

  Item {
    id: controls
    y: statusLine.y + statusLine.height + 6
    width: parent.width
    height: 56

    Row {
      anchors.centerIn: parent
      spacing: 18

      Repeater {
        model: [
          { action: "rewind", icon: "rewind", size: 46, accent: false, label: "Reculer de 30 secondes" },
          { action: "toggle", icon: panel.playing ? "pause" : "play", size: 56, accent: true, label: panel.playing ? "Mettre en pause" : "Lire" },
          { action: "forward", icon: "forward", size: 46, accent: false, label: "Avancer de 30 secondes" },
          { action: "pip", icon: "pip", size: 46, accent: false, label: "Basculer en Picture-in-Picture" }
        ]

        delegate: SoftButton {
          required property var modelData
          width: modelData.size
          height: modelData.size
          circle: modelData.accent
          surfaceColor: modelData.accent && enabled ? panel.accentColor : panel.raisedColor
          shadowColor: modelData.accent && enabled
            ? Palette.shadow(panel.accentColor, panel.darkSurface)
            : panel.shadowColor
          highlightColor: modelData.accent && enabled
            ? Palette.highlight(panel.accentColor, panel.darkSurface)
            : panel.highlightColor
          accentColor: panel.accentColor
          ink: modelData.accent
            ? (enabled ? panel.accentInkColor : panel.mutedColor)
            : panel.ink
          iconKind: modelData.icon
          iconSize: 20
          enabled: panel.hasPlayback && !panel.busy
          tooltipText: modelData.label
          onClicked: panel.controlRequested(modelData.action)
        }
      }
    }
  }

  Item {
    id: downloadOverlay
    anchors.fill: parent
    visible: panel.downloadMenuOpen
    z: 50

    MouseArea {
      anchors.fill: parent
      onClicked: {
        panel.downloadMenuOpen = false
        panel.focusSearch()
      }
    }

    SoftSurface {
      id: downloadMenu
      x: 0
      y: searchBox.y + searchBox.height + 6
      width: parent.width
      height: 112
      radius: 18
      padding: 12
      surfaceColor: panel.raisedColor
      shadowColor: panel.shadowColor
      highlightColor: panel.highlightColor
      shadowOffsetY: 4
      shadowBlur: 0.6

      MouseArea {
        anchors.fill: parent
        anchors.margins: -downloadMenu.padding
      }

      Column {
        width: parent.width
        spacing: 8

        Item {
          width: parent.width
          height: 16

          Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: "Télécharger"
            color: panel.ink
            font.family: Commons.Style.font.family
            font.pixelSize: Commons.Style.font.bodySmall
            font.bold: true
          }

          Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 120
            text: panel.downloadSourceLabel
            color: panel.mutedColor
            font.family: Commons.Style.font.family
            font.pixelSize: Commons.Style.font.bodySmall
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideRight
            textFormat: Text.PlainText
          }
        }

        Row {
          width: parent.width
          height: 64
          spacing: 8

          SoftButton {
            id: mp4Button
            width: (parent.width - parent.spacing) / 2
            height: 64
            surfaceColor: panel.surfaceColor
            shadowColor: panel.shadowColor
            highlightColor: panel.highlightColor
            accentColor: panel.accentColor
            ink: panel.ink
            iconKind: "film"
            iconSize: 20
            fontSize: Commons.Style.font.body
            horizontalPadding: 10
            verticalPadding: 8
            text: "Vidéo MP4"
            subtitle: "Jusqu'à 1080p"
            tooltipText: "Télécharger la vidéo en MP4"
            onClicked: panel.startDownload("mp4")
          }

          SoftButton {
            id: mp3Button
            width: (parent.width - parent.spacing) / 2
            height: 64
            surfaceColor: panel.surfaceColor
            shadowColor: panel.shadowColor
            highlightColor: panel.highlightColor
            accentColor: panel.accentColor
            ink: panel.ink
            iconKind: "music"
            iconSize: 20
            fontSize: Commons.Style.font.body
            horizontalPadding: 10
            verticalPadding: 8
            text: "Audio MP3"
            subtitle: "Meilleure qualité"
            tooltipText: "Télécharger l'audio en MP3"
            onClicked: panel.startDownload("mp3")
          }
        }
      }
    }
  }
}
