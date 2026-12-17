import Quickshell
import QtQuick
import QtQuick.Layouts
import "../shared"
import ".."

// Calendar popup for the clock pill (quickshell:toggle-calendar):
//   CalendarPopup { anchorItem: clockPill }
// The 42 day cells are the navigation entries (navColumns 7), so the keyboard
// cursor moves by day (h/l, Left/Right, n/p) and week (j/k, Up/Down); moving past
// the shown month switches month. Other keys:
//   [ / ] , PageUp / PageDown, < / >   previous / next month
//   { / }                              previous / next year
//   t / g / Home, Space / Return       back to today
BarPopup {
	id: popup
	shortcutName: "toggle-calendar"
	navColumns: 7

	readonly property int weekStart: 1 // first column: 1 = Monday (0 = Sunday)
	// Calendar days are UTC-midnight Dates (read with getUTC*): local-midnight
	// instants cached in bindings shift by a day when the system time zone
	// changes while the shell runs, which put the cursor one cell off.
	readonly property var today: day(clock.date.getFullYear(), clock.date.getMonth(), clock.date.getDate())
	property int year: today.getUTCFullYear()
	property int month: today.getUTCMonth() // 0-based
	property var cursor: null // Date of the keyboard cursor

	// First date shown: the week start strictly before the 1st, so the grid always
	// has days of the neighbouring months on both ends (6 weeks = 42 cells).
	readonly property var gridStart: {
		const first = day(year, month, 1);
		const offset = (first.getUTCDay() - weekStart + 7) % 7 || 7;
		return day(year, month, 1 - offset);
	}

	function day(y, m, d) {
		return new Date(Date.UTC(y, m, d));
	}

	function cellDate(i) {
		return day(gridStart.getUTCFullYear(), gridStart.getUTCMonth(), gridStart.getUTCDate() + i);
	}

	function cellIndex(date) {
		return Math.round((date.getTime() - gridStart.getTime()) / 86400000);
	}

	function sameDay(a, b) {
		return a.getUTCFullYear() === b.getUTCFullYear() && a.getUTCMonth() === b.getUTCMonth() && a.getUTCDate() === b.getUTCDate();
	}

	// Put the cursor on `date`, switching month if needed.
	function moveCursorTo(date) {
		const target = day(date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate());
		cursor = target;
		if (target.getUTCFullYear() !== year || target.getUTCMonth() !== month) {
			year = target.getUTCFullYear();
			month = target.getUTCMonth();
		}
		const cell = cells.itemAt(cellIndex(target));
		if (cell && focusItem !== cell) {
			d.syncing = true;
			setFocusItem(cell);
			d.syncing = false;
		}
	}

	function goToday() {
		moveCursorTo(today);
	}

	function shiftMonth(delta) {
		const c = cursor ?? today;
		const first = day(c.getUTCFullYear(), c.getUTCMonth() + delta, 1);
		const days = day(first.getUTCFullYear(), first.getUTCMonth() + 1, 0).getUTCDate();
		moveCursorTo(day(first.getUTCFullYear(), first.getUTCMonth(), Math.min(c.getUTCDate(), days)));
	}

	QtObject {
		id: d
		property bool syncing: false
		property Item lastFocus: null
	}

	SystemClock {
		id: clock
		precision: popup.open ? SystemClock.Seconds : SystemClock.Minutes
	}

	onOpenChanged: {
		if (open)
			Qt.callLater(goToday);
	}

	// BarPopup moves focus by index (and wraps at the grid edges); translate every
	// move between cells into a date step so the cursor can leave the month.
	onFocusItemChanged: {
		const prev = d.lastFocus;
		const to = focusItem;
		d.lastFocus = to;
		if (d.syncing || !to || to.cellIndex === undefined)
			return;
		let target;
		if (!cursor || !prev || prev.cellIndex === undefined) {
			target = cursor ?? to.date; // coming from outside the grid: restore the cursor
		} else {
			const delta = to.cellIndex - prev.cellIndex;
			let step;
			if (delta === 1 || delta === -1 || delta === 7 || delta === -7)
				step = delta;
			else if (delta % 7 === 0)
				step = delta > 0 ? -7 : 7; // wrapped vertically
			else
				step = delta > 0 ? -1 : 1; // wrapped horizontally
			target = day(cursor.getUTCFullYear(), cursor.getUTCMonth(), cursor.getUTCDate() + step);
		}
		if (sameDay(target, to.date) && to.date.getUTCMonth() === month)
			cursor = target;
		else
			Qt.callLater(() => popup.moveCursorTo(target)); // not from inside setFocusItem()
	}

	onKeyPressed: event => {
		switch (event.key) {
		case Qt.Key_T:
		case Qt.Key_G:
		case Qt.Key_Home:
			goToday();
			break;
		case Qt.Key_BracketLeft:
		case Qt.Key_PageUp:
		case Qt.Key_Comma:
		case Qt.Key_Less:
			shiftMonth(-1);
			break;
		case Qt.Key_BracketRight:
		case Qt.Key_PageDown:
		case Qt.Key_Period:
		case Qt.Key_Greater:
			shiftMonth(1);
			break;
		case Qt.Key_BraceLeft:
			shiftMonth(-12);
			break;
		case Qt.Key_BraceRight:
			shiftMonth(12);
			break;
		default:
			return;
		}
		event.accepted = true;
	}

	// ── Header: time and full date ──────────────────────────────────────
	RowLayout {
		Layout.fillWidth: true
		Layout.leftMargin: Theme.spacingSmall
		spacing: Theme.spacingSmall

		StyledText {
			// Qt only uses 12-hour "h" when AP is in the same format string; strip the suffix
			// here since AM/PM is shown separately beside it.
			text: Qt.formatTime(clock.date, "h:mm AP").replace(/\s*[AP]M$/i, "")
			font.pixelSize: 38
			font.weight: Font.Bold
		}
		ColumnLayout {
			Layout.alignment: Qt.AlignBottom
			Layout.bottomMargin: 6
			spacing: -2
			StyledText {
				text: Qt.formatTime(clock.date, "AP")
				font.pixelSize: Theme.fontSizeSmall
				font.weight: Font.DemiBold
				color: Theme.accent
			}
			StyledText {
				text: Qt.formatTime(clock.date, "ss")
				font.pixelSize: Theme.fontSizeSmall
				color: Theme.foregroundMuted
			}
		}
		Item {
			Layout.fillWidth: true
		}
	}
	StyledText {
		Layout.fillWidth: true
		Layout.leftMargin: Theme.spacingSmall
		Layout.bottomMargin: Theme.spacingSmall
		text: Qt.formatDate(clock.date, "dddd, d MMMM yyyy")
		color: Theme.foregroundMuted
		elide: Text.ElideRight
	}

	Separator {}

	// ── Month switcher (mouse; keyboard uses [ ] / PageUp PageDown) ────
	RowLayout {
		Layout.fillWidth: true
		spacing: Theme.spacingSmall

		MenuRow {
			navigable: false
			compact: true
			Layout.fillWidth: false
			Layout.preferredWidth: 36
			icon: "󰅁"
			onActivated: popup.shiftMonth(-1)
		}
		StyledText {
			Layout.fillWidth: true
			horizontalAlignment: Text.AlignHCenter
			text: Qt.formatDate(new Date(popup.year, popup.month, 1), "MMMM yyyy")
			font.pixelSize: Theme.fontSizeLarge
			font.weight: Font.Bold
		}
		MenuRow {
			navigable: false
			compact: true
			Layout.fillWidth: false
			Layout.preferredWidth: 36
			visible: popup.year !== popup.today.getUTCFullYear() || popup.month !== popup.today.getUTCMonth()
			icon: "󰃶"
			onActivated: popup.goToday()
		}
		MenuRow {
			navigable: false
			compact: true
			Layout.fillWidth: false
			Layout.preferredWidth: 36
			icon: "󰅂"
			onActivated: popup.shiftMonth(1)
		}
	}

	// ── Month grid ──────────────────────────────────────────────────────
	GridLayout {
		Layout.fillWidth: true
		columns: 7
		rowSpacing: 2
		columnSpacing: 2

		Repeater {
			model: 7
			StyledText {
				required property int index
				readonly property int weekday: (popup.weekStart + index) % 7 // 0 = Sunday
				Layout.fillWidth: true
				Layout.preferredWidth: 1
				Layout.preferredHeight: 24
				horizontalAlignment: Text.AlignHCenter
				text: Qt.locale().dayName(weekday, Locale.ShortFormat).slice(0, 2)
				font.pixelSize: Theme.fontSizeSmall
				font.weight: Font.DemiBold
				color: weekday === 0 || weekday === 6 ? Theme.accentAlt : Theme.foregroundMuted
			}
		}

		Repeater {
			id: cells
			model: 42
			delegate: Rectangle {
				id: cell
				required property int index
				readonly property int cellIndex: index
				readonly property var date: popup.cellDate(index)
				readonly property bool inMonth: date.getUTCMonth() === popup.month
				readonly property bool isToday: popup.sameDay(date, popup.today)
				property bool navigable: true
				property bool keyFocused: false
				function activate() {
					popup.goToday();
				}

				Layout.fillWidth: true
				Layout.preferredWidth: 1
				Layout.preferredHeight: 34
				radius: Theme.radiusSmall
				color: isToday ? Theme.accent : (cellHover.hovered ? Theme.surfaceVariant : (keyFocused ? Theme.alpha(Theme.accent, 0.12) : Theme.alpha(Theme.surfaceVariant, 0)))
				border.width: keyFocused ? 2 : 0
				border.color: isToday ? Theme.foreground : Theme.accent
				Behavior on color { ColorAnimation { duration: Theme.animFast } }

				StyledText {
					anchors.centerIn: parent
					text: cell.date.getUTCDate()
					font.weight: cell.isToday || cell.keyFocused ? Font.Bold : Font.Normal
					color: cell.isToday ? Theme.onAccent : (cell.inMonth ? Theme.foreground : Theme.alpha(Theme.foregroundMuted, 0.55))
				}

				HoverHandler {
					id: cellHover
					cursorShape: Qt.PointingHandCursor
				}
				TapHandler {
					onTapped: popup.moveCursorTo(cell.date)
				}
			}
		}
	}

	StyledText {
		Layout.fillWidth: true
		Layout.topMargin: Theme.spacingSmall
		horizontalAlignment: Text.AlignHCenter
		text: "hjkl move · [ ] month · { } year · t today"
		font.pixelSize: Theme.fontSizeSmall
		color: Theme.alpha(Theme.foregroundMuted, 0.7)
	}
}
