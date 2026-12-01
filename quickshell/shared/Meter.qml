import QtQuick
import QtQuick.Layouts
import ".."

// Horizontal fill bar for BarPopup content, indented to line up with the text
// of an icon row (22px glyph column) above it.
Rectangle {
	id: meter
	property real fraction: 0
	property color barColor: Theme.accent
	Layout.fillWidth: true
	Layout.leftMargin: Theme.spacing + 22 + Theme.spacing
	Layout.rightMargin: Theme.spacing
	implicitHeight: 6
	radius: 3
	color: Theme.surfaceVariant
	Rectangle {
		width: parent.width * Math.max(0, Math.min(1, meter.fraction))
		height: parent.height
		radius: parent.radius
		color: meter.barColor
		Behavior on width { NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutCubic } }
		Behavior on color { ColorAnimation { duration: Theme.animFast } }
	}
}
