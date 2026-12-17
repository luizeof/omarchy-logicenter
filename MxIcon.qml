import QtQuick
import qs.Commons
import qs.Commons as Commons

// LogiCenter mark: an MX-style mouse over a keyboard deck.
Item {
  id: root

  property real iconSize: Style.font.icon
  property color color: Commons.Color.foreground
  property color cutoutColor: Commons.Color.background
  property bool lowBattery: false
  property color badgeColor: Commons.Color.urgent

  width: iconSize
  height: iconSize
  implicitWidth: iconSize
  implicitHeight: iconSize

  readonly property real bodyW: iconSize * 0.50
  readonly property real bodyH: iconSize * 0.70

  // Keyboard deck
  Rectangle {
    id: keyboard
    width: root.iconSize * 0.94
    height: root.iconSize * 0.22
    radius: height * 0.32
    color: root.color
    opacity: 0.72
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    anchors.bottomMargin: root.iconSize * 0.02
  }

  Rectangle {
    width: keyboard.width * 0.60
    height: keyboard.height * 0.22
    radius: height / 2
    color: root.cutoutColor
    opacity: 0.9
    anchors.centerIn: keyboard
  }

  // Mouse body
  Rectangle {
    id: body
    width: root.bodyW
    height: root.bodyH
    radius: width * 0.46
    color: root.color
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.verticalCenter: parent.verticalCenter
    anchors.horizontalCenterOffset: root.iconSize * 0.04
    anchors.verticalCenterOffset: -root.iconSize * 0.09
  }

  // Scroll wheel
  Rectangle {
    width: body.width * 0.18
    height: body.height * 0.26
    radius: width / 2
    color: root.cutoutColor
    opacity: 0.92
    anchors.horizontalCenter: body.horizontalCenter
    anchors.top: body.top
    anchors.topMargin: body.height * 0.15
  }

  // Thumb scoop
  Rectangle {
    width: body.width * 0.30
    height: body.height * 0.36
    radius: width * 0.5
    color: root.color
    opacity: 0.55
    anchors.right: body.left
    anchors.rightMargin: -body.width * 0.14
    anchors.verticalCenter: body.verticalCenter
    anchors.verticalCenterOffset: body.height * 0.06
  }

  Rectangle {
    visible: root.lowBattery
    width: Math.max(7, root.iconSize * 0.40)
    height: width
    radius: width / 2
    color: root.badgeColor
    anchors.right: parent.right
    anchors.top: parent.top
    border.width: Math.max(1, Style.normalBorderWidth)
    border.color: root.cutoutColor

    Text {
      anchors.centerIn: parent
      text: "!"
      color: root.cutoutColor
      font.family: Style.font.family
      font.pixelSize: Math.max(6, parent.height * 0.72)
      font.bold: true
    }
  }
}
