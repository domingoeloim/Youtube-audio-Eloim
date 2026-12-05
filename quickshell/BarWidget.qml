import QtQuick
import Quickshell
import Quickshell.Io
import qs.Ui as Ui
import qs.Commons as Commons

Ui.BarWidget {
  id: root

  moduleName: "maeder.youtube-audio"
  implicitWidth: barSize
  implicitHeight: barSize

  property bool opened: false
  property string currentTitle: ""
  property string currentUrl: ""
  property string thumbnailUrl: ""
  property string playbackClass: "stopped"
  property real progress: 0
  property string positionLabel: "0:00"
  property string durationLabel: "0:00"
  property bool playing: false
  property bool busy: false
  property bool downloading: false
  property string downloadFormat: ""
  property string statusMessage: ""
  property string messageTone: "info"

  readonly property bool hasPlayback: playbackClass !== "stopped"
  readonly property string controllerPath: decodeURIComponent(
    String(Qt.resolvedUrl("../index.py")).replace(/^file:\/\//, "")
  )


  function isYoutubeUrl(value) {
    return /^https?:\/\/(?:www\.|m\.|music\.)?youtube\.com(?:[/:?#]|$)|^https?:\/\/youtu\.be(?:[/:?#]|$)/i.test(String(value || ""))
  }

  function open() {
    if (opened) return
    opened = true
    playerPanel.localError = ""
    refreshStatus()
    Qt.callLater(function() { playerPanel.focusSearch() })
  }

  function close() {
    if (!opened) return
    opened = false
    playerPanel.closeMenus()
  }

  function togglePanel() {
    if (opened) close()
    else open()
  }

  function closeForPopoutSwitch() {
    close()
  }

  function reportError(message) {
    statusMessage = message
    messageTone = "error"
    console.error("YouTube Audio: " + message)
  }

  function notify(body, urgency) {
    Quickshell.execDetached([
      "notify-send",
      "-a", "YouTube Audio",
      "-u", urgency || "normal",
      "YouTube Audio",
      String(body || "").slice(0, 500)
    ])
  }

  function refreshStatus() {
    if (!statusProcess.running)
      statusProcess.exec(["python3", controllerPath, "status"])
  }

  function readStatus(output) {
    try {
      const result = JSON.parse(output)
      if (!result || typeof result.class !== "string" || typeof result.title !== "string")
        throw new Error("format d'état inattendu")
      playbackClass = result.class
      currentTitle = result.title
      currentUrl = typeof result.url === "string" ? result.url : ""
      thumbnailUrl = typeof result.thumbnail === "string" ? result.thumbnail : ""
      playing = result.class === "playing"
      progress = Math.max(0, Math.min(1, Number(result.progress) || 0))
      positionLabel = typeof result.positionLabel === "string" ? result.positionLabel : "0:00"
      durationLabel = typeof result.durationLabel === "string" ? result.durationLabel : "0:00"
    } catch (error) {
      reportError("Impossible de lire l'état du lecteur : " + error)
    }
  }

  function runController(arguments) {
    if (actionProcess.running) {
      reportError("Une commande du lecteur est déjà en cours.")
      return
    }
    statusMessage = ""
    messageTone = "info"
    busy = true
    actionProcess.exec(["python3", controllerPath].concat(arguments))
  }

  function playUrl(value) {
    const url = String(value || "").trim()
    if (!isYoutubeUrl(url)) {
      reportError("Saisis une URL YouTube valide.")
      return
    }
    runController(["play", "--replace", url])
  }

  function runControl(action) {
    if (busy || !hasPlayback) return
    if (action === "rewind") runController(["seek", "-30"])
    else if (action === "toggle") runController(["toggle"])
    else if (action === "forward") runController(["seek", "30"])
    else if (action === "pip") runController(["pip-current"])
  }

  function startDownload(url, format) {
    const target = String(url || "").trim()
    if (busy) {
      reportError("Attends la fin de la commande en cours.")
      return
    }
    if (downloadProcess.running) {
      reportError("Un téléchargement est déjà en cours.")
      return
    }
    if (!isYoutubeUrl(target)) {
      reportError("Colle une URL YouTube valide pour télécharger.")
      return
    }
    if (format !== "mp3" && format !== "mp4") return

    downloading = true
    downloadFormat = format
    messageTone = "info"
    statusMessage = format === "mp3"
      ? "Téléchargement de l'audio MP3 en cours…"
      : "Téléchargement de la vidéo MP4 en cours…"
    downloadProcess.exec([
      "python3", controllerPath, "download", target, "--format", format
    ])
  }

  Timer {
    interval: 1000
    repeat: true
    running: root.opened
    onTriggered: root.refreshStatus()
  }

  Process {
    id: statusProcess
    stdout: StdioCollector {
      onStreamFinished: root.readStatus(text)
    }
    stderr: StdioCollector { }
    onExited: function(exitCode) {
      if (exitCode !== 0)
        root.reportError(stderr.text.trim() || "Impossible de lire l'état du lecteur.")
    }
  }

  Process {
    id: actionProcess
    stdout: StdioCollector { }
    stderr: StdioCollector { }
    onExited: function(exitCode) {
      root.busy = false
      if (exitCode !== 0) {
        root.reportError(stderr.text.trim() || "La commande du lecteur a échoué (code " + exitCode + ").")
      } else {
        if (!root.downloading) {
          root.statusMessage = ""
          root.messageTone = "info"
        }
        root.refreshStatus()
      }
    }
  }

  Process {
    id: downloadProcess
    stdout: StdioCollector {
      id: downloadOutput
      waitForEnd: true
    }
    stderr: StdioCollector {
      id: downloadError
      waitForEnd: true
    }
    onExited: function(exitCode) {
      root.downloading = false
      root.downloadFormat = ""
      if (exitCode === 0) {
        var savedPath = ""
        try {
          var result = JSON.parse(downloadOutput.text.trim())
          if (result && typeof result.path === "string") savedPath = result.path
        } catch (error) {
          // The file still downloaded; only its reported path was unusable.
        }
        var name = savedPath.split("/").pop()
        root.statusMessage = name
          ? "✓ Enregistré : " + name
          : "✓ Téléchargement terminé."
        root.messageTone = "success"
        if (!root.opened) root.notify(root.statusMessage, "low")
      } else {
        root.reportError(downloadError.text.trim() || "Le téléchargement a échoué.")
        if (!root.opened) root.notify(root.statusMessage, "normal")
      }
    }
  }

  Ui.BarIconButton {
    id: barButton
    anchors.fill: parent
    bar: root.bar
    active: root.opened
    activeColor: Commons.Color.accent
    useActiveColor: true
    tooltipText: root.currentTitle !== "" ? "YouTube Audio — " + root.currentTitle : "YouTube Audio"
    iconComponent: Component {
      Icon {
        anchors.centerIn: parent
        width: Commons.Style.space(24)
        height: Commons.Style.space(24)
        kind: "headphones"
        pixelSize: Commons.Style.space(20)
        color: root.bar ? root.bar.barForeground : Commons.Color.foreground
      }
    }
    onPressed: function(button) {
      if (button === Qt.LeftButton) root.togglePanel()
    }
  }

  PlayerPopup {
    id: playerPopup
    anchorItem: barButton
    bar: root.bar
    owner: root
    open: root.opened
    contentWidth: Commons.Style.space(420)
    contentHeight: Commons.Style.space(312)

    PlayerPanel {
      id: playerPanel
      anchors.fill: parent

      currentTitle: root.currentTitle
      currentUrl: root.currentUrl
      thumbnailUrl: root.thumbnailUrl
      hasPlayback: root.hasPlayback
      playing: root.playing
      progress: root.progress
      positionLabel: root.positionLabel
      durationLabel: root.durationLabel
      message: root.statusMessage
      messageTone: root.messageTone
      downloading: root.downloading
      downloadFormat: root.downloadFormat
      busy: root.busy

      onPlayRequested: function(url) { root.playUrl(url) }
      onControlRequested: function(action) { root.runControl(action) }
      onDownloadRequested: function(url, format) { root.startDownload(url, format) }
      onCloseRequested: root.close()
    }
  }
}
