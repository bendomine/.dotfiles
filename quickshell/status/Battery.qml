import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts
import "../shared"
import ".."

// Battery pill + popup (quickshell:toggle-battery) with charge, charge/discharge
// rate, time estimate and the power-profiles-daemon profile (PowerProfiles; ppd
// keeps the choice across reboots). The pill shows the profile glyph unless the
// profile is Balanced. Low-battery notifications live in
// shared/BatteryNotifier.qml (instantiated once in shell.qml, not per screen).
StatusBox {
	id: root
	readonly property var battery: UPower.displayDevice
	readonly property bool hasBattery: battery !== null && (battery.isLaptopBattery || (battery.isPresent && battery.type === UPowerDeviceType.Battery))
	property real percentage: battery.percentage
	property int batteryState: battery.state
	readonly property bool charging: batteryState === UPowerDeviceState.Charging
	readonly property bool low: batteryState === UPowerDeviceState.Discharging && percentage <= 0.15
	property string icon: {
		if (charging) return "󰂄"
		if (percentage >= 0.95) return "󰁹"
		if (percentage >= 0.90) return "󰂂"
		if (percentage >= 0.80) return "󰂁"
		if (percentage >= 0.70) return "󰂀"
		if (percentage >= 0.60) return "󰁿"
		if (percentage >= 0.50) return "󰁾"
		if (percentage >= 0.40) return "󰁽"
		if (percentage >= 0.30) return "󰁼"
		if (percentage >= 0.20) return "󰁻"
		if (percentage >= 0.10) return "󰁺"
		return "󰂎"
	}
	readonly property color stateColor: active ? fg : (low ? Theme.urgent : (charging ? Theme.success : fg))
	readonly property color levelColor: low ? Theme.urgent : (charging ? Theme.success : Theme.accent)

	readonly property var profiles: [
		{ profile: PowerProfile.PowerSaver, icon: "󰌪", text: "Power saver", subtext: "Slower CPU, longer battery life" },
		{ profile: PowerProfile.Balanced, icon: "󰗑", text: "Balanced", subtext: "Default" },
		{ profile: PowerProfile.Performance, icon: "󰓅", text: "Performance", subtext: "Full CPU speed, more heat and power draw" }
	]
	readonly property var currentProfile: profiles.find(p => p.profile === PowerProfiles.profile) ?? profiles[1]

	function formatDuration(seconds) {
		const m = Math.floor(seconds / 60);
		const days = Math.floor(m / 1440);
		const h = Math.floor(m % 1440 / 60);
		if (days > 0)
			return days + "d " + h + "h";
		if (h > 0)
			return h + "h " + (m % 60) + "m";
		return (m % 60) + "m";
	}

	function batteryStatus() {
		switch (batteryState) {
		case UPowerDeviceState.Charging:
			return battery.timeToFull > 0 ? "Charging · " + formatDuration(battery.timeToFull) + " to full" : "Charging";
		case UPowerDeviceState.Discharging:
			return battery.timeToEmpty > 0 ? "On battery · " + formatDuration(battery.timeToEmpty) + " left" : "On battery";
		case UPowerDeviceState.FullyCharged:
			return "Fully charged";
		case UPowerDeviceState.PendingCharge:
			return "Plugged in, not charging";
		case UPowerDeviceState.PendingDischarge:
			return "Waiting to discharge";
		case UPowerDeviceState.Empty:
			return "Empty";
		}
		return "Unknown state";
	}

	// Why ppd is currently holding back the performance profile, or "".
	function degradation() {
		switch (PowerProfiles.degradationReason) {
		case PerformanceDegradationReason.LapDetected:
			return "Limited: on lap";
		case PerformanceDegradationReason.HighTemperature:
			return "Limited: high temperature";
		}
		return "";
	}

	active: popup.open
	color: low && !active ? Theme.alpha(Theme.urgent, 0.18) : (active ? Theme.accent : (hovered ? Theme.surfaceVariant : Theme.alpha(Theme.surface, 0.85)))

	Glyph {
		text: root.icon
		color: root.stateColor
	}
	StyledText {
		text: (root.percentage * 100).toFixed() + "%"
		color: root.stateColor
	}
	Glyph {
		visible: PowerProfiles.profile !== PowerProfile.Balanced
		text: root.currentProfile.icon
		color: root.fgMuted
	}

	BarPopup {
		id: popup
		anchorItem: root
		shortcutName: "toggle-battery"
		contentWidth: 300

		PopupHeader {
			icon: "󱐋"
			title: "Battery"
			subtitle: root.currentProfile.text + " profile"
		}

		// ── Charge ──
		SectionLabel {
			visible: root.hasBattery
			text: "Charge"
		}
		RowLayout {
			visible: root.hasBattery
			Layout.fillWidth: true
			Layout.leftMargin: Theme.spacing
			Layout.rightMargin: Theme.spacing
			spacing: Theme.spacing
			Glyph {
				Layout.preferredWidth: 22
				text: root.icon
				font.pixelSize: Theme.iconSizeLarge
				color: root.low ? Theme.urgent : (root.charging ? Theme.success : Theme.foreground)
			}
			ColumnLayout {
				Layout.fillWidth: true
				spacing: 0
				StyledText {
					text: Math.round(root.percentage * 100) + "%"
					font.pixelSize: Theme.fontSizeLarge
					font.weight: Font.Bold
					color: root.low ? Theme.urgent : Theme.foreground
				}
				StyledText {
					Layout.fillWidth: true
					text: root.hasBattery ? root.batteryStatus() : ""
					font.pixelSize: Theme.fontSizeSmall
					color: Theme.foregroundMuted
					elide: Text.ElideRight
				}
			}
			RowLayout {
				visible: Math.abs(root.battery.changeRate) >= 0.05
				spacing: 2
				Glyph {
					text: "󱐋"
					font.pixelSize: Theme.fontSizeSmall + 2
					color: root.charging ? Theme.success : Theme.foregroundMuted
				}
				StyledText {
					text: Math.abs(root.battery.changeRate).toFixed(1) + " W"
					font.weight: Font.DemiBold
				}
			}
		}
		Meter {
			visible: root.hasBattery
			Layout.bottomMargin: Theme.spacingSmall
			fraction: root.percentage
			barColor: root.levelColor
		}

		// ── Power profile (power-profiles-daemon) ──
		SectionLabel {
			text: "Power profile"
		}
		Repeater {
			model: root.profiles
			delegate: MenuRow {
				required property var modelData
				readonly property bool performance: modelData.profile === PowerProfile.Performance
				visible: !performance || PowerProfiles.hasPerformanceProfile
				icon: modelData.icon
				text: modelData.text
				subtext: performance && root.degradation() !== "" ? root.degradation() : modelData.subtext
				selected: PowerProfiles.profile === modelData.profile
				onActivated: PowerProfiles.profile = modelData.profile
			}
		}
	}
}
