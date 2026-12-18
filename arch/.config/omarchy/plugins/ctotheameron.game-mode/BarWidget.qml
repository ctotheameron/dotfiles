import QtQuick
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ctotheameron.game-mode"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  property bool gameOn: false
  property bool busy: false

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  function refresh() {
    if (!probe.running) probe.running = true
  }

  function toggle() {
    if (busy) return
    busy = true
    gameOn = !gameOn
    toggler.running = true
  }

  Process {
    id: probe
    command: ["sh", "-c", "exec \"$HOME/.local/bin/game-mode\" is-on"]
    onExited: function(exitCode) {
      if (!root.busy) root.gameOn = exitCode === 0
    }
  }

  Process {
    id: toggler
    command: ["sh", "-c", "exec \"$HOME/.local/bin/game-mode\" toggle"]
    onExited: function() {
      root.busy = false
      root.refresh()
      if (root.bar) {
        root.bar.run("omarchy-notification-send '" + strings.t("notify.title") + "' '"
          + strings.t(root.gameOn ? "notify.on" : "notify.off") + "'")
      }
    }
  }

  // Reflects changes made outside the bar, such as `game-mode run` from Steam.
  Timer {
    interval: 5000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.refresh()
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "\u{F0297}"
    active: root.gameOn
    tooltipText: strings.t(root.gameOn ? "tooltip.on" : "tooltip.off")
    onPressed: function(mouseButton) { root.toggle() }
  }
}
