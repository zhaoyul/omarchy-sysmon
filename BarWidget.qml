import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "kevin.sysmon"

  property string cpuUsage: "--"
  property string fanRpm: "--"
  property string diskFree: "--"
  property string memAvail: "--"
  property string diskFreePct: "--"
  property string diskUsedPct: "--"
  property string memTotal: "--"
  property string memUsedPct: "--"

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  function clean(value) {
    var s = String(value === null || value === undefined ? "" : value)
    s = s.replace(/[<>&"'\n\r]/g, "").slice(0, 24)
    return s === "" ? "--" : s
  }

  function refresh() {
    if (!statsProc.running) statsProc.running = true
  }

  readonly property string cpuValue: clean(root.cpuUsage)
  readonly property string fanValue: clean(root.fanRpm)
  readonly property string diskValue: clean(root.diskUsedPct)
  readonly property string memValue: clean(root.memUsedPct)
  readonly property string tooltipText:
    strings.t("bar.cpu") + ": " + cpuValue + " " + strings.t("bar.used") + " · " +
    strings.t("bar.fan") + ": " +
      (fanValue === "--" ? strings.t("bar.unavailable") : fanValue + " RPM") + " · " +
    strings.t("bar.disk") + ": " + clean(root.diskFree) + " (" +
      diskValue + " " + strings.t("bar.used") + ")" + " · " +
    strings.t("bar.memory") + ": " + clean(root.memAvail) + " / " +
      clean(root.memTotal) + " (" + memValue + " " + strings.t("bar.used") + ")"

  Component.onCompleted: refresh()

  Timer {
    interval: 5000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.refresh()
  }

  Process {
    id: statsProc
    command: ["bash", Quickshell.env("HOME") + "/.config/omarchy/plugins/kevin.sysmon/stats.sh"]

    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        const lines = String(text || "").trim().split("\n")
        if (lines.length < 8) return
        root.fanRpm = lines[0]
        root.diskFree = lines[1]
        root.memAvail = lines[2]
        root.diskFreePct = lines[3]
        root.diskUsedPct = lines[4]
        root.memTotal = lines[5]
        root.memUsedPct = lines[6]
        root.cpuUsage = lines[7]
      }
    }
  }

  implicitWidth: row.implicitWidth
  implicitHeight: root.bar ? root.bar.barSize : row.implicitHeight

  Row {
    id: row
    anchors.verticalCenter: parent.verticalCenter
    spacing: 4

    Text {
      text: "󰻠 " + root.cpuValue
      color: root.bar ? root.bar.barForeground : Commons.Color.foreground
      font.family: root.bar ? root.bar.fontFamily : Commons.Style.font.family
      font.pixelSize: Commons.Style.bar.iconFont
      renderType: Text.NativeRendering
    }
    Text {
      text: "󰈐 " + (root.fanValue === "--" ? "--" : root.fanValue)
      color: root.bar ? root.bar.barForeground : Commons.Color.foreground
      font.family: root.bar ? root.bar.fontFamily : Commons.Style.font.family
      font.pixelSize: Commons.Style.bar.iconFont
      renderType: Text.NativeRendering
    }
    Text {
      text: "󰋊 " + root.diskValue
      color: root.bar ? root.bar.barForeground : Commons.Color.foreground
      font.family: root.bar ? root.bar.fontFamily : Commons.Style.font.family
      font.pixelSize: Commons.Style.bar.iconFont
      renderType: Text.NativeRendering
    }
    Text {
      text: "󰍛 " + root.memValue
      color: root.bar ? root.bar.barForeground : Commons.Color.foreground
      font.family: root.bar ? root.bar.fontFamily : Commons.Style.font.family
      font.pixelSize: Commons.Style.bar.iconFont
      renderType: Text.NativeRendering
    }
  }

  MouseArea {
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onEntered: if (root.bar) root.bar.showTooltip(root, root.tooltipText)
    onExited: if (root.bar) root.bar.hideTooltip(root)
    onClicked: {
      if (root.bar) root.bar.hideTooltip(root)
      root.refresh()
    }
  }
}
