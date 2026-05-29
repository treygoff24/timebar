import SwiftUI
import TimebarCore

/// One hour column in the strip: a day-state colour band with the hour number.
/// Selection and the "now" marker are drawn at the row level (see `TimeZoneRowView`).
struct HourCellView: View {
    let entry: TimeZoneEntry
    let slot: TimelineSlot
    let previousSlot: TimelineSlot?
    let timeZone: TimeZone
    let isSelected: Bool
    let isCurrentHour: Bool
    let usesTwentyFourHourClock: Bool
    let select: () -> Void

    private enum Metrics {
        static let cellSpacing: CGFloat = 1
        static let dayChipFontSize: CGFloat = 8
        static let markerFontSize: CGFloat = 8
        static let dayChipOpacity: Double = 0.75
        static let markerOpacity: Double = 0.6
        static let twelveHourCycle = 12
        static let noonHour = 12
    }

    var body: some View {
        Button(action: select) {
            cellContent
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }

    private var cellContent: some View {
        VStack(spacing: Metrics.cellSpacing) {
            Text(dayBoundaryText)
                .font(.system(size: Metrics.dayChipFontSize, weight: .bold))
                .foregroundStyle(.white.opacity(Metrics.dayChipOpacity))
            Text(hourText)
                .font(.caption.monospacedDigit().weight(isSelected ? .bold : .regular))
                .foregroundStyle(.white)
            Text(markerText)
                .font(.system(size: Metrics.markerFontSize))
                .foregroundStyle(.white.opacity(Metrics.markerOpacity))
        }
        .frame(width: AppConstants.hourCellWidth, height: AppConstants.timelineRowHeight)
        .background(DayState.forHour(hour).fill)
    }

    private var components: DateComponents {
        slot.components(in: timeZone)
    }

    private var hour: Int {
        components.hour ?? 0
    }

    private var hourText: String {
        if usesTwentyFourHourClock {
            return String(format: "%02d", hour)
        }
        let twelve =
            hour.isMultiple(of: Metrics.twelveHourCycle)
            ? Metrics.twelveHourCycle
            : hour % Metrics.twelveHourCycle
        return "\(twelve)"
    }

    private var markerText: String {
        if usesTwentyFourHourClock {
            return " "
        }
        return hour < Metrics.noonHour ? "a" : "p"
    }

    private var isDayBoundary: Bool {
        guard let previousSlot else { return true }
        return previousSlot.components(in: timeZone).day != components.day
    }

    private var dayBoundaryText: String {
        guard isDayBoundary, let day = components.day else { return " " }
        return "\(day)"
    }

    private var accessibilityLabel: String {
        let formatted = TimeFormatting.string(
            for: slot.instant,
            in: timeZone,
            dateFormat: usesTwentyFourHourClock ? "EEEE, MMMM d, HH:mm" : "EEEE, MMMM d, h a"
        )
        return isCurrentHour ? "\(entry.displayName), current hour, \(formatted)" : "\(entry.displayName), \(formatted)"
    }
}
