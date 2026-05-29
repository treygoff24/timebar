import SwiftUI
import TimebarCore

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
        static let cellSpacing: CGFloat = 2
        static let dayChipSelectedOpacity: Double = 0.9
        static let cellHeightInset: CGFloat = 10
        static let markerSelectedOpacity: Double = 0.85
        static let cornerRadius: CGFloat = 9
        static let currentHourIndicatorSelectedOpacity: Double = 0.9
        static let currentHourIndicatorOpacity: Double = 0.85
        static let currentHourIndicatorWidth: CGFloat = 18
        static let currentHourIndicatorHeight: CGFloat = 3
        static let currentHourIndicatorBottomPadding: CGFloat = 4
        static let selectedBorderOpacity: Double = 0.35
        static let currentHourBorderOpacity: Double = 0.55
        static let defaultBorderOpacity: Double = 0.10
        static let emphasizedBorderWidth: CGFloat = 2
        static let twelveHourCycle = 12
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
            if shouldShowDayChip {
                Text(dayChip)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(isSelected ? .white.opacity(Metrics.dayChipSelectedOpacity) : .secondary)
                    .lineLimit(1)
            } else {
                Text(" ")
                    .font(.caption2)
            }
            Text(hourText)
                .font(.title3.monospacedDigit().weight(isSelected ? .semibold : .regular))
                .lineLimit(1)
            Text(markerText)
                .font(.caption2.monospacedDigit())
                .foregroundStyle(isSelected ? .white.opacity(Metrics.markerSelectedOpacity) : .secondary)
        }
        .frame(width: AppConstants.timelineCellWidth, height: AppConstants.timelineRowHeight - Metrics.cellHeightInset)
        .foregroundStyle(isSelected ? .white : .primary)
        .background(backgroundStyle, in: RoundedRectangle(cornerRadius: Metrics.cornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Metrics.cornerRadius)
                .stroke(borderColor, lineWidth: borderWidth)
        }
        .overlay(alignment: .bottom) {
            if isCurrentHour {
                Capsule()
                    .fill(currentHourIndicatorColor)
                    .frame(width: Metrics.currentHourIndicatorWidth, height: Metrics.currentHourIndicatorHeight)
                    .padding(.bottom, Metrics.currentHourIndicatorBottomPadding)
                    .accessibilityHidden(true)
            }
        }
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
        usesTwentyFourHourClock ? "" : (hour < Metrics.twelveHourCycle ? "am" : "pm")
    }

    private var shouldShowDayChip: Bool {
        guard let previousSlot else { return true }
        let previous = previousSlot.components(in: timeZone)
        return previous.day != components.day || previous.month != components.month
    }

    private var dayChip: String {
        TimeFormatting.string(for: slot.instant, in: timeZone, dateFormat: "EEE d").uppercased()
    }

    private var backgroundStyle: some ShapeStyle {
        isSelected ? AnyShapeStyle(.blue.gradient) : AnyShapeStyle(.thinMaterial)
    }

    private var currentHourIndicatorColor: Color {
        isSelected
            ? Color.white.opacity(Metrics.currentHourIndicatorSelectedOpacity)
            : Color.orange.opacity(Metrics.currentHourIndicatorOpacity)
    }

    private var borderColor: Color {
        if isSelected {
            return Color.primary.opacity(Metrics.selectedBorderOpacity)
        }

        if isCurrentHour {
            return Color.orange.opacity(Metrics.currentHourBorderOpacity)
        }

        return Color.secondary.opacity(Metrics.defaultBorderOpacity)
    }

    private var borderWidth: CGFloat {
        isSelected || isCurrentHour ? Metrics.emphasizedBorderWidth : 1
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
