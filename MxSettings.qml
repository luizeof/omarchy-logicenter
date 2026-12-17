import QtQuick
import QtQuick.Controls
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import Quickshell.Io
import "Model.js" as Model
import "I18n.js" as I18n

Item {
  id: root

  property var shell: null
  // Injected by shells with plugin-service support: the same shared Service
  // instance the bar widgets use, so selection and snapshots stay in sync.
  property var service: null
  property bool closingFromHost: false
  property bool dropdownOpen: false
  property string section: "device"
  property bool showHardware: false
  property var lights: []
  property bool lightsBusy: false
  property bool lightsAccess: true
  property string lightsMessage: ""
  property string lightsError: ""
  readonly property string lightsHelper: {
    var url = String(Qt.resolvedUrl("lights.py"))
    if (url.indexOf("file://") === 0) url = decodeURIComponent(url.substring(7))
    return url
  }
  readonly property string lang: (mx && mx.language) ? String(mx.language) : "en"
  property string deviceType: "mouse"
  readonly property bool wideLayout: window.width >= Style.space(900)
  readonly property var mouseDevices: {
    var list = (mx && mx.displayDevices) ? mx.displayDevices : []
    return list.filter(function(d) { return !!d && Model.isMouse(d) })
  }
  readonly property var keyboardDevices: {
    var list = (mx && mx.displayDevices) ? mx.displayDevices : []
    return list.filter(function(d) { return !!d && Model.isKeyboard(d) })
  }
  readonly property var typeDevices: deviceType === "keyboard" ? keyboardDevices : (deviceType === "mouse" ? mouseDevices : [])
  readonly property var typeOptions: [
    { value: "mouse", icon: "󰍽", label: I18n.t(lang, "type.mouse") },
    { value: "keyboard", icon: "󰌌", label: I18n.t(lang, "type.keyboard") },
    { value: "lights", icon: "󰛨", label: I18n.t(lang, "type.lights") }
  ]
  readonly property var navigation: {
    var pages = []
    if (deviceType === "lights") {
      pages.push({ key: "lights", icon: "󰛨", label: I18n.t(lang, "nav.lightsPage"), detail: I18n.t(lang, "nav.lights.detail") })
    } else {
      var keyboard = deviceType === "keyboard"
      pages.push({ key: "device", icon: keyboard ? "󰌌" : "󰍽", label: I18n.t(lang, keyboard ? "nav.device.keyboard" : "nav.device.mouse"), detail: I18n.t(lang, keyboard ? "nav.device.keyboard.detail" : "nav.device.mouse.detail") })
      pages.push({ key: "buttons", icon: "󰓅", label: I18n.t(lang, keyboard ? "nav.buttons.keyboard" : "nav.buttons.mouse"), detail: I18n.t(lang, "nav.buttons.detail") })
      pages.push({ key: "hosts", icon: "󰒍", label: I18n.t(lang, "nav.hosts"), detail: I18n.t(lang, "nav.hosts.detail") })
      pages.push({ key: "profiles", icon: "󰉉", label: I18n.t(lang, "nav.profiles"), detail: I18n.t(lang, "nav.profiles.detail") })
      pages.push({ key: "advanced", icon: "󰦨", label: I18n.t(lang, "nav.advanced"), detail: I18n.t(lang, "nav.advanced.detail") })
    }
    pages.push({ key: "setup", icon: "󰒓", label: I18n.t(lang, "nav.setup"), detail: I18n.t(lang, "nav.setup.detail") })
    return pages
  }
  readonly property var currentPage: navigation.filter(function(n) { return n.key === root.section })[0]
  readonly property string headerTitle: {
    if (deviceType === "lights") return I18n.t(lang, "nav.lights")
    if (device) return root.hidName(device, "Logitech device")
    return I18n.t(lang, deviceType === "keyboard" ? "settings.noKeyboard" : "settings.noMouse")
  }
  readonly property string headerSubtitle: {
    if (deviceType === "lights")
      return root.lights.length > 0 ? (root.lights.length + " Litra") : ""
    if (device)
      return [Model.connectionLabel(device), Model.batteryLabel(device)].filter(function(v) { return !!v }).join("  ·  ")
    return I18n.t(lang, deviceType === "keyboard" ? "settings.noKeyboardHint" : "settings.noMouseHint")
  }
  onSectionChanged: flick.contentY = 0
  onKeyboardDevicesChanged: {
    if (deviceType === "keyboard" && mx && keyboardDevices.length &&
        (!mx.selectedDevice || !Model.isKeyboard(mx.selectedDevice)))
      mx.selectDevice(String(keyboardDevices[0].id))
  }
  onMouseDevicesChanged: {
    if (deviceType === "mouse" && mx && mouseDevices.length &&
        (!mx.selectedDevice || !Model.isMouse(mx.selectedDevice)))
      mx.selectDevice(String(mouseDevices[0].id))
  }

  function resolveService() {
    if (service || !shell) return
    if (typeof shell.ensureService === "function")
      service = shell.ensureService("io.github.luizeof.logicenter") || null
    if (!service && typeof shell.serviceFor === "function")
      service = shell.serviceFor("io.github.luizeof.logicenter")
  }

  function typeForDevice(item) {
    if (!item) return "mouse"
    if (Model.isKeyboard(item)) return "keyboard"
    if (Model.isMouse(item)) return "mouse"
    return "mouse"
  }

  function normalizeSection() {
    if (!navigation.some(function(page) { return page.key === section }))
      section = navigation.length > 0 ? navigation[0].key : "device"
  }

  function selectType(type) {
    deviceType = type
    if (type === "lights") {
      section = "lights"
      refreshLights()
      return
    }
    var list = type === "keyboard" ? keyboardDevices : mouseDevices
    if (list.length && mx) mx.selectDevice(String(list[0].id))
    if (section === "lights") section = "device"
    normalizeSection()
  }

  function syncType() {
    if (deviceType === "lights") return
    if (mx && mx.selectedDevice) {
      var selectedType = typeForDevice(mx.selectedDevice)
      if (selectedType !== deviceType) { selectType(selectedType); return }
      normalizeSection()
      return
    }
    if (keyboardDevices.length && !mouseDevices.length) { selectType("keyboard"); return }
    if (mouseDevices.length) { selectType("mouse"); return }
    normalizeSection()
  }

  function open(payloadJson) {
    closingFromHost = false
    resolveService()
    window.visible = true
    if (mx) {
      mx.ensureDaemon()
      mx.refresh()
      if (typeof mx.refreshApplications === "function") mx.refreshApplications()
      root.refreshLights()
      if (payloadJson) {
        try {
          var parsed = typeof payloadJson === "string" ? JSON.parse(payloadJson) : payloadJson
          if (parsed && parsed.section === "lights") deviceType = "lights"
          if (parsed && parsed.device) {
            mx.selectDevice(parsed.device)
            var found = (mx.displayDevices || []).filter(function(item) { return String(item.id) === String(parsed.device) })[0]
            if (found) deviceType = root.typeForDevice(found)
          }
          if (parsed && parsed.section && navigation.some(function(page) { return page.key === parsed.section }))
            section = parsed.section
          if (!parsed || !parsed.device) Qt.callLater(root.syncType)
        } catch (e) { /* ignore */ }
      } else {
        Qt.callLater(root.syncType)
      }
      root.normalizeSection()
    }
    Qt.callLater(function() { if (keyCatcher) keyCatcher.forceActiveFocus() })
  }

  function close() {
    closingFromHost = true
    window.visible = false
    closingFromHost = false
  }

  function requestClose() {
    if (shell && typeof shell.hide === "function") shell.hide("io.github.luizeof.logicenter")
    else window.visible = false
  }

  function refreshLights() {
    if (lightsList.running) return
    lightsBusy = true
    lightsError = ""
    lightsList.running = true
  }

  function setLight(light, changes) {
    if (!light || lightsSet.running) return
    var args = ["set", "--id", String(light.id)]
    if (changes.on !== undefined) args.push(changes.on ? "--on" : "--off")
    if (changes.brightness !== undefined) args.push("--brightness-percent", String(Math.round(changes.brightness)))
    if (changes.temperature !== undefined) args.push("--temperature", String(Math.round(changes.temperature)))
    lightsSet.command = ["python3", root.lightsHelper].concat(args)
    lightsSet.running = true
    var next = []
    for (var i = 0; i < lights.length; i++) {
      var copy = Object.assign({}, lights[i])
      if (String(copy.id) === String(light.id)) {
        if (changes.on !== undefined) copy.on = changes.on
        if (changes.brightness !== undefined) copy.brightness = Math.round((changes.brightness / 100) * Number(copy.maxBrightness || 0))
        if (changes.temperature !== undefined) copy.temperature = Math.round(changes.temperature)
      }
      next.push(copy)
    }
    lights = next
  }

  function installLitraRules() {
    var rules = root.lightsHelper.substring(0, root.lightsHelper.lastIndexOf("/")) + "/99-logicenter-litra.rules"
    var script = [
      "set -e",
      "sudo install -Dm644 '" + rules + "' /etc/udev/rules.d/99-logicenter-litra.rules",
      "sudo udevadm control --reload-rules",
      "sudo udevadm trigger",
      "sudo usermod -aG video \"$USER\" || true",
      "echo 'Litra access enabled. Reconnect the light.'",
      "echo 'If you were added to the video group, log out and back in.'",
      "read -n 1 -s -r -p 'Press any key to close...'"
    ].join("\n")
    Quickshell.execDetached(["omarchy-launch-tui", "bash", "-lc", script])
  }

  function setLanguage(code) {
    var entry = { id: "io.github.luizeof.logicenter" }
    var current = (mx && mx.settings) ? mx.settings : ({})
    for (var key in current) if (key !== "id") entry[key] = current[key]
    entry.language = String(code || "en")
    if (shell && typeof shell.updateEntryInline === "function")
      shell.updateEntryInline("io.github.luizeof.logicenter", entry)
  }

  readonly property color foreground: Commons.Color.foreground
  readonly property color background: Commons.Color.background
  readonly property color accent: Commons.Color.accent
  readonly property color urgent: Commons.Color.urgent
  readonly property color dim: Qt.alpha(foreground, 0.68)
  readonly property string fontFamily: Style.font.family
  readonly property var fakeBar: QtObject {
    readonly property color foreground: root.foreground
    readonly property color background: root.background
    readonly property color urgent: root.urgent
    readonly property string fontFamily: root.fontFamily
    readonly property string position: "top"
    readonly property bool vertical: false
    readonly property int barSize: 26
  }
  property var bar: fakeBar

  Process {
    id: lightsList
    command: ["python3", root.lightsHelper, "list"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        try {
          var parsed = JSON.parse(text)
          root.lights = Array.isArray(parsed.devices) ? parsed.devices : []
          root.lightsAccess = parsed.accessible !== false
          root.lightsMessage = String(parsed.message || "")
          root.lightsError = parsed.ok === false ? String(parsed.error || parsed.message || "") : ""
        } catch (e) {
          root.lightsError = String(e)
        }
      }
    }
    onExited: root.lightsBusy = false
  }

  Process {
    id: lightsSet
    command: []
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        try {
          var parsed = JSON.parse(text)
          if (parsed && parsed.ok === false) root.lightsError = String(parsed.error || "Litra command failed")
        } catch (e) {
          root.lightsError = String(e)
        }
      }
    }
    onExited: {
      if (!root.lightsError) root.refreshLights()
      else root.lightsBusy = false
    }
  }

  // Fallback for shells without plugin services. Stays passive: it reads
  // status.json and starts the helper when the window actually opens.
  Service {
    id: localMx
    passive: true
  }

  readonly property var mx: root.service || localMx

  readonly property var device: {
    if (!mx || !mx.selectedDevice) return null
    if (deviceType === "mouse" && !Model.isMouse(mx.selectedDevice)) return null
    if (deviceType === "keyboard" && !Model.isKeyboard(mx.selectedDevice)) return null
    if (deviceType === "lights") return null
    return mx.selectedDevice
  }
  readonly property bool canWrite: !!device && mx.hidppReady
  readonly property var dpiSetting: Model.settingByNames(device, ["dpi", "dpi-extended", "dpi_extended"])
  readonly property var smartSetting: Model.settingByNames(device, ["scroll-ratchet", "smartshift"])
  readonly property var smartThresholdSetting: Model.settingByNames(device, ["smart-shift", "smartshift"])
  readonly property var invertSetting: Model.settingByNames(device, ["hires-smooth-invert", "scroll-invert"])
  readonly property var hiresSetting: Model.settingByNames(device, ["hires-smooth-resolution", "hires-scroll-mode"])
  readonly property var thumbInvertSetting: Model.settingByNames(device, ["thumb-scroll-invert"])
  readonly property var thumbModeSetting: Model.settingByNames(device, ["thumb-scroll-mode"])
  readonly property var hostSetting: Model.settingByNames(device, ["change-host", "change_host"])
  readonly property var remapSetting: Model.settingByNames(device, ["reprogrammable-keys"])
  readonly property var divertSetting: Model.settingByNames(device, ["divert-keys"])
  readonly property var fnSetting: Model.settingByNames(device, ["fn-swap", "fn_swap"])
  readonly property var backlightSetting: Model.settingByNames(device, ["backlight", "backlight_level", "backlight-level"])
  readonly property var platformSetting: Model.settingByNames(device, ["multiplatform"])
  readonly property var lockSetting: Model.settingByNames(device, ["disable-keyboard-keys"])
  readonly property var extraSettings: Model.remainingSettings(device, usedSettingNames())
  readonly property var assignmentControls: Model.assignmentControls(remapSetting, divertSetting)
  readonly property var smartState: Model.smartShiftState(smartSetting)
  readonly property var hostOptions: Model.hostOptions(device)
  readonly property var deviceProfiles: {
    var list = mx.profiles || []
    var kind = device && device.kind ? String(device.kind) : ""
    var out = []
    for (var i = 0; i < list.length; i++) {
      var row = list[i]
      if (!row) continue
      if (kind && row.kind && String(row.kind) !== kind) continue
      out.push(row)
    }
    return out
  }

  function usedSettingNames() {
    var names = []
    function add(setting) { if (setting && setting.name) names.push(setting.name) }
    add(dpiSetting)
    add(smartSetting)
    // smartshift can be a range that also supplies the on/off control.
    if (smartThresholdSetting && smartThresholdSetting.kind === "range") add(smartThresholdSetting)
    if (invertSetting && invertSetting.kind === "toggle") add(invertSetting)
    if (hiresSetting && hiresSetting.kind === "toggle") add(hiresSetting)
    if (thumbInvertSetting && thumbInvertSetting.kind === "toggle") add(thumbInvertSetting)
    if (thumbModeSetting && thumbModeSetting.kind === "toggle") add(thumbModeSetting)
    add(hostSetting); add(remapSetting); add(divertSetting)
    if (fnSetting && fnSetting.kind === "toggle") add(fnSetting)
    if (backlightSetting && (backlightSetting.kind === "range" || backlightSetting.kind === "choice")) add(backlightSetting)
    if (platformSetting && platformSetting.kind === "choice") add(platformSetting)
    add(lockSetting)
    return names
  }

  function hidName(item, fallback) {
    var raw = ""
    if (item && item.name) raw = String(item.name)
    else if (fallback !== undefined && fallback !== null) raw = String(fallback)
    if (raw.indexOf("&") === -1 && raw.indexOf("<") === -1 && raw.indexOf(">") === -1)
      return raw
    return raw.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;")
  }

  function writeSetting(setting, value, key) {
    if (!mx || !setting) return
    mx.setSetting(setting.name, value, key)
  }

  function writeToggle(setting) {
    if (!setting) return
    writeSetting(setting, Model.nextToggleValue(setting))
  }

  function rowValue(row) {
    var current = row && row.value
    if (current && typeof current === "object" && current.id !== undefined) return String(current.id)
    return current === undefined || current === null ? "" : String(current)
  }

  function rowOptions(row) {
    var choices = row && row.choices ? row.choices : []
    var list = []
    for (var i = 0; i < choices.length; i++) {
      var item = choices[i]
      list.push({
        value: item && item.id !== undefined ? String(item.id) : String(item && item.name || item),
        label: item && item.name ? String(item.name) : String(item)
      })
    }
    return list
  }

  FloatingWindow {
    id: window
    title: "LogiCenter"
    color: root.background
    implicitWidth: 1100
    implicitHeight: 820
    minimumSize: Qt.size(560, 520)
    maximumSize: Qt.size(1400, 1200)

    onVisibleChanged: {
      if (!visible && !root.closingFromHost && root.shell && typeof root.shell.hide === "function")
        root.shell.hide("io.github.luizeof.logicenter")
    }

    FocusScope {
      anchors.fill: parent
      focus: true

      FocusScope {
        id: keyCatcher
        anchors.fill: parent
        focus: true
        Keys.onPressed: function(event) {
          if (root.dropdownOpen) return
          if (event.key === Qt.Key_Escape) {
            root.requestClose()
            event.accepted = true
          } else if (event.key === Qt.Key_R && (event.modifiers & Qt.ControlModifier)) {
            mx.refresh(true)
            event.accepted = true
          } else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9 && (event.modifiers & Qt.ControlModifier)) {
            var index = event.key - Qt.Key_1
            if (index < root.navigation.length) root.section = root.navigation[index].key
            event.accepted = true
          }
        }

        Rectangle {
          visible: root.wideLayout
          anchors.left: parent.left
          anchors.top: parent.top
          anchors.bottom: parent.bottom
          width: Style.space(212)
          color: Qt.alpha(root.foreground, 0.025)
          Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: Qt.alpha(root.foreground, 0.08) }
          Column {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Style.space(20)
            spacing: Style.space(28)
            Column {
              spacing: Style.space(6)
              Text { text: I18n.t(root.lang, "app.name"); color: root.foreground; font.family: root.fontFamily; font.pixelSize: Style.font.subtitle; font.bold: true }
              Text { text: I18n.t(root.lang, "app.tagline"); color: root.dim; font.family: root.fontFamily; font.pixelSize: Style.font.caption }
            }
            Column {
              width: parent.width
              spacing: Style.space(6)
              Repeater {
                model: root.typeOptions
                Button {
                  required property var modelData
                  width: parent.width
                  text: modelData.label
                  iconText: modelData.icon
                  leftAlign: true
                  verticalPadding: Style.space(10)
                  selected: root.deviceType === modelData.value
                  bordered: selected
                  focusable: true
                  onClicked: root.selectType(modelData.value)
                }
              }
            }
            Column {
              width: parent.width
              spacing: Style.space(8)
              Repeater {
                model: root.navigation
                Button {
                  required property var modelData
                  width: parent.width
                  text: modelData.label
                  iconText: modelData.icon
                  leftAlign: true
                  verticalPadding: Style.space(12)
                  selected: root.section === modelData.key
                  bordered: selected
                  focusable: true
                  onClicked: root.section = modelData.key
                }
              }
            }
            Rectangle { width: parent.width; height: 1; color: Qt.alpha(root.foreground, 0.08) }
            Dropdown {
              width: parent.width
              label: I18n.t(root.lang, "common.language")
              value: root.lang
              options: I18n.languages()
              onChanged: function(value) { root.setLanguage(value) }
            }
            Text {
              width: parent.width
              text: I18n.t(root.lang, "common.credits")
              color: root.dim
              font.family: root.fontFamily
              font.pixelSize: Style.font.caption
              wrapMode: Text.WordWrap
              MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Qt.openUrlExternally("https://github.com/zachwilke/omarchy-mxcontrol")
              }
            }
            Button {
              width: parent.width
              text: I18n.t(root.lang, "common.close")
              iconText: "󰅖"
              leftAlign: true
              verticalPadding: Style.space(12)
              bordered: true
              focusable: true
              tooltipText: I18n.t(root.lang, "common.close") + " " + I18n.t(root.lang, "app.name")
              onClicked: root.requestClose()
            }
          }
        }

        Column {
          id: header
          anchors.top: parent.top
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.margins: Style.space(28)
          anchors.leftMargin: root.wideLayout ? Style.space(240) : Style.space(28)
          spacing: Style.space(16)

          Row {
            width: parent.width
            spacing: Style.space(12)
            Column {
              width: parent.width - refreshButton.width - parent.spacing
              spacing: Style.space(4)
              Text {
                text: I18n.t(root.lang, "settings.eyebrow")
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
              }
              Text {
                width: parent.width
                text: root.headerTitle
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: root.foreground
                font.family: root.fontFamily
                font.pixelSize: Style.font.subtitle * 1.5
                font.bold: true
              }
              Text {
                width: parent.width
                text: root.headerSubtitle
                textFormat: Text.PlainText
                color: device && mx.batteryLow ? root.urgent : root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                wrapMode: Text.WordWrap
              }
            }
            Button {
              id: refreshButton
              text: I18n.t(root.lang, "common.refresh")
              bordered: true
              focusable: true
              anchors.verticalCenter: parent.verticalCenter
              onClicked: mx.refresh(true)
            }
          }

          Dropdown {
            visible: root.typeDevices.length > 1
            width: parent.width
            showLabel: false
            value: device ? String(device.id) : ""
            options: root.typeDevices.map(function(d) { return { value: String(d.id), label: root.hidName(d, "Device") } })
            onChanged: function(value) {
              mx.selectDevice(value)
              var found = root.typeDevices.filter(function(item) { return String(item.id) === String(value) })[0]
              if (found) root.deviceType = root.typeForDevice(found)
            }
            onPopupOpenChanged: root.dropdownOpen = popupOpen
          }

          ButtonGroup {
            visible: !root.wideLayout
            width: parent.width
            options: root.typeOptions
            value: root.deviceType
            onChanged: function(value) { root.selectType(value) }
          }

          Flow {
            visible: !root.wideLayout
            width: parent.width
            spacing: Style.space(6)
            Repeater {
              model: root.navigation
              Button {
                required property var modelData
                text: modelData.label
                iconText: modelData.icon
                selected: root.section === modelData.key
                bordered: selected
                focusable: true
                onClicked: root.section = modelData.key
              }
            }
            Button {
              text: I18n.t(root.lang, "common.close")
              iconText: "󰅖"
              bordered: true
              focusable: true
              tooltipText: I18n.t(root.lang, "common.close") + " " + I18n.t(root.lang, "app.name")
              onClicked: root.requestClose()
            }
          }
        }

        Flickable {
          id: flick
          anchors.top: header.bottom
          anchors.bottom: parent.bottom
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.margins: Style.space(24)
          anchors.topMargin: Style.space(24)
          anchors.leftMargin: root.wideLayout ? Style.space(240) : Style.space(28)
          contentWidth: width
          contentHeight: column.implicitHeight
          clip: true
          boundsBehavior: Flickable.StopAtBounds
          flickableDirection: Flickable.VerticalFlick
          ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

          Column {
            id: column
            width: flick.width - Style.space(12)
            spacing: Style.space(16)

            Column {
              width: parent.width
              spacing: Style.space(6)
              Text {
                width: parent.width
                text: root.currentPage ? root.currentPage.label : ""
                color: root.foreground
                font.family: root.fontFamily
                font.pixelSize: Style.font.subtitle * 1.35
                font.bold: true
              }
              Text {
                width: parent.width
                text: root.currentPage ? root.currentPage.detail : ""
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.bodySmall
                wrapMode: Text.WordWrap
              }
            }

            Text {
              visible: (root.deviceType === "mouse" || root.deviceType === "keyboard") && !root.device
              width: parent.width
              text: I18n.t(root.lang, root.deviceType === "keyboard" ? "settings.noKeyboardHint" : "settings.noMouseHint")
              color: root.dim
              font.family: root.fontFamily
              font.pixelSize: Style.font.bodySmall
              wrapMode: Text.WordWrap
            }

            Text {
              visible: mx.actionStatus !== "" || mx.lastError !== ""
              width: parent.width
              text: mx.actionStatus !== "" ? mx.actionStatus : mx.lastError
              textFormat: Text.PlainText
              color: mx.lastError !== "" && mx.actionStatus === "" ? root.urgent : root.dim
              font.family: root.fontFamily
              font.pixelSize: Style.font.bodySmall
              wrapMode: Text.WordWrap
            }

            Text {
              visible: root.deviceType !== "lights" && !root.canWrite && (!!root.device || !mx.installed || !mx.accessible)
              width: parent.width
              text: !mx.installed ? "Install Solaar to configure your devices: omarchy pkg add solaar"
                : !device ? "No supported device found. Connect your device, then refresh."
                : device.online === false ? "This device is offline. Wake it or reconnect, then refresh."
                : !mx.accessible ? "Waiting for device access. After installing Solaar, reconnect your device so its access rules apply."
                : "Reading settings" + (mx.progressLabel ? (" · " + mx.progressLabel) : "") + " · " + mx.readPercent + "%"
              textFormat: Text.PlainText
              color: root.dim
              font.family: root.fontFamily
              font.pixelSize: Style.font.caption
              wrapMode: Text.WordWrap
            }

            SectionCard {
              visible: root.section === "device" && ((!!dpiSetting || Model.isMouse(device)) && root.canWrite)
              width: parent.width
              title: "Cursor"
              SliderBlock {
                visible: !!dpiSetting
                width: parent.width
                title: "Pointer speed"
                subtitle: dpiSetting ? (Math.round(Model.numericValue(dpiSetting, 0)) + " DPI") : ""
                info: Model.helpForSetting(dpiSetting, "How far the pointer travels. 8K is 8000 DPI.")
                setting: dpiSetting
                formatValue: function(v) { return Math.round(v) + " DPI" }
              }
              ButtonGroup {
                visible: dpiSetting && Model.dpiPresets(dpiSetting).length > 0
                width: parent.width
                options: dpiSetting ? Model.dpiPresets(dpiSetting) : []
                value: dpiSetting ? String(Math.round(Model.numericValue(dpiSetting, 0))) : ""
                foreground: root.foreground
                accent: root.accent
                fontFamily: root.fontFamily
                onChanged: function(value) { if (dpiSetting) root.writeSetting(dpiSetting, Number(value)) }
              }
              HintedToggle {
                visible: Model.isMouse(device)
                width: parent.width
                label: "Momentum acceleration"
                info: Model.pointerAccelHelp()
                checked: mx.pointerAccelerated
                onClicked: mx.setPointerAcceleration(mx.pointerAccelerated ? "system" : "mac")
              }
              Text {
                visible: Model.isMouse(device) && !!(mx.pointerRuntime && mx.pointerRuntime.error) && mx.pointerAccelerated
                width: parent.width
                text: mx.pointerRuntime && mx.pointerRuntime.error ? String(mx.pointerRuntime.error) : ""
                textFormat: Text.PlainText
                color: root.urgent
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                wrapMode: Text.WordWrap
              }
            }

            SectionCard {
              visible: root.section === "device" && (!!(smartSetting || smartThresholdSetting || invertSetting || hiresSetting) && root.canWrite)
              width: parent.width
              title: "Wheel feel"
              HintedToggle {
                visible: !!smartSetting
                width: parent.width
                label: "SmartShift"
                info: Model.helpForSetting(smartSetting, "Ratchet at slow speeds, free-spin when you scroll quickly.")
                checked: root.smartState.on
                onClicked: root.writeToggle(smartSetting)
              }
              SliderBlock {
                visible: !!(smartThresholdSetting && smartThresholdSetting.kind === "range")
                width: parent.width
                title: "SmartShift threshold"
                subtitle: smartThresholdSetting ? String(Math.round(Model.numericValue(smartThresholdSetting, 20))) : ""
                info: Model.helpForSetting(smartThresholdSetting, "How fast you must scroll before the wheel leaves ratchet mode.")
                setting: smartThresholdSetting
              }
              HintedToggle {
                visible: !!invertSetting
                width: parent.width
                label: "Invert wheel"
                info: Model.helpForSetting(invertSetting, "Reverse the vertical wheel.")
                checked: invertSetting ? Model.boolValue(invertSetting) : false
                onClicked: root.writeToggle(invertSetting)
              }
              HintedToggle {
                visible: !!hiresSetting && hiresSetting.kind === "toggle"
                width: parent.width
                label: "Fine scroll"
                info: Model.helpForSetting(hiresSetting, "Finer wheel steps.")
                checked: hiresSetting ? Model.boolValue(hiresSetting) : false
                onClicked: root.writeToggle(hiresSetting)
              }
            }

            SectionCard {
              visible: root.section === "device" && (!!(thumbInvertSetting || thumbModeSetting) && root.canWrite)
              width: parent.width
              title: "Side wheel"
              HintedToggle {
                visible: !!thumbInvertSetting
                width: parent.width
                label: "Invert side wheel"
                info: Model.helpForSetting(thumbInvertSetting, "Reverse the thumb wheel.")
                checked: thumbInvertSetting ? Model.boolValue(thumbInvertSetting) : false
                onClicked: root.writeToggle(thumbInvertSetting)
              }
              HintedToggle {
                visible: !!thumbModeSetting && thumbModeSetting.kind === "toggle"
                width: parent.width
                label: "HID++ side wheel"
                info: Model.helpForSetting(thumbModeSetting, "Send thumb-wheel motion as HID++ for Solaar rules.")
                checked: thumbModeSetting ? Model.boolValue(thumbModeSetting) : false
                onClicked: root.writeToggle(thumbModeSetting)
              }
            }

            SectionCard {
              visible: root.section === "lights"
              width: parent.width
              title: I18n.t(root.lang, "lights.title")

              Row {
                width: parent.width
                spacing: Style.space(8)
                Text {
                  width: parent.width - lightsRefresh.width - lightsAccessButton.width - parent.spacing * 2
                  text: I18n.t(root.lang, "lights.intro")
                  color: root.dim
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.bodySmall
                  wrapMode: Text.WordWrap
                }
                Button {
                  id: lightsRefresh
                  text: I18n.t(root.lang, "common.refresh")
                  bordered: true
                  focusable: true
                  enabled: !root.lightsBusy
                  onClicked: root.refreshLights()
                }
                Button {
                  id: lightsAccessButton
                  text: I18n.t(root.lang, "lights.enableAccess")
                  bordered: true
                  focusable: true
                  onClicked: root.installLitraRules()
                }
              }

              Text {
                visible: !root.lightsAccess
                width: parent.width
                text: I18n.t(root.lang, "lights.accessHint")
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.bodySmall
                wrapMode: Text.WordWrap
              }

              Text {
                visible: root.lightsBusy && root.lights.length === 0
                width: parent.width
                text: I18n.t(root.lang, "lights.scanning")
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.bodySmall
              }

              Text {
                visible: root.lightsError !== ""
                width: parent.width
                text: root.lightsError
                textFormat: Text.PlainText
                color: root.urgent
                font.family: root.fontFamily
                font.pixelSize: Style.font.bodySmall
                wrapMode: Text.WordWrap
              }

              Text {
                visible: root.lightsAccess && !root.lightsBusy && root.lights.length === 0 && root.lightsError === ""
                width: parent.width
                text: I18n.t(root.lang, "lights.empty")
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.bodySmall
              }

              Repeater {
                model: root.lights
                Rectangle {
                  required property var modelData
                  width: parent.width
                  implicitHeight: lightColumn.implicitHeight + Style.space(24)
                  radius: Style.cornerRadius
                  color: Qt.alpha(root.foreground, 0.035)

                  Column {
                    id: lightColumn
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.margins: Style.space(12)
                    spacing: Style.space(10)

                    Row {
                      width: parent.width
                      spacing: Style.space(8)
                      Text {
                        width: parent.width - lightPower.width - parent.spacing
                        text: modelData.name
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        color: root.foreground
                        font.family: root.fontFamily
                        font.pixelSize: Style.font.body
                        font.bold: true
                      }
                      Button {
                        id: lightPower
                        text: modelData.on ? I18n.t(root.lang, "lights.turnOff") : I18n.t(root.lang, "lights.turnOn")
                        bordered: true
                        focusable: true
                        onClicked: root.setLight(modelData, { on: !modelData.on })
                      }
                    }

                    Text {
                      width: parent.width
                      text: (modelData.serial || modelData.path || "") + "  ·  " + (modelData.on ? "On" : "Off")
                      textFormat: Text.PlainText
                      color: root.dim
                      font.family: root.fontFamily
                      font.pixelSize: Style.font.caption
                      elide: Text.ElideRight
                    }

                    Row {
                      width: parent.width
                      Text {
                        text: I18n.t(root.lang, "lights.brightness")
                        color: root.foreground
                        font.family: root.fontFamily
                        font.pixelSize: Style.font.body
                        font.bold: true
                      }
                      Item { width: Math.max(0, 1); height: 1 }
                      Text {
                        text: (modelData.maxBrightness > 0 ? Math.round(100 * modelData.brightness / modelData.maxBrightness) : 0) + "%"
                        color: root.dim
                        font.family: root.fontFamily
                        font.pixelSize: Style.font.body
                      }
                    }

                    PanelSlider {
                      width: parent.width
                      bar: root.bar
                      minimum: 0
                      maximum: 100
                      step: 1
                      integer: true
                      value: modelData.maxBrightness > 0 ? Math.round(100 * modelData.brightness / modelData.maxBrightness) : 0
                      onReleased: function(next) { root.setLight(modelData, { brightness: next }) }
                    }

                    Row {
                      width: parent.width
                      Text {
                        text: I18n.t(root.lang, "lights.temperature")
                        color: root.foreground
                        font.family: root.fontFamily
                        font.pixelSize: Style.font.body
                        font.bold: true
                      }
                      Item { width: Math.max(0, 1); height: 1 }
                      Text {
                        text: Math.round(modelData.temperature || modelData.minTemperature || 2700) + " K"
                        color: root.dim
                        font.family: root.fontFamily
                        font.pixelSize: Style.font.body
                      }
                    }

                    PanelSlider {
                      width: parent.width
                      bar: root.bar
                      minimum: modelData.minTemperature || 2700
                      maximum: modelData.maxTemperature || 6500
                      step: 100
                      integer: true
                      value: modelData.temperature || 4000
                      onReleased: function(next) { root.setLight(modelData, { temperature: next }) }
                    }
                  }
                }
              }
            }

            SectionCard {
              visible: root.section === "hosts" && (!!(hostSetting || (device && device.hosts && device.hosts.length)) && root.canWrite)
              width: parent.width
              title: "Computers"
              ButtonGroup {
                width: parent.width
                options: root.hostOptions
                value: hostSetting ? Model.choiceId(hostSetting) : ""
                foreground: root.foreground
                accent: root.accent
                fontFamily: root.fontFamily
                onChanged: function(value) { if (hostSetting) root.writeSetting(hostSetting, value) }
              }
              Text {
                visible: !!(device && device.hosts && device.hosts.length)
                width: parent.width
                text: "Rename a channel below. Names are stored on the device and show on every computer. Solaar may keep the active channel set to this computer's hostname."
                textFormat: Text.PlainText
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                wrapMode: Text.WordWrap
              }
              Repeater {
                model: (device && device.hosts && device.hosts.length) ? device.hosts : []
                Row {
                  id: hostRow
                  required property var modelData
                  width: parent.width
                  spacing: Style.space(8)
                  Text {
                    id: hostNum
                    text: String(Number(hostRow.modelData.index) + 1) + (hostRow.modelData.current ? " •" : "")
                    textFormat: Text.PlainText
                    color: hostRow.modelData.current ? root.foreground : root.dim
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.body
                    font.bold: true
                    width: Style.space(28)
                    anchors.verticalCenter: parent.verticalCenter
                  }
                  TextField {
                    id: hostNameField
                    width: parent.width - hostNum.width - hostRenameBtn.implicitWidth - parent.spacing * 2
                    placeholderText: root.hidName(hostRow.modelData, "Channel " + (Number(hostRow.modelData.index) + 1))
                    font.family: root.fontFamily
                    onAccepted: {
                      mx.renameHost(hostRow.modelData.index, text)
                      text = ""
                    }
                  }
                  Button {
                    id: hostRenameBtn
                    text: "Rename"
                    bordered: true
                    focusable: true
                    foreground: root.foreground
                    fontFamily: root.fontFamily
                    onClicked: {
                      mx.renameHost(hostRow.modelData.index, hostNameField.text)
                      hostNameField.text = ""
                    }
                  }
                }
              }
            }

            SectionCard {
              visible: root.section === "buttons" && root.canWrite
              width: parent.width
              ActionEditor {
                width: parent.width
                service: root.mx
                device: root.device
                controls: root.assignmentControls
                lang: root.lang
              }
            }
            Button {
              visible: root.section === "buttons" && root.canWrite
              text: root.showHardware ? "Hide device-level controls" : "Device-level remaps & rules"
              focusable: true
              bordered: true
              onClicked: root.showHardware = !root.showHardware
            }

            SectionCard {
              visible: root.section === "buttons" && root.canWrite && root.showHardware
              width: parent.width
              title: Model.isKeyboard(device) ? "Key assignments" : "Button assignments"
              description: "Device-level remaps apply across all apps. Solaar rule handling is for external Solaar rules; leave it Regular when using LogiCenter commands."
              Text {
                visible: root.assignmentControls.length === 0
                width: parent.width
                text: "This device does not expose configurable buttons or keys."
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.bodySmall
                wrapMode: Text.WordWrap
              }
              Repeater {
                model: root.assignmentControls
                Column {
                  required property var modelData
                  width: parent.width
                  spacing: Style.space(10)
                  Text {
                    width: parent.width
                    text: modelData.label
                    textFormat: Text.PlainText
                    color: root.foreground
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.body
                    font.bold: true
                    wrapMode: Text.WordWrap
                  }
                  Flow {
                    width: parent.width
                    spacing: Style.space(12)
                    MapRow {
                      visible: !!modelData.remap
                      width: parent.width < Style.space(560) || !modelData.divert ? parent.width : (parent.width - parent.spacing) / 2
                      row: modelData.remap
                      setting: root.remapSetting
                      label: "Hardware action"
                    }
                    MapRow {
                      visible: !!modelData.divert
                      width: parent.width < Style.space(560) || !modelData.remap ? parent.width : (parent.width - parent.spacing) / 2
                      row: modelData.divert
                      setting: root.divertSetting
                      label: "Solaar rule handling"
                    }
                  }
                  PanelSeparator { foreground: root.foreground }
                }
              }

            }

            SectionCard {
              visible: root.section === "device" && (!!(fnSetting || backlightSetting || platformSetting || lockSetting) && root.canWrite)
              width: parent.width
              title: "Keyboard"
              HintedToggle {
                visible: !!fnSetting && fnSetting.kind === "toggle"
                width: parent.width
                label: fnSetting ? fnSetting.label : "Fn swap"
                info: Model.helpForSetting(fnSetting, "Function keys send media actions by default.")
                checked: fnSetting ? Model.boolValue(fnSetting) : false
                onClicked: root.writeToggle(fnSetting)
              }
              SliderBlock {
                visible: !!backlightSetting && backlightSetting.kind === "range"
                width: parent.width
                title: backlightSetting ? backlightSetting.label : "Backlight"
                subtitle: backlightSetting ? String(Math.round(Model.numericValue(backlightSetting, 0))) : ""
                info: Model.helpForSetting(backlightSetting, "Keyboard backlight brightness.")
                setting: backlightSetting
              }
              ExtraChoice {
                visible: !!backlightSetting && backlightSetting.kind === "choice"
                width: parent.width
                setting: backlightSetting
              }
              ExtraChoice {
                visible: !!platformSetting && platformSetting.kind === "choice"
                width: parent.width
                setting: platformSetting
              }
              Repeater {
                model: lockSetting && lockSetting.keys ? lockSetting.keys : []
                HintedToggle {
                  required property var modelData
                  width: parent.width
                  visible: true
                  label: "Disable " + (modelData && modelData.label ? modelData.label : "key")
                  info: Model.helpForSetting(root.lockSetting, "Stops this key from sending its usual scancode.")
                  checked: !!(modelData && modelData.value)
                  onClicked: if (root.lockSetting) root.writeSetting(root.lockSetting, !(modelData && modelData.value), modelData.key)
                }
              }
            }

            SectionCard {
              visible: root.section === "profiles" && (root.canWrite)
              width: parent.width
              title: "Saved setups"
              Text {
                width: parent.width
                text: "Save this device’s tuning and apply it later. Setups stay on this computer, include the pointer acceleration choice, and exclude the computer-switch channel."
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                wrapMode: Text.WordWrap
              }
              Row {
                width: parent.width
                spacing: Style.space(8)
                TextField {
                  id: profileField
                  width: parent.width - saveBtn.implicitWidth - parent.spacing
                  placeholderText: "Setup name, e.g. Work"
                  font.family: root.fontFamily
                  onAccepted: {
                    mx.saveProfile(text)
                    text = ""
                  }
                }
                Button {
                  id: saveBtn
                  text: "Save setup"
                  bordered: true
                  focusable: true
                  foreground: root.foreground
                  fontFamily: root.fontFamily
                  onClicked: {
                    mx.saveProfile(profileField.text)
                    profileField.text = ""
                  }
                }
              }
              Repeater {
                model: root.deviceProfiles
                Row {
                  required property var modelData
                  width: parent.width
                  spacing: Style.space(8)
                  Text {
                    text: root.hidName(modelData, "Profile") + (Model.profileAccelerated(modelData) ? "  ·  macOS-style acceleration" : "")
                    textFormat: Text.PlainText
                    color: root.foreground
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.body
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - applyBtn.implicitWidth - delBtn.implicitWidth - parent.spacing * 2
                    elide: Text.ElideRight
                  }
                  Button {
                    id: applyBtn
                    text: "Apply"
                    bordered: true
                    focusable: true
                    foreground: root.foreground
                    fontFamily: root.fontFamily
                    onClicked: mx.applyProfile(modelData.name)
                  }
                  Button {
                    id: delBtn
                    text: "Delete"
                    bordered: true
                    focusable: true
                    foreground: root.foreground
                    fontFamily: root.fontFamily
                    onClicked: mx.deleteProfile(modelData.name)
                  }
                }
              }
              Text {
                visible: root.deviceProfiles.length === 0
                text: "No saved setups yet."
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
              }
            }

            SectionCard {
              visible: root.section === "setup"
              width: parent.width
              title: I18n.t(root.lang, "setup.title")

              Row {
                width: parent.width
                spacing: Style.space(8)
                Text {
                  text: I18n.t(root.lang, "setup.solaar")
                  color: root.foreground
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.body
                  font.bold: true
                }
                Item { width: Math.max(0, 1); height: 1 }
                Text {
                  text: mx.installed ? I18n.t(root.lang, "setup.installed") : I18n.t(root.lang, "setup.missing")
                  color: mx.installed ? root.foreground : root.urgent
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.body
                }
              }
              Text {
                width: parent.width
                text: I18n.t(root.lang, "setup.solaarHint")
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.bodySmall
                wrapMode: Text.WordWrap
              }
              Text {
                visible: !!mx.message || !!mx.lastError
                width: parent.width
                text: mx.message || mx.lastError
                textFormat: Text.PlainText
                color: root.urgent
                font.family: root.fontFamily
                font.pixelSize: Style.font.bodySmall
                wrapMode: Text.WordWrap
              }
              Text {
                width: parent.width
                text: mx.accessible ? I18n.t(root.lang, "setup.accessOk") : I18n.t(root.lang, "setup.accessDenied")
                color: mx.accessible ? root.dim : root.urgent
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                wrapMode: Text.WordWrap
              }
              Row {
                width: parent.width
                spacing: Style.space(8)
                Button {
                  text: I18n.t(root.lang, "setup.installSolaar")
                  bordered: true
                  focusable: true
                  onClicked: mx.installSolaar()
                }
                Button {
                  text: I18n.t(root.lang, "setup.reloadUdev")
                  bordered: true
                  focusable: true
                  onClicked: mx.triggerUdev()
                }
                Button {
                  text: I18n.t(root.lang, "setup.rescan")
                  bordered: true
                  focusable: true
                  onClicked: mx.refresh(true)
                }
              }

              Rectangle { width: parent.width; height: 1; color: Qt.alpha(root.foreground, 0.08) }

              Row {
                width: parent.width
                spacing: Style.space(8)
                Text {
                  text: I18n.t(root.lang, "setup.litra")
                  color: root.foreground
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.body
                  font.bold: true
                }
                Item { width: Math.max(0, 1); height: 1 }
                Text {
                  text: root.lightsAccess ? I18n.t(root.lang, "setup.accessOk") : I18n.t(root.lang, "setup.accessDenied")
                  color: root.lightsAccess ? root.foreground : root.urgent
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.body
                }
              }
              Text {
                width: parent.width
                text: I18n.t(root.lang, "setup.litraHint")
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.bodySmall
                wrapMode: Text.WordWrap
              }
              Button {
                text: I18n.t(root.lang, "setup.enableLitra")
                bordered: true
                focusable: true
                onClicked: root.installLitraRules()
              }
              Text {
                width: parent.width
                text: I18n.t(root.lang, "settings.memory")
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                wrapMode: Text.WordWrap
              }
            }

            Text {
              visible: root.canWrite && ((root.section === "hosts" && !hostSetting && !(device && device.hosts && device.hosts.length))
                || (root.section === "advanced" && extraSettings.length === 0)
                || (root.section === "device" && !(dpiSetting || smartSetting || smartThresholdSetting || invertSetting || hiresSetting || thumbInvertSetting || thumbModeSetting || fnSetting || backlightSetting || platformSetting || lockSetting)))
              width: parent.width
              text: root.section === "hosts" ? "This device does not expose computer switching."
                : root.section === "advanced" ? "No extra settings are exposed by this device."
                : "Use the other pages to tune this device."
              color: root.dim
              font.family: root.fontFamily
              font.pixelSize: Style.font.bodySmall
              wrapMode: Text.WordWrap
            }

            SectionCard {
              visible: root.section === "advanced" && (extraSettings.length > 0 && root.canWrite)
              width: parent.width
              title: "Fine tuning"
              Repeater {
                model: extraSettings
                ExtraBlock {
                  required property var modelData
                  width: parent.width
                  setting: modelData
                }
              }
            }
          }
        }
      }
    }
  }

  component SectionCard: Rectangle {
    id: card
    property string title: ""
    property string description: ""
    default property alias contents: cardContent.data
    implicitHeight: cardLayout.implicitHeight + Style.space(36)
    color: Qt.alpha(root.foreground, 0.025)
    border.color: Qt.alpha(root.foreground, 0.10)
    border.width: 1
    radius: Style.cornerRadius
    data: Column {
      id: cardLayout
      x: Style.space(18)
      y: Style.space(18)
      width: parent.width - Style.space(36)
      spacing: Style.space(16)
      Text {
        width: parent.width
        visible: card.title !== ""
        text: card.title
        textFormat: Text.PlainText
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.body
        font.bold: true
        wrapMode: Text.WordWrap
      }
      Text {
        visible: card.description !== ""
        width: parent.width
        text: card.description
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.bodySmall
        wrapMode: Text.WordWrap
      }
      Column {
        id: cardContent
        width: parent.width
        spacing: Style.space(14)
      }
    }
  }

  component HintedToggle: Row {
    id: hinted
    property string label: ""
    property string info: ""
    property bool checked: false
    signal clicked()
    spacing: Style.space(8)
    Toggle {
      width: parent.width - (hinted.info !== "" ? hintedInfo.implicitWidth + hinted.spacing : 0)
      label: hinted.label
      checked: hinted.checked
      foreground: root.foreground
      fontFamily: root.fontFamily
      accent: root.accent
      onClicked: hinted.clicked()
    }
    InfoHint {
      id: hintedInfo
      anchors.verticalCenter: parent.verticalCenter
      text: hinted.info
    }
  }

  component InfoHint: Item {
    id: hint
    property string text: ""
    implicitWidth: Style.space(18)
    implicitHeight: Style.space(18)
    visible: String(text || "") !== ""
    BorderSurface {
      anchors.fill: parent
      radius: Style.cornerRadius > 0 ? width / 2 : 0
      color: hintMouse.containsMouse ? Style.hoverFillFor(root.foreground, root.accent) : "transparent"
      borderSpec: Border.controlSpec(hintMouse.containsMouse ? "hover-cursor" : "normal", root.foreground, root.accent)
      Text {
        anchors.centerIn: parent
        text: "i"
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        font.bold: true
        font.italic: true
      }
    }
    MouseArea {
      id: hintMouse
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.WhatsThisCursor
    }
    PanelToolTip {
      visible: hintMouse.containsMouse
      delay: 80
      text: hint.text
      fontFamily: root.fontFamily
    }
  }

  component SliderBlock: Column {
    id: sliderBlock
    property string title: ""
    property string subtitle: ""
    property string info: ""
    property var setting: null
    property var formatValue: null
    property var settingKey: undefined
    property string liveSubtitle: ""
    readonly property var bounds: Model.sliderBounds(setting)
    function displayFor(value) {
      if (sliderBlock.formatValue) return sliderBlock.formatValue(value)
      return String(Math.round(value))
    }
    spacing: Style.space(4)
    Row {
      width: parent.width
      spacing: Style.space(8)
      Text {
        text: sliderBlock.title
        textFormat: Text.PlainText
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.body
        font.bold: true
        anchors.verticalCenter: parent.verticalCenter
      }
      InfoHint {
        anchors.verticalCenter: parent.verticalCenter
        text: sliderBlock.info
      }
      Item { width: Math.max(0, 1); height: 1 }
      Text {
        text: sliderBlock.liveSubtitle !== "" ? sliderBlock.liveSubtitle : sliderBlock.subtitle
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.body
        anchors.verticalCenter: parent.verticalCenter
      }
    }
    PanelSlider {
      width: parent.width
      bar: root.bar
      minimum: sliderBlock.bounds.min
      maximum: sliderBlock.bounds.max
      step: sliderBlock.bounds.step
      integer: true
      value: sliderBlock.setting ? Model.numericValue(sliderBlock.setting, sliderBlock.bounds.min) : sliderBlock.bounds.min
      onMoved: function(next) {
        sliderBlock.liveSubtitle = sliderBlock.displayFor(Model.snapToChoices(sliderBlock.setting, next))
      }
      onReleased: function(next) {
        sliderBlock.liveSubtitle = ""
        if (sliderBlock.setting) root.writeSetting(sliderBlock.setting, Model.snapToChoices(sliderBlock.setting, next), sliderBlock.settingKey)
      }
    }
  }

  component MapRow: Row {
    property var row: ({})
    property var setting: null
    property string label: row && row.label ? row.label : "Button"
    spacing: Style.space(8)
    Dropdown {
      width: parent.width
      label: parent.label
      value: root.rowValue(row)
      options: root.rowOptions(row)
      foreground: root.foreground
      fontFamily: root.fontFamily
      onChanged: function(value) { if (setting) root.writeSetting(setting, value, row.key) }
      onPopupOpenChanged: root.dropdownOpen = popupOpen
      Component.onDestruction: if (popupOpen) root.dropdownOpen = false
    }
  }

  component ExtraChoice: Dropdown {
    property var setting: null
    width: parent ? parent.width : implicitWidth
    label: setting ? setting.label : ""
    value: setting ? Model.choiceId(setting) : ""
    options: setting ? Model.choiceOptions(setting) : []
    foreground: root.foreground
    fontFamily: root.fontFamily
    onChanged: function(value) { if (setting) root.writeSetting(setting, value) }
    onPopupOpenChanged: root.dropdownOpen = popupOpen
  }

  component ExtraBlock: Column {
    id: extraBlock
    property var setting: null
    spacing: Style.space(10)
    Text {
      visible: extraBlock.setting && (extraBlock.setting.kind === "map_choice" || extraBlock.setting.kind === "multiple_toggle")
      width: parent.width
      text: extraBlock.setting ? extraBlock.setting.label || extraBlock.setting.name : ""
      textFormat: Text.PlainText
      color: root.dim
      font.family: root.fontFamily
      font.pixelSize: Style.font.caption
      wrapMode: Text.WordWrap
    }
    HintedToggle {
      visible: extraBlock.setting && extraBlock.setting.kind === "toggle"
      width: parent.width
      label: extraBlock.setting ? extraBlock.setting.label : ""
      info: Model.helpForSetting(extraBlock.setting, "")
      checked: extraBlock.setting ? Model.boolValue(extraBlock.setting) : false
      onClicked: root.writeToggle(extraBlock.setting)
    }
    SliderBlock {
      visible: extraBlock.setting && extraBlock.setting.kind === "range"
      width: parent.width
      title: extraBlock.setting ? extraBlock.setting.label : ""
      subtitle: extraBlock.setting ? String(Math.round(Model.numericValue(extraBlock.setting, 0))) : ""
      info: Model.helpForSetting(extraBlock.setting, "")
      setting: extraBlock.setting
    }
    ExtraChoice {
      visible: extraBlock.setting && extraBlock.setting.kind === "choice"
      width: parent.width
      setting: extraBlock.setting
    }
    Repeater {
      model: extraBlock.setting && (extraBlock.setting.kind === "map_choice" || extraBlock.setting.kind === "multiple_toggle") ? Model.keyRows(extraBlock.setting) : []
      Column {
        required property var modelData
        width: parent.width
        MapRow {
          visible: modelData.kind === "choice"
          width: parent.width
          row: modelData
          setting: extraBlock.setting
        }
        HintedToggle {
          visible: modelData.kind === "toggle"
          width: parent.width
          label: modelData.label || modelData.key
          checked: !!modelData.value
          onClicked: root.writeSetting(extraBlock.setting, !modelData.value, modelData.key)
        }
        SliderBlock {
          visible: modelData.kind === "range"
          width: parent.width
          title: modelData.label || modelData.key
          subtitle: String(modelData.value)
          setting: Object.assign({}, modelData, { name: extraBlock.setting.name })
          settingKey: modelData.key
        }
      }
    }
  }
}
