import SwiftUI
import TimebarCore

/// The fixed-width info column for one zone: home/clock icon, city name, the
/// current abbreviation, and the live local time. Reorder/remove controls fade
/// in over the trailing edge on hover so the resting layout stays uncluttered.
struct TimeZoneRowHeaderView: View {
    let entry: TimeZoneEntry
    let liveNow: Date
    let usesTwentyFourHourClock: Bool
    let timeZone: TimeZone
    let canMoveUp: Bool
    let canMoveDown: Bool
    let remove: () -> Void
    let moveUp: () -> Void
    let moveDown: () -> Void
    let isHovered: Bool

    private enum Metrics {
        static let rowSpacing: CGFloat = 8
        static let iconWidth: CGFloat = 16
        static let summarySpacing: CGFloat = 1
        static let titleSpacing: CGFloat = 5
        static let abbreviationFontSize: CGFloat = 9
        static let abbreviationHorizontalPadding: CGFloat = 4
        static let abbreviationVerticalPadding: CGFloat = 1
        static let abbreviationBackgroundOpacity: Double = 0.16
        static let controlSpacing: CGFloat = 2
        static let controlPadding: CGFloat = 4
        static let controlBackgroundOpacity: Double = 0.55
        static let controlFadeDuration: Double = 0.12
    }

    var body: some View {
        HStack(spacing: Metrics.rowSpacing) {
            Image(systemName: entry.isHome ? "house.fill" : "clock")
                .font(.caption)
                .foregroundStyle(entry.isHome ? Color.blue : Color.secondary)
                .frame(width: Metrics.iconWidth)
                .accessibilityHidden(true)
            summary
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Metrics.rowSpacing)
        .frame(width: AppConstants.rowInfoColumnWidth, height: AppConstants.timelineRowHeight, alignment: .leading)
        .overlay(alignment: .trailing) { rowControls }
        .accessibilityElement(children: .contain)
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: Metrics.summarySpacing) {
            HStack(spacing: Metrics.titleSpacing) {
                Text(entry.displayName)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                Text(TimeFormatting.abbreviation(for: liveNow, in: timeZone))
                    .font(.system(size: Metrics.abbreviationFontSize, weight: .semibold))
                    .padding(.horizontal, Metrics.abbreviationHorizontalPadding)
                    .padding(.vertical, Metrics.abbreviationVerticalPadding)
                    .background(.secondary.opacity(Metrics.abbreviationBackgroundOpacity), in: Capsule())
                    .foregroundStyle(.secondary)
            }
            Text(
                TimeFormatting.timeString(for: liveNow, in: timeZone, usesTwentyFourHourClock: usesTwentyFourHourClock)
            )
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(rowAccessibilityLabel)
    }

    @ViewBuilder
    private var rowControls: some View {
        if entry.isRemovable {
            HStack(spacing: Metrics.controlSpacing) {
                Button(action: moveUp) { Image(systemName: "chevron.up") }
                    .disabled(!canMoveUp)
                    .help("Move \(entry.displayName) up")
                    .accessibilityLabel("Move \(entry.displayName) up")
                Button(action: moveDown) { Image(systemName: "chevron.down") }
                    .disabled(!canMoveDown)
                    .help("Move \(entry.displayName) down")
                    .accessibilityLabel("Move \(entry.displayName) down")
                Button(role: .destructive, action: remove) { Image(systemName: "xmark") }
                    .help("Remove \(entry.displayName)")
                    .accessibilityLabel("Remove \(entry.displayName)")
            }
            .buttonStyle(.borderless)
            .font(.caption2)
            .foregroundStyle(.secondary)
            .padding(.horizontal, Metrics.controlPadding)
            .background(Color.black.opacity(Metrics.controlBackgroundOpacity), in: Capsule())
            .padding(.trailing, Metrics.controlPadding)
            .opacity(isHovered ? 1 : 0)
            .allowsHitTesting(isHovered)
            .animation(.easeInOut(duration: Metrics.controlFadeDuration), value: isHovered)
        }
    }

    private var rowAccessibilityLabel: String {
        let time = TimeFormatting.timeString(
            for: liveNow,
            in: timeZone,
            usesTwentyFourHourClock: usesTwentyFourHourClock
        )
        return "\(entry.displayName), \(TimeFormatting.abbreviation(for: liveNow, in: timeZone)), \(time)"
    }
}
